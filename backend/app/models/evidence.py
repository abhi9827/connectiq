"""Evidence database model."""

from datetime import datetime
from typing import Optional
from sqlalchemy import DateTime, Float, ForeignKey, JSON, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.models.base import Base, UUIDMixin, utc_now


class Evidence(Base, UUIDMixin):
    __tablename__ = "evidence"

    source_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("sources.id", ondelete="CASCADE"), index=True, nullable=False
    )
    evidence_type: Mapped[str] = mapped_column(
        String(50), index=True, nullable=False
    )  # profile_field, post, comment, video_description, video_metadata, article, repository, organization_record, public_event, user_provided
    excerpt: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    structured_data: Mapped[Optional[dict]] = mapped_column(JSON, default=dict, nullable=True)
    captured_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        nullable=False,
    )
    confidence: Mapped[float] = mapped_column(Float, default=0.90, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=utc_now,
        nullable=False,
    )

    # Relationships
    source = relationship("Source", lazy="selectin")
