"""Hashing utilities for content deduplication."""

import hashlib
from typing import Union


def compute_sha256(content: Union[str, bytes]) -> str:
    """Compute SHA-256 hash of a string or byte string."""
    if isinstance(content, str):
        content = content.encode("utf-8")
    return hashlib.sha256(content).hexdigest()


def compute_normalized_hash(text: str) -> str:
    """Compute hash of normalized (lowercased, whitespace-stripped) text."""
    normalized = " ".join(text.lower().split())
    return compute_sha256(normalized)
