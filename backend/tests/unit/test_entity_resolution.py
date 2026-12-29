"""Unit tests for Entity Resolution without facial recognition or private data."""

from app.services.entity_resolution import EntityResolutionService


def test_entity_resolution_exact_match():
    account_a = {
        "username": "alexmorgan",
        "display_name": "Alex Morgan",
        "website_url": "https://alexmorgan.dev",
        "organization": "Nova Labs",
        "bio": "Systems architect at Nova Labs.",
    }
    account_b = {
        "username": "alexmorgan",
        "display_name": "Alex Morgan",
        "website_url": "https://alexmorgan.dev/about",
        "organization": "Nova Labs",
        "bio": "Building scalable graph engines.",
    }

    result = EntityResolutionService.resolve(account_a, account_b)
    assert result["same_entity"] is True
    assert result["confidence"] >= 0.85
    assert len(result["signals"]) >= 3


def test_entity_resolution_cross_reference():
    account_a = {
        "username": "alex_tech",
        "display_name": "Alex M.",
        "bio": "Follow my projects on github: alexmorgan.",
    }
    account_b = {
        "username": "alexmorgan",
        "display_name": "Alex Morgan",
        "bio": "Lead architect.",
    }

    result = EntityResolutionService.resolve(account_a, account_b)
    assert any(s["signal"] == "explicit_cross_reference" for s in result["signals"])


def test_entity_resolution_no_match():
    account_a = {
        "username": "alice99",
        "display_name": "Alice Wonderland",
        "website_url": "https://alice.org",
        "organization": "Company A",
    }
    account_b = {
        "username": "bob123",
        "display_name": "Bob Builder",
        "website_url": "https://bob.com",
        "organization": "Company B",
    }

    result = EntityResolutionService.resolve(account_a, account_b)
    assert result["same_entity"] is False
    assert result["confidence"] < 0.50
