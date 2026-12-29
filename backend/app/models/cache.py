"""PostgreSQL/database backed API response caching model."""

from datetime import datetime
from sqlalchemy import DateTime, JSON, String
from sqlalchemy.orm import Mapped, mapped_column
from app.models.base import Base, UUIDMixin, utc_now


class APICache(Base, UUIDMixin):
    __tablename__ = "api_cache"

    provider: Mapped[str] = mapped_column(String(50), index=True, nullable=False)
    request_hash: Mapped[str] = mapped_column(String(64), unique=True, index=True, nullable=False)
    response_json: Mapped[dict] = mapped_column(JSON, nullable=False)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), index=True, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
