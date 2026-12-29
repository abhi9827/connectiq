"""MediaAsset database model for images and assets with moderation and provenance."""

from datetime import datetime
from typing import Optional
from sqlalchemy import DateTime, ForeignKey, Integer, String
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.models.base import Base, UUIDMixin, utc_now


class MediaAsset(Base, UUIDMixin):
    __tablename__ = "media_assets"

    person_id: Mapped[Optional[str]] = mapped_column(
        String(36), ForeignKey("people.id", ondelete="CASCADE"), index=True, nullable=True
    )
    source_id: Mapped[Optional[str]] = mapped_column(
        String(36), ForeignKey("sources.id", ondelete="SET NULL"), index=True, nullable=True
    )
    provider: Mapped[str] = mapped_column(String(50), index=True, nullable=False)
    source_url: Mapped[str] = mapped_column(String(2048), nullable=False)
    storage_path: Mapped[Optional[str]] = mapped_column(String(1024), nullable=True)
    media_type: Mapped[str] = mapped_column(
        String(50), default="image", nullable=False
    )  # image, avatar, banner, document
    mime_type: Mapped[Optional[str]] = mapped_column(String(100), nullable=True)
    width: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)
    height: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)
    thumbnail_url: Mapped[Optional[str]] = mapped_column(String(2048), nullable=True)
    visibility: Mapped[str] = mapped_column(
        String(50), default="public", nullable=False
    )  # public, authorized, user_provided, limited, unavailable
    moderation_status: Mapped[str] = mapped_column(
        String(50), default="approved", nullable=False
    )  # pending, approved, rejected
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False
    )

    # Relationships
    person = relationship("Person", lazy="selectin")
    source = relationship("Source", lazy="selectin")
