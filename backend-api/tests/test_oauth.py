import os
import sys
import tempfile
import unittest
from unittest.mock import AsyncMock, patch
from urllib.parse import parse_qs, urlparse

from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

# Add backend-api root to path
BACKEND_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, BACKEND_DIR)

from app.core.config import settings
from app.core.database import Base, get_db
from app.core.security import get_password_hash
from app.main import app
from app.models.models import MahasiswaProfile, User
from app.services.oauth_service import OAuthIdentity


class TestOAuthEndpoints(unittest.TestCase):
    def setUp(self):
        self.db_fd, self.db_path = tempfile.mkstemp(suffix=".db")
        self.engine = create_engine(
            f"sqlite:///{self.db_path}",
            connect_args={"check_same_thread": False},
        )
        self.TestingSessionLocal = sessionmaker(
            autocommit=False, autoflush=False, bind=self.engine
        )
        Base.metadata.create_all(bind=self.engine)

        def override_get_db():
            db = self.TestingSessionLocal()
            try:
                yield db
            finally:
                db.close()

        app.dependency_overrides[get_db] = override_get_db
        self.client = TestClient(app)

        # Save original settings
        self._orig_settings = (
            settings.GOOGLE_CLIENT_ID,
            settings.GOOGLE_CLIENT_SECRET,
            settings.GITHUB_OAUTH_CLIENT_ID,
            settings.GITHUB_OAUTH_CLIENT_SECRET,
        )

    def tearDown(self):
        (
            settings.GOOGLE_CLIENT_ID,
            settings.GOOGLE_CLIENT_SECRET,
            settings.GITHUB_OAUTH_CLIENT_ID,
            settings.GITHUB_OAUTH_CLIENT_SECRET,
        ) = self._orig_settings
        app.dependency_overrides.clear()
        self.engine.dispose()
        os.close(self.db_fd)
        if os.path.exists(self.db_path):
            os.remove(self.db_path)

    def _enable_oauth(self):
        settings.GOOGLE_CLIENT_ID = "test-google-client-id"
        settings.GOOGLE_CLIENT_SECRET = "test-google-client-secret"
        settings.GITHUB_OAUTH_CLIENT_ID = "test-github-client-id"
        settings.GITHUB_OAUTH_CLIENT_SECRET = "test-github-client-secret"

    def test_providers_status_reflects_configuration(self):
        settings.GOOGLE_CLIENT_ID = ""
        settings.GOOGLE_CLIENT_SECRET = ""
        settings.GITHUB_OAUTH_CLIENT_ID = ""
        settings.GITHUB_OAUTH_CLIENT_SECRET = ""

        res = self.client.get("/api/v1/auth/oauth/providers")
        self.assertEqual(res.status_code, 200)
        data = res.json()
        self.assertFalse(data["google"]["enabled"])
        self.assertFalse(data["github"]["enabled"])

        # Login returns 503 with clear config hint when credentials are missing
        res_login = self.client.get("/api/v1/auth/oauth/google/login?client=json")
        self.assertEqual(res_login.status_code, 503)
        self.assertIn("GOOGLE_CLIENT_ID", res_login.json()["detail"])

        self._enable_oauth()
        res2 = self.client.get("/api/v1/auth/oauth/providers")
        self.assertEqual(res2.status_code, 200)
        self.assertTrue(res2.json()["google"]["enabled"])
        self.assertTrue(res2.json()["github"]["enabled"])

    def test_login_url_generation_and_open_redirect_protection(self):
        self._enable_oauth()

        # Valid JSON authorize URL for Google
        res = self.client.get("/api/v1/auth/oauth/google/login?client=json")
        self.assertEqual(res.status_code, 200)
        data = res.json()
        self.assertEqual(data["provider"], "google")
        self.assertIn("https://accounts.google.com/o/oauth2/v2/auth?", data["authorization_url"])
        self.assertIn(f"state={data['state']}", data["authorization_url"])

        # Valid 302 redirect for GitHub
        res_gh = self.client.get(
            "/api/v1/auth/oauth/github/login?client=mobile",
            follow_redirects=False,
        )
        self.assertEqual(res_gh.status_code, 302)
        self.assertIn("https://github.com/login/oauth/authorize?", res_gh.headers["location"])

        # Reject disallowed external redirect_to
        res_evil = self.client.get(
            "/api/v1/auth/oauth/google/login?client=web&redirect_to=https://evil.example.com/steal"
        )
        self.assertEqual(res_evil.status_code, 400)

        # Reject unsupported provider
        res_bad = self.client.get("/api/v1/auth/oauth/facebook/login")
        self.assertEqual(res_bad.status_code, 404)

    def test_callback_rejects_invalid_or_missing_state(self):
        self._enable_oauth()
        res_missing = self.client.get("/api/v1/auth/oauth/google/callback?code=abc")
        self.assertEqual(res_missing.status_code, 400)

        res_bad = self.client.get("/api/v1/auth/oauth/google/callback?code=abc&state=tampered")
        self.assertEqual(res_bad.status_code, 400)

        # Mismatched provider state must fail
        google_state = self.client.get("/api/v1/auth/oauth/google/login?client=json").json()["state"]
        res_mismatch = self.client.get(
            f"/api/v1/auth/oauth/github/callback?code=abc&state={google_state}"
        )
        self.assertEqual(res_mismatch.status_code, 400)

    def test_google_oauth_creates_user_and_allows_first_time_github_bind(self):
        self._enable_oauth()
        google_identity = OAuthIdentity(
            provider="google",
            provider_user_id="g-12345",
            email="Budi.Google@student.uns.ac.id",
            full_name="Budi Google",
            email_verified=True,
        )

        # 1. Start login and simulate callback
        state = self.client.get("/api/v1/auth/oauth/google/login?client=json").json()["state"]
        with patch(
            "app.routers.oauth.exchange_google_code",
            new=AsyncMock(return_value=google_identity),
        ):
            res = self.client.get(
                f"/api/v1/auth/oauth/google/callback?code=valid-code&state={state}",
                headers={"Accept": "application/json"},
            )
        self.assertEqual(res.status_code, 200)
        payload = res.json()
        self.assertEqual(payload["provider"], "google")
        self.assertTrue(payload["is_new_user"])
        self.assertTrue(payload["needs_github_link"])
        self.assertEqual(payload["user"]["email"], "budi.google@student.uns.ac.id")
        self.assertIsNone(payload["user"]["github_username"])
        token = payload["access_token"]

        # 2. First-time GitHub binding via PUT /profiles/me is ALLOWED for Google OAuth user
        headers = {"Authorization": f"Bearer {token}"}
        bind_res = self.client.put(
            "/api/v1/profiles/me",
            json={"github_username": "budigithub"},
            headers=headers,
        )
        self.assertEqual(bind_res.status_code, 200)
        self.assertEqual(bind_res.json()["github_username"], "budigithub")

        # 3. Attempting to change GitHub username a SECOND time is REJECTED (1 Akun = 1 GitHub)
        change_res = self.client.put(
            "/api/v1/profiles/me",
            json={"github_username": "anothergithub"},
            headers=headers,
        )
        self.assertEqual(change_res.status_code, 400)

        # 4. Subsequent GitHub OAuth login with SAME email but DIFFERENT GitHub username -> 409 Conflict
        wrong_gh = OAuthIdentity(
            provider="github",
            provider_user_id="gh-999",
            email="budi.google@student.uns.ac.id",
            full_name="Budi Google",
            email_verified=True,
            github_username="impostorgithub",
        )
        with patch(
            "app.routers.oauth.fetch_github_identity",
            new=AsyncMock(return_value=wrong_gh),
        ):
            conflict_res = self.client.post(
                "/api/v1/auth/oauth/github/token",
                json={"access_token": "gho_fake_but_mocked"},
            )
        self.assertEqual(conflict_res.status_code, 409)

    def test_github_oauth_new_user_and_mobile_redirect(self):
        self._enable_oauth()
        gh_identity = OAuthIdentity(
            provider="github",
            provider_user_id="gh-777",
            email="siti.dev@student.uns.ac.id",
            full_name="Siti Developer",
            email_verified=True,
            github_username="sitidev",
        )

        # Mobile flow redirects to projectmatch://auth/callback?access_token=...
        init_res = self.client.get(
            "/api/v1/auth/oauth/github/login?client=mobile",
            follow_redirects=False,
        )
        parsed_auth = urlparse(init_res.headers["location"])
        state = parse_qs(parsed_auth.query)["state"][0]

        with (
            patch(
                "app.routers.oauth.exchange_github_code",
                new=AsyncMock(return_value=gh_identity),
            ),
            patch(
                "app.routers.oauth.run_github_portfolio_pipeline",
                new=AsyncMock(return_value=None),
            ),
        ):
            cb_res = self.client.get(
                f"/api/v1/auth/oauth/github/callback?code=gh-code&state={state}",
                follow_redirects=False,
            )

        self.assertEqual(cb_res.status_code, 302)
        loc = cb_res.headers["location"]
        self.assertTrue(loc.startswith("projectmatch://auth/callback?"))
        query = parse_qs(urlparse(loc).query)
        self.assertIn("access_token", query)
        self.assertEqual(query["provider"], ["github"])
        self.assertEqual(query["is_new_user"], ["true"])
        self.assertEqual(query["needs_github_link"], ["false"])

        # Logging in again via GitHub OAuth returns is_new_user=False
        with patch(
            "app.routers.oauth.fetch_github_identity",
            new=AsyncMock(return_value=gh_identity),
        ):
            repeat_res = self.client.post(
                "/api/v1/auth/oauth/github/token",
                json={"access_token": "gho_repeat"},
            )
        self.assertEqual(repeat_res.status_code, 200)
        self.assertFalse(repeat_res.json()["is_new_user"])
        self.assertEqual(repeat_res.json()["user"]["github_username"], "sitidev")

    def test_google_token_blocks_admin_and_inactive_users(self):
        self._enable_oauth()
        db = self.TestingSessionLocal()
        admin_user = User(
            email="admin@projectmatch.ac.id",
            password_hash=get_password_hash("AdminPass123!"),
            role="admin",
            is_active=True,
        )
        inactive_user = User(
            email="nonaktif@student.uns.ac.id",
            password_hash=get_password_hash("Pass123!"),
            role="mahasiswa",
            is_active=False,
        )
        db.add_all([admin_user, inactive_user])
        db.flush()
        db.add(
            MahasiswaProfile(
                user_id=inactive_user.id,
                full_name="Nonaktif",
                nim="V3925999",
                github_username="nonaktifgh",
                processing_status="pending",
            )
        )
        db.commit()
        db.close()

        # Admin rejected with 403
        with patch(
            "app.routers.oauth.verify_google_id_token",
            new=AsyncMock(
                return_value=OAuthIdentity(
                    provider="google",
                    provider_user_id="g-admin",
                    email="admin@projectmatch.ac.id",
                    full_name="Admin",
                    email_verified=True,
                )
            ),
        ):
            res_admin = self.client.post(
                "/api/v1/auth/oauth/google/token",
                json={"id_token": "fake-id-token"},
            )
        self.assertEqual(res_admin.status_code, 403)

        # Inactive user rejected with 403
        with patch(
            "app.routers.oauth.verify_google_id_token",
            new=AsyncMock(
                return_value=OAuthIdentity(
                    provider="google",
                    provider_user_id="g-inactive",
                    email="nonaktif@student.uns.ac.id",
                    full_name="Nonaktif",
                    email_verified=True,
                )
            ),
        ):
            res_inactive = self.client.post(
                "/api/v1/auth/oauth/google/token",
                json={"id_token": "fake-id-token"},
            )
        self.assertEqual(res_inactive.status_code, 403)


if __name__ == "__main__":
    unittest.main(verbosity=2)
