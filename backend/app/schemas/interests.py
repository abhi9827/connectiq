"""Interests and Interest Evolution Pydantic schemas."""

from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, ConfigDict, Field
from app.schemas.evidence import EvidenceRead
from app.schemas.people import TopicRead


class InterestBase(BaseModel):
    interest_level: str = "mentioned"  # mentioned, recurring, frequent
    confidence: float = 0.85


class InterestCreate(InterestBase):
    person_id: str
    topic_id: str
    evidence_ids: List[str] = Field(default_factory=list)


class InterestRead(InterestBase):
    id: str
    person_id: str
    topic_id: str
    topic: Optional[TopicRead] = None
    first_seen: datetime
    last_seen: datetime
    evidence_items: List[EvidenceRead] = Field(default_factory=list)

    model_config = ConfigDict(from_attributes=True)


class InterestEvolution(BaseModel):
    topic: str
    category: Optional[str] = None
    first_seen: datetime
    last_seen: datetime
    frequency: int
    recent_frequency: int
    trend: str  # emerging, stable, declining
    description: str
