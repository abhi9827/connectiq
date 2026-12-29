"""Claim and ClaimEvidence database models."""

from datetime import datetime
from typing import Optional
from sqlalchemy import DateTime, Float, ForeignKey, JSON, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.models.base import Base, TimestampMixin, UUIDMixin, utc_now


class ClaimEvidence(Base):
    __tablename__ = "claim_evidence"

    claim_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("claims.id", ondelete="CASCADE"), primary_key=True
    )
    evidence_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("evidence.id", ondelete="CASCADE"), primary_key=True
    )


class Claim(Base, UUIDMixin, TimestampMixin):
    __tablename__ = "claims"

    subject_person_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("people.id", ondelete="CASCADE"), index=True, nullable=False
    )
    claim_type: Mapped[str] = mapped_column(
        String(100), index=True, nullable=False
    )  # works_at, studied_at, published_content, participated_in, interested_in, created_media, mentioned_topic, associated_with
    claim_text: Mapped[str] = mapped_column(Text, nullable=False)
    value_json: Mapped[Optional[dict]] = mapped_column(JSON, default=dict, nullable=True)
    confidence: Mapped[float] = mapped_column(Float, default=0.90, nullable=False)
    status: Mapped[str] = mapped_column(
        String(50), default="supported", index=True, nullable=False
    )  # supported, conflicting, unverified, expired, fresh, recent, stale, unknown
    first_verified_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=True
    )
    last_verified_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=True
    )

    # Relationships
    evidence_items = relationship(
        "Evidence",
        secondary="claim_evidence",
        lazy="selectin",
    )
