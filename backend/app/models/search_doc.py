"""Search document database model for unified search indexing."""

from datetime import datetime
from typing import Optional
from sqlalchemy import DateTime, JSON, String, Text
from sqlalchemy.orm import Mapped, mapped_column
from app.models.base import Base, UUIDMixin, utc_now


class SearchDocument(Base, UUIDMixin):
    __tablename__ = "search_documents"

    entity_type: Mapped[str] = mapped_column(String(50), index=True, nullable=False)  # person, organization, source, claim, topic
    entity_id: Mapped[str] = mapped_column(String(36), index=True, nullable=False)
    search_text: Mapped[str] = mapped_column(Text, nullable=False)
    metadata_json: Mapped[Optional[dict]] = mapped_column(JSON, default=dict, nullable=True)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=utc_now, onupdate=utc_now, nullable=False
    )
