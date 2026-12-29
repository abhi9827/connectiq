"""Utils exports."""

from app.utils.hashing import compute_sha256, compute_normalized_hash
from app.utils.urls import normalize_url, extract_domain
from app.utils.text import (
    clean_html,
    create_excerpt,
    calculate_jaccard_similarity,
    calculate_name_similarity,
)
from app.utils.dates import calculate_freshness

__all__ = [
    "compute_sha256",
    "compute_normalized_hash",
    "normalize_url",
    "extract_domain",
    "clean_html",
    "create_excerpt",
    "calculate_jaccard_similarity",
    "calculate_name_similarity",
    "calculate_freshness",
]
