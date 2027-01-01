import os
from typing import List
from pydantic_settings import BaseSettings

BACKEND_DIR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

class Settings(BaseSettings):
    PROJECT_NAME: str = "ProjectMatch AI Backend"
    API_V1_STR: str = "/api/v1"
    SECRET_KEY: str = "projectmatch-super-secret-jwt-key-2026-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 43200  # 30 hari agar sesi mobile persisten

    DATABASE_URL: str = "sqlite:///./projectmatch_ai.db"

    # Dedicated ProjectMatch Admin Account (diisi lewat backend/.env)
    ADMIN_EMAIL: str = ""
    ADMIN_PASSWORD: str = ""
    ADMIN_NAME: str = "Administrator ProjectMatch AI"

    # Groq Cloud API
    GROQ_API_KEY: str = os.getenv("GROQ_API_KEY", "")
    GROQ_MODEL: str = "llama-3.1-8b-instant"

    # GitHub REST API
    GITHUB_TOKEN: str = os.getenv("GITHUB_TOKEN", "")

    # OAuth 2.0 Google & GitHub (isi kredensial dari Google Cloud Console / GitHub OAuth App di .env)
    GOOGLE_CLIENT_ID: str = ""
    GOOGLE_CLIENT_SECRET: str = ""
    GOOGLE_REDIRECT_URI: str = "http://localhost:8000/api/v1/auth/oauth/google/callback"

    GITHUB_OAUTH_CLIENT_ID: str = ""
    GITHUB_OAUTH_CLIENT_SECRET: str = ""
    GITHUB_OAUTH_REDIRECT_URI: str = "http://localhost:8000/api/v1/auth/oauth/github/callback"

    OAUTH_WEB_SUCCESS_URL: str = "http://localhost:3000/auth/callback"
    OAUTH_MOBILE_SUCCESS_URL: str = "projectmatch://auth/callback"
    OAUTH_STATE_EXPIRE_MINUTES: int = 10
    OAUTH_ALLOWED_REDIRECT_PREFIXES: List[str] = [
        "http://localhost:3000",
        "http://127.0.0.1:3000",
        "projectmatch://",
    ]

    # CORS
    CORS_ORIGINS: List[str] = [
        "http://localhost:3000",
        "http://127.0.0.1:3000",
        "http://localhost:3001"
    ]

    class Config:
        env_file = os.path.join(BACKEND_DIR, ".env")
        case_sensitive = True
        extra = "allow"

settings = Settings()
