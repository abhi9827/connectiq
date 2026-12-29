"""Universal Search Service across multiple entity domains."""

from typing import List
from sqlalchemy import or_, select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person
from app.models.organization import Organization
from app.models.place import Place
from app.models.topic import Topic
from app.models.content import Content
from app.schemas.search import SearchResponse, SearchResultItem


class SearchService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def search(self, query: str, limit: int = 25) -> SearchResponse:
        q = query.strip()
        if not q:
            return SearchResponse(query="", total_results=0, results=[])

        pattern = f"%{q}%"
        results: List[SearchResultItem] = []

        # 1. People
        p_stmt = (
            select(Person)
            .where(
                or_(
                    Person.canonical_name.ilike(pattern),
                    Person.display_name.ilike(pattern),
                    Person.username.ilike(pattern),
                    Person.occupation.ilike(pattern),
                )
            )
            .limit(limit)
        )
        p_res = await self.db.execute(p_stmt)
        for p in p_res.scalars().all():
            results.append(
                SearchResultItem(
                    id=p.id,
                    type="person",
                    title=p.display_name,
                    subtitle=f"{p.occupation or ''} at {p.organization.name if p.organization else ''}".strip(" at "),
                    avatar_url=p.avatar_url,
                    url=p.website_url,
                    relevance_score=1.0 if q.lower() in p.canonical_name.lower() else 0.85,
                    confidence=0.95,
                    metadata={"username": p.username, "location": p.location},
                )
            )

        # 2. Organizations
        org_stmt = select(Organization).where(Organization.name.ilike(pattern)).limit(limit)
        org_res = await self.db.execute(org_stmt)
        for org in org_res.scalars().all():
            results.append(
                SearchResultItem(
                    id=org.id,
                    type="organization",
                    title=org.name,
                    subtitle=org.description,
                    avatar_url=org.logo_url,
                    relevance_score=0.90,
                    confidence=0.95,
                    metadata={"domain": org.domain},
                )
            )

        # 3. Places
        place_stmt = select(Place).where(or_(Place.name.ilike(pattern), Place.city.ilike(pattern))).limit(limit)
        place_res = await self.db.execute(place_stmt)
        for pl in place_res.scalars().all():
            results.append(
                SearchResultItem(
                    id=pl.id,
                    type="place",
                    title=pl.name,
                    subtitle=f"{pl.city or ''}, {pl.country or ''}".strip(", "),
                    relevance_score=0.80,
                    confidence=0.90,
                )
            )

        # 4. Topics
        topic_stmt = select(Topic).where(Topic.name.ilike(pattern)).limit(limit)
        topic_res = await self.db.execute(topic_stmt)
        for top in topic_res.scalars().all():
            results.append(
                SearchResultItem(
                    id=top.id,
                    type="topic",
                    title=top.name,
                    subtitle=top.category,
                    relevance_score=0.85,
                    confidence=0.95,
                    metadata={"slug": top.slug},
                )
            )

        # 5. Content
        c_stmt = select(Content).where(Content.title.ilike(pattern)).limit(limit)
        c_res = await self.db.execute(c_stmt)
        for c in c_res.scalars().all():
            results.append(
                SearchResultItem(
                    id=c.id,
                    type="content",
                    title=c.title,
                    subtitle=f"Published on {c.platform}",
                    url=c.url,
                    relevance_score=0.75,
                    confidence=0.90,
                    metadata={"content_type": c.content_type},
                )
            )

        # Sort by relevance score descending
        results.sort(key=lambda x: x.relevance_score, reverse=True)

        return SearchResponse(
            query=q,
            total_results=len(results),
            results=results[:limit],
        )
