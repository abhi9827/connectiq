"""Reddit Public Provider for public subreddit and user activity."""

from typing import List
import httpx
from app.providers.base import BaseProvider, ProviderResult


class RedditProvider(BaseProvider):
    """Accesses public Reddit user profile and submission data using public JSON endpoints."""

    def __init__(self):
        super().__init__(name="reddit")

    async def search_person(self, query: str) -> List[ProviderResult]:
        return []

    async def get_person(self, identifier: str) -> ProviderResult:
        username = identifier.replace("u/", "").strip()
        headers = {"User-Agent": "LinkLens-Public-Client/1.0"}
        async with httpx.AsyncClient(timeout=10.0) as client:
            try:
                resp = await client.get(f"https://www.reddit.com/user/{username}/about.json", headers=headers)
                if resp.status_code != 200:
                    return ProviderResult(
                        provider=self.name,
                        success=False,
                        errors=[f"Reddit user '{username}' unavailable or private."],
                    )
                data = resp.json().get("data", {})
                profile_url = f"https://www.reddit.com/user/{username}"
                source_record = {
                    "provider": "reddit",
                    "url": profile_url,
                    "title": f"Reddit Public Profile - u/{username}",
                    "visibility": "public",
                    "source_type": "profile",
                    "reliability_level": 0.85,
                }
                normalized = {
                    "canonical_name": data.get("subreddit", {}).get("title") or username,
                    "display_name": data.get("subreddit", {}).get("title") or username,
                    "username": username,
                    "bio": data.get("subreddit", {}).get("public_description"),
                    "avatar_url": data.get("icon_img"),
                    "external_accounts": [
                        {
                            "provider": "reddit",
                            "username": username,
                            "profile_url": profile_url,
                            "is_verified": False,
                            "identity_confidence": 0.90,
                        }
                    ],
                }
                return ProviderResult(provider=self.name, success=True, data=normalized, sources=[source_record])
            except Exception as e:
                return ProviderResult(provider=self.name, success=False, errors=[str(e)])

    async def get_profile(self, username: str) -> ProviderResult:
        return await self.get_person(username)

    async def get_content(self, identifier: str) -> ProviderResult:
        return ProviderResult(provider=self.name, success=True, data={"content": []})

    async def get_connections(self, identifier: str) -> ProviderResult:
        return ProviderResult(provider=self.name, success=True, data={"connections": []})

    async def get_sources(self, identifier: str) -> ProviderResult:
        res = await self.get_person(identifier)
        return ProviderResult(provider=self.name, success=res.success, data={"sources": res.sources}, sources=res.sources)
