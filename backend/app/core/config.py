"""Application configuration using Pydantic Settings."""

from typing import List, Literal
from pydantic import Field, field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    # Application
    APP_NAME: str = "LINKLENS"
    APP_ENV: Literal["development", "testing", "production"] = "development"
    DEBUG: bool = True
    API_V1_STR: str = "/api/v1"
    SECRET_KEY: str = "linklens-dev-secret-key-change-in-production-min-32-chars"
    ALLOWED_ORIGINS: List[str] = Field(default_factory=lambda: ["*"])

    @field_validator("ALLOWED_ORIGINS", mode="before")
    @classmethod
    def assemble_cors_origins(cls, v):
        if isinstance(v, str):
            if v.startswith("[") and v.endswith("]"):
                import json
                try:
                    return json.loads(v)
                except Exception:
                    pass
            return [i.strip() for i in v.split(",") if i.strip()]
        elif isinstance(v, list):
            return v
        return ["*"]

    # Database: Supports Supabase PostgreSQL and local SQLite
    DATABASE_URL: str = "sqlite+aiosqlite:///./linklens.db"

    # Supabase Configuration
    SUPABASE_URL: str = ""
    SUPABASE_ANON_KEY: str = ""
    SUPABASE_SERVICE_ROLE_KEY: str = ""
    SUPABASE_JWT_SECRET: str = ""

    # Provider Mode: 'mock' (100% free) or 'real'
    PROVIDER_MODE: Literal["mock", "real"] = "mock"

    # External Provider Credentials (Optional)
    GITHUB_TOKEN: str = ""
    YOUTUBE_API_KEY: str = ""
    REDDIT_CLIENT_ID: str = ""
    REDDIT_CLIENT_SECRET: str = ""

    # AI Configuration: 'mock' or 'ollama'
    AI_PROVIDER: Literal["mock", "ollama"] = "mock"
    OLLAMA_BASE_URL: str = "http://localhost:11434"
    OLLAMA_MODEL: str = "llama3.2"

    # Freshness Thresholds (Days)
    FRESHNESS_FRESH_DAYS: int = 7
    FRESHNESS_RECENT_DAYS: int = 30

    # Rate Limiting
    RATE_LIMIT_SEARCH_PER_MINUTE: int = 60
    RATE_LIMIT_RESEARCH_PER_HOUR: int = 5
    RATE_LIMIT_AI_PER_HOUR: int = 30

    @property
    def is_sqlite(self) -> bool:
        return "sqlite" in self.DATABASE_URL.lower()

    @property
    def is_postgres(self) -> bool:
        return "postgres" in self.DATABASE_URL.lower()


settings = Settings()
