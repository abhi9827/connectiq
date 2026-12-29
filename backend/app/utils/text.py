"""Text processing and similarity calculation utilities."""

import re
from typing import Set


def clean_html(raw_html: str) -> str:
    """Remove HTML tags from raw string."""
    clean_r = re.compile(r"<[^>]+>")
    cleantext = re.sub(clean_r, " ", raw_html)
    return " ".join(cleantext.split())


def create_excerpt(text: str, max_length: int = 240) -> str:
    """Generate clean excerpt with ellipsis if truncated."""
    if not text:
        return ""
    text = " ".join(text.split())
    if len(text) <= max_length:
        return text
    return text[: max_length - 3].rstrip() + "..."


def tokenize(text: str) -> Set[str]:
    """Tokenize text into lowercase alphanumeric words."""
    if not text:
        return set()
    words = re.findall(r"\b\w{2,}\b", text.lower())
    return set(words)


def calculate_jaccard_similarity(text1: str, text2: str) -> float:
    """Compute token Jaccard similarity score between two texts."""
    tokens1 = tokenize(text1)
    tokens2 = tokenize(text2)
    if not tokens1 or not tokens2:
        return 0.0
    intersection = len(tokens1.intersection(tokens2))
    union = len(tokens1.union(tokens2))
    return intersection / union if union > 0 else 0.0


def calculate_name_similarity(name1: str, name2: str) -> float:
    """Calculate similarity between two names (case-insensitive, handles order)."""
    n1 = name1.strip().lower()
    n2 = name2.strip().lower()
    if n1 == n2:
        return 1.0

    tokens1 = set(n1.split())
    tokens2 = set(n2.split())
    if tokens1 == tokens2:
        return 0.98

    return calculate_jaccard_similarity(n1, n2)
