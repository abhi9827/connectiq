"""Base AI Provider interface."""

from abc import ABC, abstractmethod
from typing import Any, Dict, List
from pydantic import BaseModel, Field


class AIResponse(BaseModel):
    text: str
    evidence_ids: List[str] = Field(default_factory=list)
    source_ids: List[str] = Field(default_factory=list)
    confidence: float = 0.90
    limitations: str = "Based strictly on verified public evidence."


class BaseAIProvider(ABC):
    """Abstract interface for AI inference operations in LinkLens."""

    @abstractmethod
    async def answer_question(
        self,
        question: str,
        person_name: str,
        claims: List[Dict[str, Any]],
        evidence: List[Dict[str, Any]],
    ) -> AIResponse:
        pass

    @abstractmethod
    async def explain_claim(
        self,
        claim: Dict[str, Any],
        supporting_evidence: List[Dict[str, Any]],
        conflicting_evidence: List[Dict[str, Any]],
    ) -> AIResponse:
        pass

    @abstractmethod
    async def summarize_person(
        self,
        person_name: str,
        claims: List[Dict[str, Any]],
        evidence: List[Dict[str, Any]],
    ) -> AIResponse:
        pass

    @abstractmethod
    async def extract_claims(self, text: str, source_id: str) -> List[Dict[str, Any]]:
        pass

    @abstractmethod
    async def extract_topics(self, text: str) -> List[str]:
        pass
