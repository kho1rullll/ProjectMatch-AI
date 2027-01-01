import secrets
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from typing import Optional, Tuple
from urllib.parse import urlencode

import httpx
import jwt
from fastapi import HTTPException, status
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import get_password_hash
from app.models.models import User, MahasiswaProfile

PLACEHOLDER_GITHUB_PREFIX = "pending-gh-"
SUPPORTED_OAUTH_PROVIDERS = ("google", "github")


@dataclass
class OAuthIdentity:
    provider: str
    provider_user_id: str
    email: str
    full_name: str
    email_verified: bool
    github_username: Optional[str] = None
    avatar_url: Optional[str] = None


def is_placeholder_github(username: Optional[str]) -> bool:
    """True jika username GitHub masih placeholder hasil registrasi Google OAuth."""
    if not username:
        return True
    return username.strip().lower().startswith(PLACEHOLDER_GITHUB_PREFIX)


def is_provider_configured(provider: str) -> bool:
    if provider == "google":
        return bool(settings.GOOGLE_CLIENT_ID.strip() and settings.GOOGLE_CLIENT_SECRET.strip())
    if provider == "github":
        return bool(settings.GITHUB_OAUTH_CLIENT_ID.strip() and settings.GITHUB_OAUTH_CLIENT_SECRET.strip())
    return False


def get_provider_redirect_uri(provider: str) -> str:
    if provider == "google":
        return settings.GOOGLE_REDIRECT_URI.strip()
    if provider == "github":
        return settings.GITHUB_OAUTH_REDIRECT_URI.strip()
    raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Provider OAuth tidak dikenal.")


def validate_allowed_redirect(url: str) -> bool:
    """Mencegah Open Redirect dengan allowlist prefix resmi web & deep link mobile."""
    cleaned = (url or "").strip()
    if not cleaned:
        return False
    return any(cleaned.startswith(prefix) for prefix in settings.OAUTH_ALLOWED_REDIRECT_PREFIXES)


def create_oauth_state(provider: str, client: str = "web", redirect_to: Optional[str] = None) -> str:
    """Buat parameter `state` bertanda tangan JWT untuk proteksi CSRF pada alur OAuth."""
    now = datetime.now(timezone.utc)
    payload = {
        "purpose": "oauth_state",
        "provider": provider,
        "client": client,
        "redirect_to": redirect_to or "",
        "nonce": secrets.token_urlsafe(16),
        "iat": now,
        "exp": now + timedelta(minutes=settings.OAUTH_STATE_EXPIRE_MINUTES),
    }
    return jwt.encode(payload, settings.SECRET_KEY, algorithm=settings.ALGORITHM)


def verify_oauth_state(state_token: str, expected_provider: str) -> dict:
    """Verifikasi tanda tangan, masa berlaku, dan kesesuaian provider pada parameter `state`."""
    try:
        payload = jwt.decode(state_token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
    except jwt.PyJWTError:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Parameter state OAuth tidak valid atau sudah kedaluwarsa.",
        )

    if payload.get("purpose") != "oauth_state" or payload.get("provider") != expected_provider:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Parameter state OAuth tidak sesuai dengan provider.",
        )
    return payload


def build_authorization_url(provider: str, state: str, redirect_uri: Optional[str] = None) -> str:
    """Susun URL otorisasi OAuth 2.0 resmi Google atau GitHub."""
    if not is_provider_configured(provider):
        if provider == "google":
            missing = "GOOGLE_CLIENT_ID dan GOOGLE_CLIENT_SECRET"
        else:
            missing = "GITHUB_OAUTH_CLIENT_ID dan GITHUB_OAUTH_CLIENT_SECRET"
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=f"OAuth {provider.capitalize()} belum dikonfigurasi. Isi {missing} di backend-api/.env.",
        )

    callback_uri = (redirect_uri or get_provider_redirect_uri(provider)).strip()

    if provider == "google":
        params = {
            "client_id": settings.GOOGLE_CLIENT_ID.strip(),
            "redirect_uri": callback_uri,
            "response_type": "code",
            "scope": "openid email profile",
            "state": state,
            "access_type": "online",
            "prompt": "select_account",
        }
        return f"https://accounts.google.com/o/oauth2/v2/auth?{urlencode(params)}"

    if provider == "github":
        params = {
            "client_id": settings.GITHUB_OAUTH_CLIENT_ID.strip(),
            "redirect_uri": callback_uri,
            "scope": "read:user user:email",
            "state": state,
        }
        return f"https://github.com/login/oauth/authorize?{urlencode(params)}"

    raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Provider OAuth tidak dikenal.")


async def exchange_google_code(code: str, redirect_uri: Optional[str] = None) -> OAuthIdentity:
    """Tukar authorization code Google ke token lalu verifikasi identitas pengguna."""
    if not is_provider_configured("google"):
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="OAuth Google belum dikonfigurasi di backend.",
        )

    callback_uri = (redirect_uri or settings.GOOGLE_REDIRECT_URI).strip()
    async with httpx.AsyncClient(timeout=15.0) as client:
        token_res = await client.post(
            "https://oauth2.googleapis.com/token",
            data={
                "code": code,
                "client_id": settings.GOOGLE_CLIENT_ID.strip(),
                "client_secret": settings.GOOGLE_CLIENT_SECRET.strip(),
                "redirect_uri": callback_uri,
                "grant_type": "authorization_code",
            },
            headers={"Accept": "application/json"},
        )

    if token_res.status_code != 200:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Gagal menukar authorization code dengan Google OAuth.",
        )

    token_data = token_res.json()
    id_token = token_data.get("id_token")
    access_token = token_data.get("access_token")
    if id_token:
        return await verify_google_id_token(id_token)
    if access_token:
        return await verify_google_access_token(access_token)

    raise HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Respons token Google OAuth tidak menyertakan id_token atau access_token.",
    )


async def verify_google_id_token(id_token: str) -> OAuthIdentity:
    """Verifikasi Google ID Token lewat endpoint resmi Google tokeninfo."""
    async with httpx.AsyncClient(timeout=15.0) as client:
        res = await client.get(
            "https://oauth2.googleapis.com/tokeninfo",
            params={"id_token": id_token},
        )

    if res.status_code != 200:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Google ID token tidak valid atau sudah kedaluwarsa.",
        )

    info = res.json()
    expected_client_id = settings.GOOGLE_CLIENT_ID.strip()
    if expected_client_id and info.get("aud") != expected_client_id:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Audience Google ID token tidak cocok dengan GOOGLE_CLIENT_ID aplikasi.",
        )

    if info.get("iss") not in ("https://accounts.google.com", "accounts.google.com"):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Issuer Google ID token tidak valid.",
        )

    email = (info.get("email") or "").strip().lower()
    email_verified = str(info.get("email_verified", "")).lower() == "true"
    if not email or not email_verified:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Akun Google harus memiliki alamat email yang terverifikasi.",
        )

    return OAuthIdentity(
        provider="google",
        provider_user_id=str(info.get("sub") or ""),
        email=email,
        full_name=(info.get("name") or email.split("@")[0]).strip(),
        email_verified=True,
        avatar_url=info.get("picture"),
    )


async def verify_google_access_token(access_token: str) -> OAuthIdentity:
    """Verifikasi Google OAuth access_token lewat endpoint userinfo resmi."""
    async with httpx.AsyncClient(timeout=15.0) as client:
        res = await client.get(
            "https://www.googleapis.com/oauth2/v3/userinfo",
            headers={"Authorization": f"Bearer {access_token}"},
        )

    if res.status_code != 200:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Google access token tidak valid atau sudah kedaluwarsa.",
        )

    info = res.json()
    email = (info.get("email") or "").strip().lower()
    email_verified = bool(info.get("email_verified"))
    if not email or not email_verified:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Akun Google harus memiliki alamat email yang terverifikasi.",
        )

    return OAuthIdentity(
        provider="google",
        provider_user_id=str(info.get("sub") or ""),
        email=email,
        full_name=(info.get("name") or email.split("@")[0]).strip(),
        email_verified=True,
        avatar_url=info.get("picture"),
    )


async def exchange_github_code(code: str, redirect_uri: Optional[str] = None) -> OAuthIdentity:
    """Tukar authorization code GitHub ke access token lalu ambil profil & email terverifikasi."""
    if not is_provider_configured("github"):
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="OAuth GitHub belum dikonfigurasi di backend.",
        )

    callback_uri = (redirect_uri or settings.GITHUB_OAUTH_REDIRECT_URI).strip()
    async with httpx.AsyncClient(timeout=15.0) as client:
        token_res = await client.post(
            "https://github.com/login/oauth/access_token",
            json={
                "client_id": settings.GITHUB_OAUTH_CLIENT_ID.strip(),
                "client_secret": settings.GITHUB_OAUTH_CLIENT_SECRET.strip(),
                "code": code,
                "redirect_uri": callback_uri,
            },
            headers={"Accept": "application/json"},
        )

    if token_res.status_code != 200:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Gagal menukar authorization code dengan GitHub OAuth.",
        )

    token_data = token_res.json()
    access_token = token_data.get("access_token")
    if not access_token:
        err_desc = token_data.get("error_description") or token_data.get("error") or "Token GitHub kosong."
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"GitHub OAuth ditolak: {err_desc}",
        )

    return await fetch_github_identity(access_token)


async def fetch_github_identity(access_token: str) -> OAuthIdentity:
    """Ambil data akun GitHub & email terverifikasi menggunakan GitHub OAuth access_token."""
    headers = {
        "Authorization": f"Bearer {access_token}",
        "Accept": "application/vnd.github+json",
        "User-Agent": "ProjectMatch-AI",
    }
    async with httpx.AsyncClient(timeout=15.0) as client:
        user_res = await client.get("https://api.github.com/user", headers=headers)
        if user_res.status_code != 200:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="GitHub access token tidak valid atau sudah kedaluwarsa.",
            )
        user_data = user_res.json()

        emails_res = await client.get("https://api.github.com/user/emails", headers=headers)
        verified_email = ""
        if emails_res.status_code == 200 and isinstance(emails_res.json(), list):
            emails = emails_res.json()
            primary_verified = next(
                (e for e in emails if e.get("primary") and e.get("verified") and e.get("email")),
                None,
            )
            any_verified = next(
                (e for e in emails if e.get("verified") and e.get("email")),
                None,
            )
            chosen = primary_verified or any_verified
            if chosen:
                verified_email = str(chosen["email"]).strip().lower()

        if not verified_email and user_data.get("email"):
            verified_email = str(user_data["email"]).strip().lower()

    github_login = str(user_data.get("login") or "").strip()
    if not github_login:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Profil GitHub tidak menyertakan username.",
        )
    if not verified_email:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Akun GitHub tidak memiliki alamat email terverifikasi. Verifikasi email Anda di GitHub terlebih dahulu.",
        )

    return OAuthIdentity(
        provider="github",
        provider_user_id=str(user_data.get("id") or ""),
        email=verified_email,
        full_name=(user_data.get("name") or github_login).strip(),
        email_verified=True,
        github_username=github_login,
        avatar_url=user_data.get("avatar_url"),
    )


def _generate_unique_nim(db: Session, prefix: str) -> str:
    """Bangkitkan NIM placeholder unik <= 20 karakter untuk pengguna baru via OAuth."""
    for _ in range(10):
        candidate = f"{prefix}-{secrets.token_hex(5).upper()}"
        if not db.query(MahasiswaProfile).filter(func.upper(MahasiswaProfile.nim) == candidate).first():
            return candidate
    return f"{prefix}-{secrets.token_hex(6).upper()}"[:20]


def _generate_placeholder_github(db: Session) -> str:
    """Bangkitkan username placeholder unik untuk akun baru Google OAuth sebelum tautan GitHub pertama."""
    for _ in range(10):
        candidate = f"{PLACEHOLDER_GITHUB_PREFIX}{secrets.token_hex(6)}"
        if not db.query(MahasiswaProfile).filter(func.lower(MahasiswaProfile.github_username) == candidate).first():
            return candidate
    return f"{PLACEHOLDER_GITHUB_PREFIX}{secrets.token_hex(8)}"


def resolve_or_create_oauth_user(
    db: Session,
    identity: OAuthIdentity,
) -> Tuple[User, MahasiswaProfile, bool, bool]:
    """
    Cocokkan atau daftarkan akun mahasiswa dari identitas OAuth terverifikasi.

    Returns:
        (user, profile, is_new_user, should_sync_github)
    """
    email = identity.email.strip().lower()

    if identity.provider == "github":
        github_login = (identity.github_username or "").strip()
        if not github_login:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Username GitHub tidak tersedia dari respons OAuth.",
            )

        # 1. Cek apakah username GitHub sudah terikat ke suatu profil mahasiswa
        existing_profile = db.query(MahasiswaProfile).filter(
            func.lower(MahasiswaProfile.github_username) == github_login.lower()
        ).first()
        if existing_profile:
            user = db.query(User).filter(User.id == existing_profile.user_id).first()
            if not user:
                raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Akun pengguna tidak ditemukan.")
            if not user.is_active:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Akun ini telah dinonaktifkan oleh administrator.",
                )
            if user.role != "mahasiswa":
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Akun Administrator hanya dapat login menggunakan email dan kata sandi.",
                )
            return user, existing_profile, False, False

        # 2. Cek apakah email sudah terdaftar
        existing_user = db.query(User).filter(func.lower(User.email) == email).first()
        if existing_user:
            if not existing_user.is_active:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Akun ini telah dinonaktifkan oleh administrator.",
                )
            if existing_user.role != "mahasiswa":
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Akun Administrator hanya dapat login menggunakan email dan kata sandi.",
                )
            profile = db.query(MahasiswaProfile).filter(MahasiswaProfile.user_id == existing_user.id).first()
            if profile:
                # Tegakkan aturan 1 Akun = 1 GitHub jika sudah terikat ke akun GitHub asli berbeda
                if not is_placeholder_github(profile.github_username) and (
                    profile.github_username.lower() != github_login.lower()
                ):
                    raise HTTPException(
                        status_code=status.HTTP_409_CONFLICT,
                        detail=(
                            f"Email ini sudah terikat permanen dengan akun GitHub @{profile.github_username} "
                            "(Kebijakan 1 Akun = 1 GitHub)."
                        ),
                    )
                # Jika masih placeholder (mis. hasil daftar via Google OAuth), ikat GitHub untuk pertama kali
                profile.github_username = github_login
                profile.processing_status = "pending"
                db.commit()
                db.refresh(profile)
                return existing_user, profile, False, True

            profile = MahasiswaProfile(
                user_id=existing_user.id,
                full_name=identity.full_name,
                nim=_generate_unique_nim(db, "GH"),
                program_studi="D3 Teknik Informatika PSDKU Madiun UNS",
                angkatan=2025,
                github_username=github_login,
                processing_status="pending",
            )
            db.add(profile)
            db.commit()
            db.refresh(profile)
            return existing_user, profile, False, True

        # 3. Pengguna baru via GitHub OAuth
        new_user = User(
            email=email,
            password_hash=get_password_hash(secrets.token_urlsafe(32)),
            role="mahasiswa",
            is_active=True,
        )
        db.add(new_user)
        db.flush()

        new_profile = MahasiswaProfile(
            user_id=new_user.id,
            full_name=identity.full_name,
            nim=_generate_unique_nim(db, "GH"),
            program_studi="D3 Teknik Informatika PSDKU Madiun UNS",
            angkatan=2025,
            github_username=github_login,
            processing_status="pending",
        )
        db.add(new_profile)
        db.commit()
        db.refresh(new_user)
        db.refresh(new_profile)
        return new_user, new_profile, True, True

    if identity.provider == "google":
        existing_user = db.query(User).filter(func.lower(User.email) == email).first()
        if existing_user:
            if not existing_user.is_active:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Akun ini telah dinonaktifkan oleh administrator.",
                )
            if existing_user.role != "mahasiswa":
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Akun Administrator hanya dapat login menggunakan email dan kata sandi.",
                )
            profile = db.query(MahasiswaProfile).filter(MahasiswaProfile.user_id == existing_user.id).first()
            if not profile:
                profile = MahasiswaProfile(
                    user_id=existing_user.id,
                    full_name=identity.full_name,
                    nim=_generate_unique_nim(db, "GG"),
                    program_studi="D3 Teknik Informatika PSDKU Madiun UNS",
                    angkatan=2025,
                    github_username=_generate_placeholder_github(db),
                    processing_status="pending",
                )
                db.add(profile)
                db.commit()
                db.refresh(profile)
            return existing_user, profile, False, False

        # Pengguna baru via Google OAuth
        new_user = User(
            email=email,
            password_hash=get_password_hash(secrets.token_urlsafe(32)),
            role="mahasiswa",
            is_active=True,
        )
        db.add(new_user)
        db.flush()

        new_profile = MahasiswaProfile(
            user_id=new_user.id,
            full_name=identity.full_name,
            nim=_generate_unique_nim(db, "GG"),
            program_studi="D3 Teknik Informatika PSDKU Madiun UNS",
            angkatan=2025,
            github_username=_generate_placeholder_github(db),
            processing_status="pending",
        )
        db.add(new_profile)
        db.commit()
        db.refresh(new_user)
        db.refresh(new_profile)
        return new_user, new_profile, True, False

    raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Provider OAuth tidak dikenal.")
