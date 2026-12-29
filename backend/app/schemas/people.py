"""People, Organizations, and Profiles Pydantic schemas."""

from datetime import datetime
from typing import Any, Dict, List, Optional
from pydantic import BaseModel, ConfigDict, Field
from app.schemas.evidence import ClaimRead, EvidenceRead


class OrganizationBase(BaseModel):
    name: str
    domain: Optional[str] = None
    description: Optional[str] = None
    logo_url: Optional[str] = None


class OrganizationCreate(OrganizationBase):
    pass


class OrganizationRead(OrganizationBase):
    id: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class PlaceBase(BaseModel):
    name: str
    country: Optional[str] = None
    city: Optional[str] = None
    description: Optional[str] = None


class PlaceCreate(PlaceBase):
    pass


class PlaceRead(PlaceBase):
    id: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class TopicBase(BaseModel):
    name: str
    slug: str
    category: Optional[str] = None


class TopicCreate(TopicBase):
    pass


class TopicRead(TopicBase):
    id: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class ExternalAccountBase(BaseModel):
    provider: str
    username: str
    profile_url: str
    provider_user_id: Optional[str] = None
    display_name: Optional[str] = None
    avatar_url: Optional[str] = None
    bio: Optional[str] = None
    is_verified: bool = False
    identity_confidence: float = 1.0
    confidence_signals: Optional[Dict[str, Any]] = Field(default_factory=dict)


class ExternalAccountCreate(ExternalAccountBase):
    person_id: str


class ExternalAccountRead(ExternalAccountBase):
    id: str
    person_id: str
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)


class PersonBase(BaseModel):
    canonical_name: str
    display_name: str
    username: Optional[str] = None
    bio: Optional[str] = None
    avatar_url: Optional[str] = None
    location: Optional[str] = None
    website_url: Optional[str] = None
    occupation: Optional[str] = None
    education_summary: Optional[str] = None
    birth_year: Optional[int] = None


class PersonCreate(PersonBase):
    organization_id: Optional[str] = None


class PersonUpdate(BaseModel):
    canonical_name: Optional[str] = None
    display_name: Optional[str] = None
    username: Optional[str] = None
    bio: Optional[str] = None
    avatar_url: Optional[str] = None
    location: Optional[str] = None
    website_url: Optional[str] = None
    occupation: Optional[str] = None
    organization_id: Optional[str] = None
    education_summary: Optional[str] = None
    birth_year: Optional[int] = None


class PersonRead(PersonBase):
    id: str
    organization_id: Optional[str] = None
    organization: Optional[OrganizationRead] = None
    external_accounts: List[ExternalAccountRead] = Field(default_factory=list)
    created_at: datetime
    updated_at: datetime
    last_verified_at: datetime

    model_config = ConfigDict(from_attributes=True)


class PersonDetail(PersonRead):
    claims: List[ClaimRead] = Field(default_factory=list)


class PersonCoverage(BaseModel):
    person_id: str
    profiles: int = 0
    sources: int = 0
    claims: int = 0
    timeline_events: int = 0
    connections: int = 0
    media_items: int = 0
    last_updated: datetime


class ExplanationReason(BaseModel):
    type: str  # shared_company, shared_school, public_collaboration, common_topic, explicit_association
    label: str
    confidence: float
    evidence_ids: List[str] = Field(default_factory=list)
    evidence: List[EvidenceRead] = Field(default_factory=list)


class PersonExplanation(BaseModel):
    person_id: str
    reasons: List[ExplanationReason] = Field(default_factory=list)
