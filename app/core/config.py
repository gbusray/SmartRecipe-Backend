from typing import List, Literal, Optional

try:
    from pydantic_settings import BaseSettings, SettingsConfigDict
except ImportError:  # pragma: no cover - fallback for pydantic v1
    from pydantic import BaseSettings

    SettingsConfigDict = dict


class Settings(BaseSettings):
    """Centralized application settings loaded from the .env file."""

    # Runtime environment ('development' or 'production')
    app_env: Literal["development", "production"] = "development"

    # Database connection string
    database_url: str

    # Security & JWT configuration
    jwt_secret_key: str
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 1440
    google_client_id: Optional[str] = None

    # Allowed Angular frontend origins for CORS (single legacy var + comma-separated list)
    # Note: root domain gbusray.com / www.gbusray.com is reserved for personal website.
    frontend_origin: str = "http://localhost:4200"
    cors_origins: str = "http://localhost:4200,https://smartrecipe.gbusray.com"

    # Google Gemini LLM configuration
    gemini_api_key: Optional[str] = None
    gemini_model: str = "gemini-3.5-flash"
    gemini_temperature: float = 0.2
    gemini_thinking_level: str = "low"
    gemini_timeout_seconds: int = 30

    # Optional SMTP email delivery (e.g., Gmail App Password or Resend SMTP)
    smtp_host: Optional[str] = None
    smtp_port: int = 587
    smtp_username: Optional[str] = None
    smtp_password: Optional[str] = None
    smtp_from_email: Optional[str] = None
    smtp_use_tls: bool = True

    @property
    def is_smtp_configured(self) -> bool:
        return bool(self.smtp_host and self.smtp_username and self.smtp_password)

    @property
    def is_production(self) -> bool:
        return self.app_env == "production"

    @property
    def allowed_origins(self) -> List[str]:
        """Merge frontend_origin and comma-separated cors_origins without duplicates."""
        raw_items = [self.frontend_origin, *self.cors_origins.split(",")]
        cleaned: List[str] = []
        for item in raw_items:
            origin = item.strip().rstrip("/")
            if origin and origin not in cleaned:
                cleaned.append(origin)
        return cleaned

    if SettingsConfigDict is dict:
        class Config:
            env_file = ".env"
            env_file_encoding = "utf-8"
            extra = "ignore"  # Ignores POSTGRES_* Docker-only variables in .env
    else:
        model_config = SettingsConfigDict(
            env_file=".env",
            env_file_encoding="utf-8",
            extra = "ignore",  # Ignores POSTGRES_* Docker-only variables in .env
        )


settings = Settings()
