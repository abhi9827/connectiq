"""Audit Log database model."""

from datetime import datetime
from typing import Optional
from sqlalchemy import DateTime, ForeignKey, JSON, String
from sqlalchemy.orm import Mapped, mapped_column
from app.models.base import Base, UUIDMixin, utc_now


class AuditLog(Base, UUIDMixin):
    """System-wide audit trail for compliance, security, and traceability."""
    __tablename__ = "audit_logs"

    user_id: Mapped[Optional[str]] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="SET NULL"), index=True, nullable=True
    )
    action: Mapped[str] = mapped_column(
        String(50), index=True, nullable=False
    )  # LOGIN, PERSON_VIEWED, RESEARCH_STARTED, RESEARCH_CANCELLED, SOURCE_VIEWED, SOURCE_SAVED, PERSON_SAVED, REPORT_CREATED, REMOVAL_REQUESTED, ENTITY_MERGED, ENTITY_SPLIT
    resource_type: Mapped[Optional[str]] = mapped_column(String(50), index=True, nullable=True)
    resource_id: Mapped[Optional[str]] = mapped_column(String(36), index=True, nullable=True)
    request_id: Mapped[Optional[str]] = mapped_column(String(64), index=True, nullable=True)
    ip_hash: Mapped[Optional[str]] = mapped_column(String(64), nullable=True)
    user_agent: Mapped[Optional[str]] = mapped_column(String(512), nullable=True)
    metadata_json: Mapped[Optional[dict]] = mapped_column(JSON, default=dict, nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, index=True, nullable=False
    )
