"""Content and Media Pydantic schemas."""

from datetime import datetime
from typing import Any, Dict, List, Optional
from pydantic import BaseModel, ConfigDict, Field
from app.schemas.evidence import SourceRead


class ContentBase(BaseModel):
    platform: str
    content_type: str  # post, article, video, comment, repository, blog, public_page
    title: str
    body_excerpt: Optional[str] = None
    url: str
    published_at: Optional[datetime] = None
    metadata_json: Optional[Dict[str, Any]] = Field(default_factory=dict)


class ContentCreate(ContentBase):
    author_person_id: str
    source_id: Optional[str] = None
    mentioned_person_ids: List[str] = Field(default_factory=list)


class ContentRead(ContentBase):
    id: str
    author_person_id: str
    source_id: Optional[str] = None
    source: Optional[SourceRead] = None

    model_config = ConfigDict(from_attributes=True)


class MediaBase(BaseModel):
    platform: str
    title: str
    url: str
    media_type: str = "video"  # video, podcast, article, playlist, media_mention
    thumbnail_url: Optional[str] = None
    published_at: Optional[datetime] = None
    metadata_json: Optional[Dict[str, Any]] = Field(default_factory=dict)


class MediaCreate(MediaBase):
    person_id: str
    source_id: Optional[str] = None


class MediaRead(MediaBase):
    id: str
    person_id: str
    source_id: Optional[str] = None
    source: Optional[SourceRead] = None

    model_config = ConfigDict(from_attributes=True)
