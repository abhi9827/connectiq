"""User provider connections and opt-in compatibility profiles."""

from datetime import datetime
from typing import Optional
from sqlalchemy import Boolean, DateTime, ForeignKey, JSON, String
from sqlalchemy.orm import Mapped, mapped_column
from app.models.base import Base, TimestampMixin, UUIDMixin, utc_now


class UserProviderConnection(Base, UUIDMixin):
    __tablename__ = "user_provider_connections"

    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    provider: Mapped[str] = mapped_column(String(50), nullable=False)  # github, youtube, etc.
    status: Mapped[str] = mapped_column(
        String(50), default="active", nullable=False
    )  # active, expired, revoked, error
    scopes: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    access_type: Mapped[str] = mapped_column(String(50), default="read_only", nullable=False)
    granted_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
    expires_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    revoked_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )


class CompatibilityProfile(Base, UUIDMixin, TimestampMixin):
    __tablename__ = "compatibility_profiles"

    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), unique=True, index=True, nullable=False
    )
    enabled: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    shared_topics: Mapped[Optional[dict]] = mapped_column(JSON, default=list, nullable=True)
    media_preferences: Mapped[Optional[dict]] = mapped_column(JSON, default=dict, nullable=True)
    conversation_preferences: Mapped[Optional[dict]] = mapped_column(JSON, default=dict, nullable=True)
