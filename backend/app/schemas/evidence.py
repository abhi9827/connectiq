"""Evidence, Source, and Claim Pydantic schemas."""

from datetime import datetime
from typing import Any, Dict, List, Optional
from pydantic import BaseModel, ConfigDict, Field


class SourceBase(BaseModel):
    provider: str
    url: str
    title: Optional[str] = None
    domain: Optional[str] = None
    author: Optional[str] = None
    published_at: Optional[datetime] = None
    visibility: str = "public"
    source_type: str = "other"
    reliability_level: float = 0.90


class SourceCreate(SourceBase):
    content_hash: Optional[str] = None


class SourceRead(SourceBase):
    id: str
    retrieved_at: datetime
    content_hash: Optional[str] = None
    created_at: datetime
    freshness: Optional[str] = "fresh"  # fresh, recent, stale, unknown

    model_config = ConfigDict(from_attributes=True)


class EvidenceBase(BaseModel):
    evidence_type: str
    excerpt: Optional[str] = None
    structured_data: Optional[Dict[str, Any]] = Field(default_factory=dict)
    confidence: float = 0.90


class EvidenceCreate(EvidenceBase):
    source_id: str


class EvidenceRead(EvidenceBase):
    id: str
    source_id: str
    captured_at: datetime
    created_at: datetime
    source: Optional[SourceRead] = None

    model_config = ConfigDict(from_attributes=True)


class ClaimBase(BaseModel):
    claim_type: str
    claim_text: str
    value_json: Optional[Dict[str, Any]] = Field(default_factory=dict)
    confidence: float = 0.90
    status: str = "supported"  # supported, conflicting, unverified, expired


class ClaimCreate(ClaimBase):
    subject_person_id: str
    evidence_ids: List[str] = Field(default_factory=list)


class ClaimRead(ClaimBase):
    id: str
    subject_person_id: str
    created_at: datetime
    updated_at: datetime
    evidence_items: List[EvidenceRead] = Field(default_factory=list)

    model_config = ConfigDict(from_attributes=True)
