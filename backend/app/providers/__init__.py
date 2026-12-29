"""Providers exports."""

from app.providers.base import BaseProvider, ProviderResult
from app.providers.mock import MockProvider
from app.providers.github import GitHubProvider
from app.providers.youtube import YouTubeProvider
from app.providers.web import WebProvider
from app.providers.reddit import RedditProvider
from app.providers.restricted import (
    RestrictedPlatformProvider,
    LinkedInProvider,
    InstagramProvider,
    FacebookProvider,
)
from app.providers.registry import provider_registry, ProviderRegistry

__all__ = [
    "BaseProvider",
    "ProviderResult",
    "MockProvider",
    "GitHubProvider",
    "YouTubeProvider",
    "WebProvider",
    "RedditProvider",
    "RestrictedPlatformProvider",
    "LinkedInProvider",
    "InstagramProvider",
    "FacebookProvider",
    "provider_registry",
    "ProviderRegistry",
]
