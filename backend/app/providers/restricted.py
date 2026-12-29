"""Restricted Platform Providers (LinkedIn, Instagram, Facebook).

Enforces LinkLens core privacy policy:
- No unauthorized scraping
- Official API / authorized user access only
- Returns unsupported_or_authorization_required gracefully without crashing
"""

from typing import List
from app.providers.base import BaseProvider, ProviderResult


class RestrictedPlatformProvider(BaseProvider):
    """Base provider for platforms requiring explicit official OAuth2 authorization."""

    def __init__(self, platform_name: str):
        super().__init__(name=platform_name)

    async def search_person(self, query: str) -> List[ProviderResult]:
        return []

    async def get_person(self, identifier: str) -> ProviderResult:
        return ProviderResult(
            provider=self.name,
            success=False,
            errors=[
                f"{self.name.capitalize()} access requires explicit official OAuth2 authorization. "
                "Unauthorized scraping is strictly prohibited under LinkLens privacy policy."
            ],
            data={"status": "unsupported_or_authorization_required"},
        )

    async def get_profile(self, username: str) -> ProviderResult:
        return await self.get_person(username)

    async def get_content(self, identifier: str) -> ProviderResult:
        return await self.get_person(identifier)

    async def get_connections(self, identifier: str) -> ProviderResult:
        return await self.get_person(identifier)

    async def get_sources(self, identifier: str) -> ProviderResult:
        return await self.get_person(identifier)


class LinkedInProvider(RestrictedPlatformProvider):
    def __init__(self):
        super().__init__("linkedin")


class InstagramProvider(RestrictedPlatformProvider):
    def __init__(self):
        super().__init__("instagram")


class FacebookProvider(RestrictedPlatformProvider):
    def __init__(self):
        super().__init__("facebook")
