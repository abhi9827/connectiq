"""Usage Limits, Counters, and Provider Usage database models."""

from datetime import datetime
from typing import Optional
from sqlalchemy import DateTime, ForeignKey, Integer, String, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column
from app.models.base import Base, UUIDMixin, utc_now


class UsageLimit(Base, UUIDMixin):
    """Configurable system quotas per tier."""
    __tablename__ = "usage_limits"
    __table_args__ = (
        UniqueConstraint("tier", "resource_type", name="uq_tier_resource"),
    )

    tier: Mapped[str] = mapped_column(String(50), default="free", nullable=False)
    resource_type: Mapped[str] = mapped_column(
        String(50), nullable=False
    )  # searches_per_day, research_per_day, ai_questions_per_day
    daily_limit: Mapped[int] = mapped_column(Integer, default=100, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )


class UsageCounter(Base, UUIDMixin):
    """Tracks active user consumption within the current rate window."""
    __tablename__ = "usage_counters"
    __table_args__ = (
        UniqueConstraint("user_id", "resource_type", "period_start", name="uq_user_resource_period"),
    )

    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    resource_type: Mapped[str] = mapped_column(String(50), index=True, nullable=False)
    count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    period_start: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
    reset_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False
    )


class ProviderUsage(Base, UUIDMixin):
    """Tracks external provider request quotas and remaining limits."""
    __tablename__ = "provider_usage"

    provider: Mapped[str] = mapped_column(String(50), index=True, nullable=False)
    user_id: Mapped[Optional[str]] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="SET NULL"), index=True, nullable=True
    )
    endpoint: Mapped[str] = mapped_column(String(255), nullable=False)
    request_count: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    success_count: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    failure_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    rate_limit_remaining: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)
    period_start: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
    period_end: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
