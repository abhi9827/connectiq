"""YouTube Public Data API v3 Provider."""

from typing import Any, Dict, List, Optional
import httpx
from app.core.config import settings
from app.core.logging import logger
from app.providers.base import BaseProvider, ProviderResult


class YouTubeProvider(BaseProvider):
    """Fetches public YouTube channel information and public videos."""

    BASE_URL = "https://www.googleapis.com/youtube/v3"

    def __init__(self, api_key: Optional[str] = None):
        super().__init__(name="youtube")
        self.api_key = api_key or settings.YOUTUBE_API_KEY

    async def search_person(self, query: str) -> List[ProviderResult]:
        if not self.api_key:
            return []

        async with httpx.AsyncClient(timeout=10.0) as client:
            try:
                resp = await client.get(
                    f"{self.BASE_URL}/search",
                    params={
                        "part": "snippet",
                        "q": query,
                        "type": "channel",
                        "maxResults": 3,
                        "key": self.api_key,
                    },
                )
                if resp.status_code != 200:
                    return []

                items = resp.json().get("items", [])
                results = []
                for item in items:
                    channel_id = item.get("snippet", {}).get("channelId")
                    if channel_id:
                        res = await self.get_profile(channel_id)
                        if res.success:
                            results.append(res)
                return results
            except Exception as e:
                logger.error(f"YouTube search error: {e}")
                return []

    async def get_person(self, identifier: str) -> ProviderResult:
        return await self.get_profile(identifier)

    async def get_profile(self, identifier: str) -> ProviderResult:
        if not self.api_key:
            return ProviderResult(
                provider=self.name,
                success=False,
                errors=["YouTube API key is not configured. Provider unavailable."],
            )

        async with httpx.AsyncClient(timeout=10.0) as client:
            try:
                # Search by channel id or for username
                params: Dict[str, Any] = {
                    "part": "snippet,contentDetails,statistics",
                    "key": self.api_key,
                }
                if identifier.startswith("UC"):
                    params["id"] = identifier
                else:
                    params["forHandle"] = identifier if identifier.startswith("@") else f"@{identifier}"

                resp = await client.get(f"{self.BASE_URL}/channels", params=params)
                if resp.status_code != 200:
                    return ProviderResult(
                        provider=self.name,
                        success=False,
                        errors=[f"YouTube API returned status {resp.status_code}"],
                    )

                items = resp.json().get("items", [])
                if not items:
                    return ProviderResult(
                        provider=self.name,
                        success=False,
                        errors=[f"Channel '{identifier}' not found."],
                    )

                channel = items[0]
                snippet = channel.get("snippet", {})
                title = snippet.get("title", "")
                desc = snippet.get("description", "")
                custom_url = snippet.get("customUrl", "")
                channel_url = f"https://youtube.com/{custom_url}" if custom_url else f"https://youtube.com/channel/{channel.get('id')}"

                # Fetch public videos from uploads playlist
                media_items = []
                uploads_id = channel.get("contentDetails", {}).get("relatedPlaylists", {}).get("uploads")
                if uploads_id:
                    v_resp = await client.get(
                        f"{self.BASE_URL}/playlistItems",
                        params={
                            "part": "snippet",
                            "playlistId": uploads_id,
                            "maxResults": 6,
                            "key": self.api_key,
                        },
                    )
                    if v_resp.status_code == 200:
                        v_items = v_resp.json().get("items", [])
                        for vi in v_items:
                            v_snip = vi.get("snippet", {})
                            vid_id = v_snip.get("resourceId", {}).get("videoId")
                            if vid_id:
                                v_url = f"https://youtube.com/watch?v={vid_id}"
                                media_items.append({
                                    "platform": "youtube",
                                    "media_type": "video",
                                    "title": v_snip.get("title", ""),
                                    "url": v_url,
                                    "thumbnail_url": v_snip.get("thumbnails", {}).get("high", {}).get("url"),
                                    "published_at": v_snip.get("publishedAt"),
                                })

                source_record = {
                    "provider": "youtube",
                    "url": channel_url,
                    "title": f"YouTube Channel - {title}",
                    "visibility": "public",
                    "source_type": "profile",
                    "reliability_level": 0.95,
                }

                data = {
                    "canonical_name": title,
                    "display_name": title,
                    "username": custom_url.replace("@", "") if custom_url else title,
                    "bio": desc,
                    "avatar_url": snippet.get("thumbnails", {}).get("high", {}).get("url"),
                    "media": media_items,
                    "external_accounts": [
                        {
                            "provider": "youtube",
                            "username": custom_url or title,
                            "profile_url": channel_url,
                            "is_verified": True,
                            "identity_confidence": 0.95,
                            "bio": desc,
                        }
                    ],
                }

                return ProviderResult(
                    provider=self.name,
                    success=True,
                    data=data,
                    sources=[source_record],
                )
            except Exception as e:
                return ProviderResult(
                    provider=self.name,
                    success=False,
                    errors=[f"YouTube request error: {str(e)}"],
                )

    async def get_content(self, identifier: str) -> ProviderResult:
        res = await self.get_profile(identifier)
        return res

    async def get_connections(self, identifier: str) -> ProviderResult:
        return ProviderResult(provider=self.name, success=True, data={"connections": []})

    async def get_sources(self, identifier: str) -> ProviderResult:
        res = await self.get_profile(identifier)
        return ProviderResult(provider=self.name, success=res.success, data={"sources": res.sources}, sources=res.sources)
