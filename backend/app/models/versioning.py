"""Source Versioning and Research Snapshot models."""

from datetime import datetime
from typing import Optional
from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, JSON, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.models.base import Base, UUIDMixin, utc_now


class SourceVersion(Base, UUIDMixin):
    """Historical snapshot tracking how a public source evolves over time."""
    __tablename__ = "source_versions"

    source_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("sources.id", ondelete="CASCADE"), index=True, nullable=False
    )
    content_hash: Mapped[str] = mapped_column(String(64), index=True, nullable=False)
    content_excerpt: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    retrieved_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
    changed: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )

    # Relationships
    source = relationship("Source", lazy="selectin")


class ResearchSnapshot(Base, UUIDMixin):
    """Immutable point-in-time snapshot of completed research results."""
    __tablename__ = "research_snapshots"

    research_project_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("research_projects.id", ondelete="CASCADE"), index=True, nullable=False
    )
    person_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("people.id", ondelete="CASCADE"), index=True, nullable=False
    )
    research_version: Mapped[str] = mapped_column(String(20), default="v1", nullable=False)
    summary_json: Mapped[Optional[dict]] = mapped_column(JSON, default=dict, nullable=True)
    source_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    evidence_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    claim_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    connection_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    claims_snapshot: Mapped[Optional[list]] = mapped_column(JSON, default=list, nullable=True)
    sources_snapshot: Mapped[Optional[list]] = mapped_column(JSON, default=list, nullable=True)
    connections_snapshot: Mapped[Optional[list]] = mapped_column(JSON, default=list, nullable=True)
    generated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, nullable=False
    )
