"""Unit tests for freshness calculations, URL normalization, and content hashing."""

from datetime import datetime, timezone, timedelta
from app.utils.dates import calculate_freshness
from app.utils.hashing import compute_sha256, compute_normalized_hash
from app.utils.urls import normalize_url, extract_domain


def test_calculate_freshness():
    now = datetime.now(timezone.utc)

    fresh_date = now - timedelta(days=3)
    recent_date = now - timedelta(days=15)
    stale_date = now - timedelta(days=45)

    assert calculate_freshness(fresh_date) == "fresh"
    assert calculate_freshness(recent_date) == "recent"
    assert calculate_freshness(stale_date) == "stale"
    assert calculate_freshness(None) == "unknown"


def test_hashing_and_normalization():
    h1 = compute_sha256("Hello World")
    h2 = compute_sha256("Hello World")
    assert h1 == h2
    assert len(h1) == 64

    # Normalized text hash
    nh1 = compute_normalized_hash("  Data   Science  ")
    nh2 = compute_normalized_hash("data science")
    assert nh1 == nh2


def test_url_normalization():
    url1 = "https://example.com/team/?utm_source=twitter&ref=blog"
    url2 = "http://example.com/team"

    norm1 = normalize_url(url1)
    norm2 = normalize_url(url2)

    assert "utm_source" not in norm1
    assert norm2 == "http://example.com/team"
    assert extract_domain(norm1) == "example.com"
    assert extract_domain("https://www.novalabs.example.com/about") == "novalabs.example.com"
