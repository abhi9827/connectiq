"""Source database model."""

from datetime import datetime
from typing import Optional
from sqlalchemy import DateTime, Float, String
from sqlalchemy.orm import Mapped, mapped_column
from app.models.base import Base, UUIDMixin, utc_now


class Source(Base, UUIDMixin):
    __tablename__ = "sources"

    provider: Mapped[str] = mapped_column(String(50), index=True, nullable=False)
    url: Mapped[str] = mapped_column(String(2048), index=True, nullable=False)
    title: Mapped[Optional[str]] = mapped_column(String(512), nullable=True)
    domain: Mapped[Optional[str]] = mapped_column(String(255), index=True, nullable=True)
    author: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    published_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    retrieved_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        nullable=False,
    )
    content_hash: Mapped[Optional[str]] = mapped_column(String(64), index=True, nullable=True)
    visibility: Mapped[str] = mapped_column(
        String(50),
        default="public",
        nullable=False,
    )  # public, authorized, user_provided, limited, unknown
    source_type: Mapped[str] = mapped_column(
        String(50),
        default="other",
        nullable=False,
    )  # profile, post, video, comment, article, blog, repository, organization_page, public_document, other
    reliability_level: Mapped[float] = mapped_column(Float, default=0.90, nullable=False)
    first_seen_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=True
    )
    last_seen_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=True
    )
    last_verified_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=True
    )
    expires_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        nullable=False,
    )
