"""Comparison and Common Ground Pydantic schemas."""

from typing import List, Optional
from pydantic import BaseModel, Field
from app.schemas.people import PersonRead, PersonCoverage


class CommonGroundItem(BaseModel):
    category: str  # shared_company, shared_school, shared_topics, shared_events, shared_media, shared_projects, shared_public_communities
    title: str
    description: str
    evidence_ids: List[str] = Field(default_factory=list)


class CommonGroundResponse(BaseModel):
    person_a_id: str
    person_b_id: str
    person_a_name: str
    person_b_name: str
    shared_items: List[CommonGroundItem] = Field(default_factory=list)
    total_shared_points: int = 0


class DifferenceItem(BaseModel):
    category: str
    person_a_value: Optional[str] = None
    person_b_value: Optional[str] = None


class ComparisonResponse(BaseModel):
    person_a: PersonRead
    person_b: PersonRead
    person_a_coverage: PersonCoverage
    person_b_coverage: PersonCoverage
    common_ground: CommonGroundResponse
    differences: List[DifferenceItem] = Field(default_factory=list)
    confidence: float = 0.90
    evidence_summary: str
