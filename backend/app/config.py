from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings loaded from environment variables."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    # Application
    app_name: str = "AI Smart Keyboard Backend"
    app_version: str = "1.0.0"
    environment: str = "dev"
    debug: bool = False

    # Authentication
    jwt_secret: str = Field("change-me-in-production", alias="JWT_SECRET")
    jwt_algorithm: str = "HS256"
    require_auth: bool = False

    # Database
    database_url: str = "postgresql+asyncpg://postgres:postgres@localhost:5432/ai_keyboard"
    redis_url: str = "redis://localhost:6379/0"

    # AI Providers
    openai_api_key: str | None = None
    gemini_api_key: str | None = None
    anthropic_api_key: str | None = None

    default_ai_provider: str = "openai"

    # AI Limits
    free_tier_daily_ai_limit: int = 50
    guest_daily_ai_limit: int = 10

    # Monitoring
    sentry_dsn: str | None = None
    log_level: str = "INFO"

    # Networking
    request_timeout: int = 30

    # CORS
    allowed_origins: str = "*"

    @property
    def cors_origins(self) -> list[str]:
        return [origin.strip() for origin in self.allowed_origins.split(",")]

    @property
    def ai_provider(self) -> str:
        return self.default_ai_provider.lower()


settings = Settings()