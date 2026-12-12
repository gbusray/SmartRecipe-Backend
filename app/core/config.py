from typing import Optional

try:
    from pydantic_settings import BaseSettings, SettingsConfigDict
except ImportError:  # pragma: no cover - fallback for pydantic v1
    from pydantic import BaseSettings

    SettingsConfigDict = dict


class Settings(BaseSettings):
    """Centralized application settings loaded from the .env file."""

    # Database connection string
    database_url: str

    # Security & JWT configuration
    jwt_secret_key: str
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 1440

    # Angular frontend origin for CORS
    frontend_origin: str = "http://localhost:4200"

    # Google Gemini LLM configuration
    gemini_api_key: Optional[str] = None
    gemini_model: str = "gemini-3.5-flash"
    gemini_temperature: float = 0.2
    gemini_thinking_level: str = "low"
    gemini_timeout_seconds: int = 30

    if SettingsConfigDict is dict:
        class Config:
            env_file = ".env"
            env_file_encoding = "utf-8"
            extra = "ignore"  # Ignores POSTGRES_* Docker-only variables in .env
    else:
        model_config = SettingsConfigDict(
            env_file=".env",
            env_file_encoding="utf-8",
            extra="ignore",  # Ignores POSTGRES_* Docker-only variables in .env
        )


settings = Settings()
