"""TimelineEvent Pydantic schemas."""

from datetime import datetime
from typing import Optional
from pydantic import BaseModel, ConfigDict
from app.schemas.evidence import SourceRead


class TimelineEventBase(BaseModel):
    event_type: str  # joined_organization, left_organization, published_content, published_video, public_event, education, project, repository_activity, public_mention, other
    title: str
    description: Optional[str] = None
    occurred_at: datetime
    confidence: float = 0.90


class TimelineEventCreate(TimelineEventBase):
    person_id: str
    source_id: Optional[str] = None


class TimelineEventRead(TimelineEventBase):
    id: str
    person_id: str
    source_id: Optional[str] = None
    source: Optional[SourceRead] = None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)
