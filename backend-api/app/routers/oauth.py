from typing import Optional
from urllib.parse import urlencode

from fastapi import APIRouter, BackgroundTasks, Depends, HTTPException, Query, Request, status
from fastapi.responses import JSONResponse, RedirectResponse
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.core.security import create_access_token
from app.routers.auth import _serialize_auth_user
from app.routers.profile import run_github_portfolio_pipeline
from app.schemas.schemas import (
    OAuthAuthorizeResponse,
    OAuthGitHubTokenRequest,
    OAuthGoogleTokenRequest,
    OAuthProvidersResponse,
    OAuthTokenResponse,
)
from app.services.oauth_service import (
    SUPPORTED_OAUTH_PROVIDERS,
    build_authorization_url,
    create_oauth_state,
    exchange_github_code,
    exchange_google_code,
    fetch_github_identity,
    get_provider_redirect_uri,
    is_placeholder_github,
    is_provider_configured,
    resolve_or_create_oauth_user,
    validate_allowed_redirect,
    verify_google_access_token,
    verify_google_id_token,
    verify_oauth_state,
)

router = APIRouter(prefix="/auth/oauth", tags=["Autentikasi OAuth Google & GitHub (FR-01)"])


def _validate_provider(provider: str) -> str:
    normalized = provider.strip().lower()
    if normalized not in SUPPORTED_OAUTH_PROVIDERS:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Provider OAuth '{provider}' tidak didukung. Gunakan 'google' atau 'github'.",
        )
    return normalized


def _build_token_payload(user, profile, provider: str, is_new_user: bool) -> dict:
    token = create_access_token(subject=user.id, role=user.role)
    needs_github_link = is_placeholder_github(profile.github_username) if profile else False
    serialized_user = _serialize_auth_user(user, profile)
    if needs_github_link:
        serialized_user["github_username"] = None
    return {
        "access_token": token,
        "token_type": "bearer",
        "user": serialized_user,
        "provider": provider,
        "is_new_user": is_new_user,
        "needs_github_link": needs_github_link,
    }


def _append_query_params(url: str, params: dict) -> str:
    sep = "&" if "?" in url else "?"
    return f"{url}{sep}{urlencode(params)}"


def _resolve_target_redirect(client: str, custom_redirect: Optional[str]) -> Optional[str]:
    if client == "json":
        return None
    if custom_redirect and validate_allowed_redirect(custom_redirect):
        return custom_redirect
    if client == "mobile":
        return settings.OAUTH_MOBILE_SUCCESS_URL
    return settings.OAUTH_WEB_SUCCESS_URL


@router.get("/providers", response_model=OAuthProvidersResponse)
def list_oauth_providers():
    """Status kesiapan provider OAuth 2.0 Google & GitHub tanpa mengekspos secret."""
    base = settings.API_V1_STR
    return {
        "google": {
            "enabled": is_provider_configured("google"),
            "provider": "google",
            "login_url": f"{base}/auth/oauth/google/login",
            "redirect_uri": get_provider_redirect_uri("google"),
        },
        "github": {
            "enabled": is_provider_configured("github"),
            "provider": "github",
            "login_url": f"{base}/auth/oauth/github/login",
            "redirect_uri": get_provider_redirect_uri("github"),
        },
    }


@router.get("/{provider}/login", response_model=OAuthAuthorizeResponse)
def start_oauth_login(
    provider: str,
    client: str = Query(default="web", description="Target klien: 'web', 'mobile', atau 'json'"),
    redirect_to: Optional[str] = Query(default=None, description="URL/deep link tujuan setelah callback (harus di allowlist)"),
    response_format: Optional[str] = Query(default=None, alias="format", description="Set 'json' untuk mengembalikan authorization_url"),
):
    """Memulai alur OAuth 2.0 Google/GitHub dengan parameter state anti-CSRF."""
    normalized_provider = _validate_provider(provider)
    normalized_client = client.strip().lower()
    if normalized_client not in ("web", "mobile", "json"):
        normalized_client = "web"

    if redirect_to and not validate_allowed_redirect(redirect_to):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Parameter redirect_to tidak diizinkan oleh kebijakan keamanan OAuth.",
        )

    state = create_oauth_state(
        provider=normalized_provider,
        client=normalized_client,
        redirect_to=redirect_to,
    )
    auth_url = build_authorization_url(normalized_provider, state=state)

    if response_format == "json" or normalized_client == "json":
        return {
            "provider": normalized_provider,
            "authorization_url": auth_url,
            "state": state,
        }

    return RedirectResponse(url=auth_url, status_code=status.HTTP_302_FOUND)


@router.get("/{provider}/callback")
async def oauth_callback(
    provider: str,
    request: Request,
    background_tasks: BackgroundTasks,
    code: Optional[str] = Query(default=None),
    state: Optional[str] = Query(default=None),
    error: Optional[str] = Query(default=None),
    error_description: Optional[str] = Query(default=None),
    db: Session = Depends(get_db),
):
    """Callback resmi OAuth 2.0 Google/GitHub: verifikasi state, tukar code, terbitkan JWT."""
    normalized_provider = _validate_provider(provider)
    accepts_json = "application/json" in (request.headers.get("accept") or "").lower()

    if not state:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Parameter state OAuth tidak ditemukan.",
        )

    state_payload = verify_oauth_state(state, expected_provider=normalized_provider)
    client_mode = str(state_payload.get("client") or "web")
    custom_redirect = state_payload.get("redirect_to") or None
    target_redirect = None if accepts_json else _resolve_target_redirect(client_mode, custom_redirect)

    if error:
        err_msg = error_description or error
        if target_redirect:
            return RedirectResponse(
                url=_append_query_params(
                    target_redirect,
                    {"provider": normalized_provider, "error": err_msg},
                ),
                status_code=status.HTTP_302_FOUND,
            )
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=f"OAuth dibatalkan: {err_msg}")

    if not code:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Parameter authorization code OAuth tidak ditemukan.",
        )

    try:
        if normalized_provider == "google":
            identity = await exchange_google_code(code)
        else:
            identity = await exchange_github_code(code)

        user, profile, is_new_user, should_sync_github = resolve_or_create_oauth_user(db, identity)
        if should_sync_github and not is_placeholder_github(profile.github_username):
            background_tasks.add_task(run_github_portfolio_pipeline, profile.id, db)

        payload = _build_token_payload(user, profile, normalized_provider, is_new_user)
    except HTTPException as exc:
        if target_redirect:
            return RedirectResponse(
                url=_append_query_params(
                    target_redirect,
                    {"provider": normalized_provider, "error": str(exc.detail)},
                ),
                status_code=status.HTTP_302_FOUND,
            )
        raise

    if target_redirect:
        redirect_url = _append_query_params(
            target_redirect,
            {
                "access_token": payload["access_token"],
                "token_type": "bearer",
                "provider": normalized_provider,
                "is_new_user": str(payload["is_new_user"]).lower(),
                "needs_github_link": str(payload["needs_github_link"]).lower(),
            },
        )
        return RedirectResponse(url=redirect_url, status_code=status.HTTP_302_FOUND)

    return JSONResponse(status_code=status.HTTP_200_OK, content=payload)


@router.post("/google/token", response_model=OAuthTokenResponse)
async def login_with_google_token(
    req: OAuthGoogleTokenRequest,
    db: Session = Depends(get_db),
):
    """Verifikasi Google id_token atau access_token dari SDK mobile/web dan terbitkan JWT ProjectMatch."""
    if not req.id_token and not req.access_token:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Kirimkan id_token atau access_token dari Google Sign-In.",
        )

    if req.id_token:
        identity = await verify_google_id_token(req.id_token)
    else:
        identity = await verify_google_access_token(req.access_token or "")

    user, profile, is_new_user, _ = resolve_or_create_oauth_user(db, identity)
    return _build_token_payload(user, profile, "google", is_new_user)


@router.post("/github/token", response_model=OAuthTokenResponse)
async def login_with_github_token(
    req: OAuthGitHubTokenRequest,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db),
):
    """Verifikasi GitHub access_token atau tukar authorization code dan terbitkan JWT ProjectMatch."""
    if not req.access_token and not req.code:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Kirimkan access_token atau authorization code dari GitHub OAuth.",
        )

    if req.code:
        identity = await exchange_github_code(req.code, redirect_uri=req.redirect_uri)
    else:
        identity = await fetch_github_identity(req.access_token or "")

    user, profile, is_new_user, should_sync_github = resolve_or_create_oauth_user(db, identity)
    if should_sync_github and not is_placeholder_github(profile.github_username):
        background_tasks.add_task(run_github_portfolio_pipeline, profile.id, db)

    return _build_token_payload(user, profile, "github", is_new_user)
