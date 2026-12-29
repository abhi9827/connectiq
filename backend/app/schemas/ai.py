"""Evidence-grounded AI Pydantic schemas."""

from typing import List
from pydantic import BaseModel, Field
from app.schemas.evidence import EvidenceRead, SourceRead


class AskRequest(BaseModel):
    question: str
    person_id: str


class AskResponse(BaseModel):
    answer: str
    evidence_ids: List[str] = Field(default_factory=list)
    source_ids: List[str] = Field(default_factory=list)
    confidence: float = 0.90
    limitations: str = "Based solely on publicly available evidence documented in LinkLens."


class ExplainRequest(BaseModel):
    claim_id: str


class ExplainResponse(BaseModel):
    claim_id: str
    claim_text: str
    explanation: str
    confidence: float
    supporting_evidence: List[EvidenceRead] = Field(default_factory=list)
    sources: List[SourceRead] = Field(default_factory=list)
    conflicting_evidence: List[EvidenceRead] = Field(default_factory=list)
    limitations: str = "Evidence is derived strictly from public verifiable sources."


class SummarizeRequest(BaseModel):
    person_id: str


class SummarizeResponse(BaseModel):
    person_id: str
    canonical_name: str
    summary: str
    key_public_facts: List[str] = Field(default_factory=list)
    evidence_ids: List[str] = Field(default_factory=list)
    source_ids: List[str] = Field(default_factory=list)
    confidence: float = 0.90
    limitations: str = "Synthesized exclusively from public records and verifiable sources."
