"""Content and ContentMention database models."""

from datetime import datetime
from typing import Optional
from sqlalchemy import DateTime, ForeignKey, JSON, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.models.base import Base, UUIDMixin


class ContentMention(Base):
    __tablename__ = "content_mentions"

    content_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("content.id", ondelete="CASCADE"), primary_key=True
    )
    person_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("people.id", ondelete="CASCADE"), primary_key=True
    )


class Content(Base, UUIDMixin):
    __tablename__ = "content"

    author_person_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("people.id", ondelete="CASCADE"), index=True, nullable=False
    )
    platform: Mapped[str] = mapped_column(String(50), index=True, nullable=False)
    content_type: Mapped[str] = mapped_column(
        String(50), index=True, nullable=False
    )  # post, article, video, comment, repository, blog, public_page
    title: Mapped[str] = mapped_column(String(512), nullable=False)
    body_excerpt: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    url: Mapped[str] = mapped_column(String(2048), nullable=False)
    published_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    source_id: Mapped[Optional[str]] = mapped_column(
        String(36), ForeignKey("sources.id", ondelete="SET NULL"), nullable=True
    )
    metadata_json: Mapped[Optional[dict]] = mapped_column(JSON, default=dict, nullable=True)

    # Relationships
    author = relationship("Person", lazy="selectin")
    source = relationship("Source", lazy="selectin")
    mentioned_people = relationship(
        "Person",
        secondary="content_mentions",
        lazy="selectin",
    )
