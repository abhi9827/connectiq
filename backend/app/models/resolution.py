"""Entity Resolution Candidates, Signals, and Merge Events models."""

from datetime import datetime
from typing import List, Optional
from sqlalchemy import DateTime, Float, ForeignKey, JSON, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.models.base import Base, UUIDMixin, utc_now


class EntityResolutionCandidate(Base, UUIDMixin):
    """Pair of public identities detected as candidate matches."""
    __tablename__ = "entity_resolution_candidates"

    entity_type: Mapped[str] = mapped_column(String(50), default="person", nullable=False)
    entity_a_id: Mapped[str] = mapped_column(String(36), index=True, nullable=False)
    entity_b_id: Mapped[str] = mapped_column(String(36), index=True, nullable=False)
    confidence: Mapped[float] = mapped_column(Float, nullable=False)
    status: Mapped[str] = mapped_column(
        String(50), default="pending", index=True, nullable=False
    )  # pending, accepted, rejected, needs_review
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )

    # Relationships
    signals: Mapped[List["EntityResolutionSignal"]] = relationship(
        "EntityResolutionSignal",
        back_populates="candidate",
        cascade="all, delete-orphan",
        lazy="selectin",
    )


class EntityResolutionSignal(Base, UUIDMixin):
    """Specific corroborating evidence signal between two entities."""
    __tablename__ = "entity_resolution_signals"

    candidate_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("entity_resolution_candidates.id", ondelete="CASCADE"), index=True, nullable=False
    )
    signal_type: Mapped[str] = mapped_column(
        String(50), nullable=False
    )  # username_match, website_link, cross_platform_link, bio_similarity, organization_match, education_match, public_email_match, repository_link, explicit_profile_link
    description: Mapped[str] = mapped_column(Text, nullable=False)
    weight: Mapped[float] = mapped_column(Float, default=0.20, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )

    # Relationships
    candidate: Mapped["EntityResolutionCandidate"] = relationship(
        "EntityResolutionCandidate", back_populates="signals"
    )


class EntityMergeEvent(Base, UUIDMixin):
    """Audit record and reversibility snapshot for safe entity merge/split operations."""
    __tablename__ = "entity_merge_events"

    source_entity_id: Mapped[str] = mapped_column(String(36), index=True, nullable=False)
    target_entity_id: Mapped[str] = mapped_column(String(36), index=True, nullable=False)
    reason: Mapped[str] = mapped_column(Text, nullable=False)
    confidence: Mapped[float] = mapped_column(Float, default=1.0, nullable=False)
    performed_by: Mapped[Optional[str]] = mapped_column(String(36), nullable=True)
    snapshot_before: Mapped[Optional[dict]] = mapped_column(JSON, default=dict, nullable=True)
    is_reverted: Mapped[bool] = mapped_column(default=False, nullable=False)
    reverted_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
