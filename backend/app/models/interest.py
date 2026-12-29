"""Interest and InterestEvidence database models."""

from datetime import datetime
from sqlalchemy import DateTime, Float, ForeignKey, String
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.models.base import Base, UUIDMixin, utc_now


class InterestEvidence(Base):
    __tablename__ = "interest_evidence"

    interest_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("interests.id", ondelete="CASCADE"), primary_key=True
    )
    evidence_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("evidence.id", ondelete="CASCADE"), primary_key=True
    )


class Interest(Base, UUIDMixin):
    __tablename__ = "interests"

    person_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("people.id", ondelete="CASCADE"), index=True, nullable=False
    )
    topic_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("topics.id", ondelete="CASCADE"), index=True, nullable=False
    )
    interest_level: Mapped[str] = mapped_column(
        String(50), default="mentioned", nullable=False
    )  # mentioned, recurring, frequent
    confidence: Mapped[float] = mapped_column(Float, default=0.85, nullable=False)
    first_seen: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
    last_seen: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )

    # Relationships
    topic = relationship("Topic", lazy="selectin")
    evidence_items = relationship(
        "Evidence",
        secondary="interest_evidence",
        lazy="selectin",
    )
