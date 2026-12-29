"""Privacy and removal requests database model."""

from datetime import datetime
from typing import Optional
from sqlalchemy import DateTime, ForeignKey, String, Text
from sqlalchemy.orm import Mapped, mapped_column
from app.models.base import Base, UUIDMixin, utc_now


class PrivacyRequest(Base, UUIDMixin):
    __tablename__ = "privacy_requests"

    request_type: Mapped[str] = mapped_column(
        String(50), nullable=False
    )  # correction, removal, privacy_concern, identity_correction
    user_id: Mapped[Optional[str]] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="SET NULL"), index=True, nullable=True
    )
    target_type: Mapped[str] = mapped_column(
        String(50), nullable=False
    )  # person, source, claim, connection, media
    target_id: Mapped[str] = mapped_column(String(36), index=True, nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    status: Mapped[str] = mapped_column(
        String(50), default="pending", nullable=False
    )  # pending, under_review, approved, rejected
    admin_notes: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    resolved_by: Mapped[Optional[str]] = mapped_column(String(36), nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
    resolved_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
