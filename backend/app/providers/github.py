"""GitHub Public Provider using official GitHub REST API."""

from typing import Dict, List, Optional
import httpx
from app.core.config import settings
from app.core.logging import logger
from app.providers.base import BaseProvider, ProviderResult


class GitHubProvider(BaseProvider):
    """Fetches public developer profiles, repositories, and topics from GitHub."""

    BASE_URL = "https://api.github.com"

    def __init__(self, token: Optional[str] = None):
        super().__init__(name="github")
        self.token = token or settings.GITHUB_TOKEN

    def _get_headers(self) -> Dict[str, str]:
        headers = {
            "Accept": "application/vnd.github+json",
            "User-Agent": "LinkLens-Research-Bot/1.0",
        }
        if self.token:
            headers["Authorization"] = f"Bearer {self.token}"
        return headers

    async def search_person(self, query: str) -> List[ProviderResult]:
        async with httpx.AsyncClient(timeout=10.0) as client:
            try:
                resp = await client.get(
                    f"{self.BASE_URL}/search/users",
                    params={"q": query, "per_page": 5},
                    headers=self._get_headers(),
                )
                if resp.status_code != 200:
                    logger.warning(f"GitHub search returned status {resp.status_code}")
                    return []

                items = resp.json().get("items", [])
                results = []
                for item in items:
                    username = item.get("login")
                    profile_res = await self.get_profile(username)
                    if profile_res.success:
                        results.append(profile_res)
                return results
            except Exception as e:
                logger.error(f"GitHub search exception: {e}")
                return []

    async def get_person(self, identifier: str) -> ProviderResult:
        return await self.get_profile(identifier)

    async def get_profile(self, username: str) -> ProviderResult:
        async with httpx.AsyncClient(timeout=10.0) as client:
            try:
                resp = await client.get(
                    f"{self.BASE_URL}/users/{username}",
                    headers=self._get_headers(),
                )
                if resp.status_code == 404:
                    return ProviderResult(
                        provider=self.name,
                        success=False,
                        errors=[f"GitHub user '{username}' not found."],
                    )
                if resp.status_code != 200:
                    return ProviderResult(
                        provider=self.name,
                        success=False,
                        errors=[f"GitHub API error {resp.status_code}: {resp.text}"],
                    )

                data = resp.json()
                profile_url = data.get("html_url")

                # Fetch user's public repositories
                repos_resp = await client.get(
                    f"{self.BASE_URL}/users/{username}/repos",
                    params={"sort": "pushed", "per_page": 6},
                    headers=self._get_headers(),
                )
                repos = repos_resp.json() if repos_resp.status_code == 200 else []

                topics = set()
                content_items = []
                for r in repos:
                    if isinstance(r, dict):
                        content_items.append({
                            "platform": "github",
                            "content_type": "repository",
                            "title": r.get("name"),
                            "body_excerpt": r.get("description") or "",
                            "url": r.get("html_url"),
                            "published_at": r.get("created_at"),
                        })
                        for t in r.get("topics", []):
                            topics.add(t)

                source_record = {
                    "provider": "github",
                    "url": profile_url,
                    "title": f"GitHub Profile - {data.get('name') or username}",
                    "visibility": "public",
                    "source_type": "profile",
                    "reliability_level": 0.98,
                }

                normalized = {
                    "canonical_name": data.get("name") or username,
                    "display_name": data.get("name") or username,
                    "username": username,
                    "bio": data.get("bio"),
                    "avatar_url": data.get("avatar_url"),
                    "location": data.get("location"),
                    "website_url": data.get("blog") if data.get("blog") else None,
                    "organization": data.get("company"),
                    "topics": list(topics),
                    "content": content_items,
                    "external_accounts": [
                        {
                            "provider": "github",
                            "username": username,
                            "profile_url": profile_url,
                            "is_verified": True,
                            "identity_confidence": 1.0,
                            "bio": data.get("bio"),
                        }
                    ],
                }

                return ProviderResult(
                    provider=self.name,
                    success=True,
                    data=normalized,
                    sources=[source_record],
                )
            except Exception as e:
                return ProviderResult(
                    provider=self.name,
                    success=False,
                    errors=[f"GitHub request failed: {str(e)}"],
                )

    async def get_content(self, identifier: str) -> ProviderResult:
        res = await self.get_profile(identifier)
        if not res.success:
            return res
        return ProviderResult(
            provider=self.name,
            success=True,
            data={"content": res.data.get("content", [])},
            sources=res.sources,
        )

    async def get_connections(self, identifier: str) -> ProviderResult:
        return ProviderResult(
            provider=self.name,
            success=True,
            data={"connections": []},
        )

    async def get_sources(self, identifier: str) -> ProviderResult:
        res = await self.get_profile(identifier)
        return ProviderResult(
            provider=self.name,
            success=res.success,
            data={"sources": res.sources},
            sources=res.sources,
        )
