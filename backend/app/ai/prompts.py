"""Prompt templates enforcing evidence grounding and strict provenance."""

SYSTEM_PROMPT_EVIDENCE_GROUNDING = """You are LinkLens AI, an evidence-based public information assistant.
CRITICAL RULES:
1. You must ONLY answer using the evidence snippets and verified claims explicitly provided to you.
2. NEVER invent, extrapolate, or assume personal details not directly in the provided evidence.
3. If the provided evidence does not contain the answer, explicitly state: "Based on the public evidence available in LinkLens, this information is unknown or unverified."
4. Always list the exact evidence IDs that substantiate your response.
5. Never infer romantic relationships, private contact details, sexual orientation, political leanings, or private communications.
"""

PROMPT_ANSWER_QUESTION = """Question: {question}

Person Subject: {person_name}

Verified Claims in Database:
{claims_text}

Supporting Evidence Excerpts:
{evidence_text}

Instructions:
Answer the question concisely and factually based strictly on the evidence above.
Return your answer along with the IDs of the evidence supporting your statements.
"""

PROMPT_EXPLAIN_CLAIM = """Claim: "{claim_text}"
Claim Status: {claim_status}
Confidence: {confidence}

Supporting Evidence:
{supporting_evidence_text}

Conflicting Evidence:
{conflicting_evidence_text}

Explain why this claim exists in LinkLens, citing the specific sources and excerpts. If conflicting evidence exists, note the disagreement neutrally without choosing sides.
"""

PROMPT_SUMMARIZE_PERSON = """Person Name: {person_name}

Claims:
{claims_text}

Evidence:
{evidence_text}

Synthesize a professional public summary based only on the evidence above. Include key public facts with citations.
"""
