"""Mock AI Provider for free local development and testing."""

import re
from typing import Any, Dict, List
from app.ai.base import BaseAIProvider, AIResponse


class MockAIProvider(BaseAIProvider):
    """Provides deterministic, evidence-grounded answers without requiring an external LLM."""

    async def answer_question(
        self,
        question: str,
        person_name: str,
        claims: List[Dict[str, Any]],
        evidence: List[Dict[str, Any]],
    ) -> AIResponse:
        q_tokens = set(re.findall(r"\b\w{3,}\b", question.lower()))

        matched_evidence = []
        matched_claims = []

        # Find matching claims
        for c in claims:
            c_text = c.get("claim_text", "").lower()
            if any(tok in c_text for tok in q_tokens):
                matched_claims.append(c)

        # Find matching evidence excerpts
        for ev in evidence:
            excerpt = (ev.get("excerpt") or "").lower()
            if any(tok in excerpt for tok in q_tokens):
                matched_evidence.append(ev)

        # If no specific matches, fall back to first few evidence items if available
        if not matched_evidence and evidence:
            matched_evidence = evidence[:3]

        if not matched_evidence and not matched_claims:
            return AIResponse(
                text=f"Based on the public evidence available in LinkLens for {person_name}, no verified records answer '{question}'.",
                evidence_ids=[],
                source_ids=[],
                confidence=0.5,
                limitations="No relevant public records found matching the inquiry.",
            )

        evidence_ids = [ev.get("id") for ev in matched_evidence if ev.get("id")]
        source_ids = [ev.get("source_id") for ev in matched_evidence if ev.get("source_id")]

        facts = []
        for c in matched_claims[:3]:
            facts.append(c.get("claim_text"))

        if not facts and matched_evidence:
            facts.append(matched_evidence[0].get("excerpt", "Public record available."))

        answer_text = (
            f"According to verified public records for {person_name}: "
            + "; ".join(facts)
            + "."
        )

        return AIResponse(
            text=answer_text,
            evidence_ids=evidence_ids,
            source_ids=source_ids,
            confidence=0.92,
            limitations="Synthesized strictly from available public evidence without inference.",
        )

    async def explain_claim(
        self,
        claim: Dict[str, Any],
        supporting_evidence: List[Dict[str, Any]],
        conflicting_evidence: List[Dict[str, Any]],
    ) -> AIResponse:
        claim_text = claim.get("claim_text", "")
        ev_ids = [ev.get("id") for ev in supporting_evidence if ev.get("id")]
        source_ids = [ev.get("source_id") for ev in supporting_evidence if ev.get("source_id")]

        if conflicting_evidence:
            text = (
                f"LinkLens identifies conflicting public information regarding '{claim_text}'. "
                f"Supported by {len(supporting_evidence)} source(s), but contradicted by {len(conflicting_evidence)} alternative record(s). "
                "Both records are preserved for transparency without algorithmic preference."
            )
        else:
            text = (
                f"This claim ('{claim_text}') is supported by {len(supporting_evidence)} public source record(s). "
                "Each record provides direct documentation from official profiles or verified public content."
            )

        return AIResponse(
            text=text,
            evidence_ids=ev_ids,
            source_ids=source_ids,
            confidence=claim.get("confidence", 0.90),
            limitations="Evidence explanation based purely on stored source citations.",
        )

    async def summarize_person(
        self,
        person_name: str,
        claims: List[Dict[str, Any]],
        evidence: List[Dict[str, Any]],
    ) -> AIResponse:
        ev_ids = [ev.get("id") for ev in evidence[:5] if ev.get("id")]
        source_ids = [ev.get("source_id") for ev in evidence[:5] if ev.get("source_id")]

        claim_texts = [c.get("claim_text") for c in claims[:4] if c.get("claim_text")]
        if not claim_texts:
            claim_texts = [f"Public profile documented for {person_name}"]

        summary_text = (
            f"{person_name} is documented across public sources with the following verified details: "
            + ". ".join(claim_texts)
            + "."
        )

        return AIResponse(
            text=summary_text,
            evidence_ids=ev_ids,
            source_ids=source_ids,
            confidence=0.94,
            limitations="Public factual summary without speculation.",
        )

    async def extract_claims(self, text: str, source_id: str) -> List[Dict[str, Any]]:
        # Simple rule-based extraction for mock mode
        claims = []
        if "at" in text:
            claims.append({
                "claim_type": "associated_with",
                "claim_text": f"Public mention: {text[:80]}",
                "confidence": 0.85,
            })
        return claims

    async def extract_topics(self, text: str) -> List[str]:
        common_tech_topics = [
            "Python", "Flutter", "Distributed Systems", "Graph Databases",
            "PostgreSQL", "Cloud Architecture", "Machine Learning", "System Design"
        ]
        found = []
        for t in common_tech_topics:
            if t.lower() in text.lower():
                found.append(t)
        return found
