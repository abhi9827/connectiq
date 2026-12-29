"""Entity Resolution Service for multi-platform public identity verification.

Strict Privacy Rule:
NEVER use facial recognition, facial embeddings, or private information.
Resolves public identities using verifiable signals:
- exact username matches
- shared canonical personal website
- explicit cross-platform links in bios
- matching public organization
- biography textual similarity
"""

from typing import Any, Dict, List
from app.utils.text import calculate_name_similarity
from app.utils.urls import normalize_url, extract_domain


class EntityResolutionService:
    """Calculates identity confidence and corroborating signals across public accounts."""

    @staticmethod
    def resolve(account_a: Dict[str, Any], account_b: Dict[str, Any]) -> Dict[str, Any]:
        signals: List[Dict[str, Any]] = []
        score = 0.0

        username_a = account_a.get("username", "").lower().strip()
        username_b = account_b.get("username", "").lower().strip()

        # Signal 1: Exact or near-identical username
        if username_a and username_b:
            if username_a == username_b:
                score += 0.45
                signals.append({
                    "signal": "exact_username_match",
                    "weight": 0.45,
                    "description": f"Identical username '{username_a}' across platforms.",
                })
            elif username_a in username_b or username_b in username_a:
                score += 0.25
                signals.append({
                    "signal": "substring_username_match",
                    "weight": 0.25,
                    "description": f"High username affinity ('{username_a}' vs '{username_b}').",
                })

        # Signal 2: Canonical website / blog link
        web_a = account_a.get("website_url") or account_a.get("blog")
        web_b = account_b.get("website_url") or account_b.get("blog")
        if web_a and web_b:
            dom_a = extract_domain(normalize_url(web_a))
            dom_b = extract_domain(normalize_url(web_b))
            if dom_a and dom_b and dom_a == dom_b:
                score += 0.40
                signals.append({
                    "signal": "matching_personal_domain",
                    "weight": 0.40,
                    "description": f"Both profiles link to verified personal domain '{dom_a}'.",
                })

        # Signal 3: Explicit cross-links in biography
        bio_a = (account_a.get("bio") or "").lower()
        bio_b = (account_b.get("bio") or "").lower()

        if username_a and username_a in bio_b:
            score += 0.35
            signals.append({
                "signal": "explicit_cross_reference",
                "weight": 0.35,
                "description": f"Profile B explicitly mentions username '{username_a}' in public bio.",
            })
        if username_b and username_b in bio_a:
            score += 0.35
            signals.append({
                "signal": "explicit_cross_reference",
                "weight": 0.35,
                "description": f"Profile A explicitly mentions username '{username_b}' in public bio.",
            })

        # Signal 4: Matching Organization
        org_a = (account_a.get("organization") or "").lower().strip()
        org_b = (account_b.get("organization") or "").lower().strip()
        if org_a and org_b and org_a == org_b:
            score += 0.20
            signals.append({
                "signal": "matching_organization",
                "weight": 0.20,
                "description": f"Both profiles list membership in '{account_a.get('organization')}'.",
            })

        # Signal 5: Display name similarity
        name_a = account_a.get("display_name") or account_a.get("canonical_name") or ""
        name_b = account_b.get("display_name") or account_b.get("canonical_name") or ""
        if name_a and name_b:
            sim = calculate_name_similarity(name_a, name_b)
            if sim >= 0.90:
                score += 0.25
                signals.append({
                    "signal": "matching_display_name",
                    "weight": 0.25,
                    "description": f"High name similarity ('{name_a}' vs '{name_b}').",
                })

        confidence = min(round(score, 2), 0.99)
        same_entity = confidence >= 0.70

        return {
            "same_entity": same_entity,
            "confidence": confidence,
            "signals": signals,
        }
