"""Public Web and Blog Provider extracting OpenGraph and JSON-LD metadata."""

import json
import re
from typing import List
import httpx
from app.core.security import validate_public_url
from app.providers.base import BaseProvider, ProviderResult
from app.utils.hashing import compute_sha256
from app.utils.text import clean_html, create_excerpt
from app.utils.urls import extract_domain, normalize_url


class WebProvider(BaseProvider):
    """Extracts public metadata, JSON-LD, and structured article info from public websites and blogs."""

    def __init__(self):
        super().__init__(name="web")

    async def search_person(self, query: str) -> List[ProviderResult]:
        # Search via web provider is handled via explicit URL retrieval
        return []

    async def get_person(self, identifier: str) -> ProviderResult:
        if identifier.startswith("http://") or identifier.startswith("https://"):
            return await self.fetch_url(identifier)
        return ProviderResult(
            provider=self.name,
            success=False,
            errors=[f"Web provider requires a valid URL, got: {identifier}"],
        )

    async def get_profile(self, username: str) -> ProviderResult:
        return await self.get_person(username)

    async def fetch_url(self, url: str) -> ProviderResult:
        try:
            norm_url = normalize_url(url)
            validate_public_url(norm_url)
        except Exception as e:
            return ProviderResult(
                provider=self.name,
                success=False,
                errors=[f"Invalid or prohibited URL: {str(e)}"],
            )

        headers = {
            "User-Agent": "LinkLens-Public-Research/1.0 (Public Connection Explorer; +https://linklens.app/bot)",
            "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
        }

        async with httpx.AsyncClient(timeout=12.0, follow_redirects=True, max_redirects=3) as client:
            try:
                resp = await client.get(norm_url, headers=headers)
                if resp.status_code != 200:
                    return ProviderResult(
                        provider=self.name,
                        success=False,
                        errors=[f"HTTP {resp.status_code} received when fetching URL."],
                    )

                html_text = resp.text
                content_hash = compute_sha256(html_text)

                # Parse OpenGraph and HTML meta tags with regex
                title_match = re.search(r'<meta\s+property=["\']og:title["\']\s+content=["\']([^"\']+)["\']', html_text, re.I)
                if not title_match:
                    title_match = re.search(r'<title>(.*?)</title>', html_text, re.I | re.S)
                title = title_match.group(1).strip() if title_match else ""

                desc_match = re.search(r'<meta\s+property=["\']og:description["\']\s+content=["\']([^"\']+)["\']', html_text, re.I)
                if not desc_match:
                    desc_match = re.search(r'<meta\s+name=["\']description["\']\s+content=["\']([^"\']+)["\']', html_text, re.I)
                description = desc_match.group(1).strip() if desc_match else ""

                author_match = re.search(r'<meta\s+name=["\']author["\']\s+content=["\']([^"\']+)["\']', html_text, re.I)
                author = author_match.group(1).strip() if author_match else None

                # Extract JSON-LD if present
                json_ld_data = {}
                json_ld_matches = re.findall(r'<script\s+type=["\']application/ld\+json["\']>(.*?)</script>', html_text, re.I | re.S)
                for block in json_ld_matches:
                    try:
                        parsed_json = json.loads(block.strip())
                        if isinstance(parsed_json, dict):
                            if parsed_json.get("@type") in ("Person", "Article", "BlogPosting"):
                                json_ld_data = parsed_json
                                if not author and parsed_json.get("author"):
                                    a = parsed_json.get("author")
                                    author = a.get("name") if isinstance(a, dict) else str(a)
                                break
                    except Exception:
                        pass

                clean_text = clean_html(html_text)
                excerpt = create_excerpt(description or clean_text, max_length=300)
                domain = extract_domain(norm_url)

                source_record = {
                    "provider": "web",
                    "url": norm_url,
                    "title": title or f"Public Page on {domain}",
                    "domain": domain,
                    "author": author,
                    "content_hash": content_hash,
                    "visibility": "public",
                    "source_type": "article" if "blog" in norm_url or "post" in norm_url else "public_page",
                    "reliability_level": 0.90,
                }

                data = {
                    "canonical_name": author or title,
                    "display_name": author or title,
                    "title": title,
                    "description": description,
                    "excerpt": excerpt,
                    "domain": domain,
                    "author": author,
                    "url": norm_url,
                    "json_ld": json_ld_data,
                    "content": [
                        {
                            "platform": "website",
                            "content_type": "article" if "blog" in norm_url else "public_page",
                            "title": title,
                            "body_excerpt": excerpt,
                            "url": norm_url,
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
                    errors=[f"Failed to fetch public web page: {str(e)}"],
                )

    async def get_content(self, identifier: str) -> ProviderResult:
        return await self.fetch_url(identifier)

    async def get_connections(self, identifier: str) -> ProviderResult:
        return ProviderResult(provider=self.name, success=True, data={"connections": []})

    async def get_sources(self, identifier: str) -> ProviderResult:
        res = await self.fetch_url(identifier)
        return ProviderResult(provider=self.name, success=res.success, data={"sources": res.sources}, sources=res.sources)
