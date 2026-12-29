"""Connection and ConnectionEvidence database models."""

from sqlalchemy import Boolean, Float, ForeignKey, String
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.models.base import Base, TimestampMixin, UUIDMixin


class ConnectionEvidence(Base):
    __tablename__ = "connection_evidence"

    connection_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("connections.id", ondelete="CASCADE"), primary_key=True
    )
    evidence_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("evidence.id", ondelete="CASCADE"), primary_key=True
    )


class Connection(Base, UUIDMixin, TimestampMixin):
    __tablename__ = "connections"

    from_person_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("people.id", ondelete="CASCADE"), index=True, nullable=False
    )
    to_person_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("people.id", ondelete="CASCADE"), index=True, nullable=False
    )
    connection_type: Mapped[str] = mapped_column(
        String(100), index=True, nullable=False
    )  # works_at_same_company, studied_at_same_institution, same_public_event, same_public_organization, public_collaboration, public_content_interaction, shared_public_interest, shared_public_source, explicit_public_association, same_public_community
    strength: Mapped[float] = mapped_column(Float, default=1.0, nullable=False)
    confidence: Mapped[float] = mapped_column(Float, default=0.90, nullable=False)
    is_public: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    # Relationships
    from_person = relationship("Person", foreign_keys=[from_person_id], lazy="selectin")
    to_person = relationship("Person", foreign_keys=[to_person_id], lazy="selectin")
    evidence_items = relationship(
        "Evidence",
        secondary="connection_evidence",
        lazy="selectin",
    )
