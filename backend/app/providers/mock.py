"""Mock Provider supplying realistic fictional public data for zero-cost development and testing."""

from datetime import datetime, timezone, timedelta
from typing import List
from app.providers.base import BaseProvider, ProviderResult


MOCK_PEOPLE_DATABASE = {
    "alex_morgan": {
        "canonical_name": "Alex Morgan",
        "display_name": "Alex Morgan",
        "username": "alexmorgan",
        "occupation": "Lead Systems Architect",
        "organization": "Nova Labs",
        "location": "San Francisco, CA",
        "education": "M.S. Computer Science, Kathmandu Tech Institute",
        "bio": "Distributed systems engineer, open source contributor, and tech writer. Building scalable graph engines at Nova Labs.",
        "website_url": "https://alexmorgan.dev",
        "avatar_url": "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400",
        "birth_year": 1991,
        "external_accounts": [
            {
                "provider": "github",
                "username": "alexmorgan",
                "profile_url": "https://github.com/alexmorgan",
                "is_verified": True,
                "identity_confidence": 0.98,
                "bio": "Distributed systems engineer at @novalabs. Creator of FastGraph.",
            },
            {
                "provider": "youtube",
                "username": "AlexTechOfficial",
                "profile_url": "https://youtube.com/@AlexTechOfficial",
                "is_verified": True,
                "identity_confidence": 0.94,
                "bio": "Deep dives into system design, graph databases, and Python backend performance.",
            },
            {
                "provider": "website",
                "username": "alexmorgan.dev",
                "profile_url": "https://alexmorgan.dev",
                "is_verified": True,
                "identity_confidence": 1.0,
                "bio": "Personal blog covering distributed caching, async python, and graph architectures.",
            },
        ],
        "claims": [
            {
                "claim_type": "works_at",
                "claim_text": "Works as Lead Systems Architect at Nova Labs",
                "value_json": {"role": "Lead Systems Architect", "company": "Nova Labs"},
                "confidence": 0.98,
                "status": "supported",
            },
            {
                "claim_type": "studied_at",
                "claim_text": "Completed M.S. in Computer Science at Kathmandu Tech Institute",
                "value_json": {"degree": "M.S. Computer Science", "school": "Kathmandu Tech Institute"},
                "confidence": 0.95,
                "status": "supported",
            },
            {
                "claim_type": "interested_in",
                "claim_text": "Frequently publishes research on Distributed Systems and Graph Algorithms",
                "value_json": {"topics": ["Distributed Systems", "Graph Databases", "Python"]},
                "confidence": 0.92,
                "status": "supported",
            },
        ],
        "connections": [
            {
                "target_identifier": "taylor_kim",
                "connection_type": "works_at_same_company",
                "strength": 0.95,
                "confidence": 0.96,
                "reason": "Both listed on Nova Labs official public engineering directory.",
            },
            {
                "target_identifier": "maya_sharma",
                "connection_type": "studied_at_same_institution",
                "strength": 0.85,
                "confidence": 0.92,
                "reason": "Both alumni of Kathmandu Tech Institute Computer Science department.",
            },
            {
                "target_identifier": "jordan_lee",
                "connection_type": "public_collaboration",
                "strength": 0.88,
                "confidence": 0.90,
                "reason": "Co-authored public open-source benchmark for distributed graph storage.",
            },
        ],
        "timeline": [
            {
                "event_type": "joined_organization",
                "title": "Joined Nova Labs as Lead Systems Architect",
                "description": "Announced joining Nova Labs to head the Core Graph Infrastructure team.",
                "occurred_at": (datetime.now(timezone.utc) - timedelta(days=400)).isoformat(),
            },
            {
                "event_type": "education",
                "title": "Graduated from Kathmandu Tech Institute",
                "description": "Graduated with honors in Computer Science & Distributed Engineering.",
                "occurred_at": (datetime.now(timezone.utc) - timedelta(days=1800)).isoformat(),
            },
            {
                "event_type": "published_content",
                "title": "Published: 'Scaling Graph Queries on PostgreSQL'",
                "description": "Technical article analyzing recursive CTE performance versus dedicated engines.",
                "occurred_at": (datetime.now(timezone.utc) - timedelta(days=45)).isoformat(),
            },
        ],
        "content": [
            {
                "platform": "website",
                "content_type": "article",
                "title": "Scaling Graph Queries on PostgreSQL",
                "body_excerpt": "Can a relational database handle multi-hop graph queries efficiently? We benchmark recursive CTEs against standard tree traversals.",
                "url": "https://alexmorgan.dev/scaling-graphs-postgresql",
                "published_at": (datetime.now(timezone.utc) - timedelta(days=45)).isoformat(),
            },
            {
                "platform": "github",
                "content_type": "repository",
                "title": "fast-graph-core",
                "body_excerpt": "High-performance async graph engine written in Python and C++ extensions.",
                "url": "https://github.com/alexmorgan/fast-graph-core",
                "published_at": (datetime.now(timezone.utc) - timedelta(days=120)).isoformat(),
            },
        ],
        "media": [
            {
                "platform": "youtube",
                "media_type": "video",
                "title": "System Design: Graph Traversal at Scale",
                "url": "https://youtube.com/watch?v=mock_alex_01",
                "thumbnail_url": "https://images.unsplash.com/photo-1518770660439-4636190af475?w=500",
                "published_at": (datetime.now(timezone.utc) - timedelta(days=20)).isoformat(),
            }
        ],
        "topics": ["Distributed Systems", "Graph Databases", "Python", "PostgreSQL", "Cloud Architecture"],
    },
    "jordan_lee": {
        "canonical_name": "Jordan Lee",
        "display_name": "Jordan Lee",
        "username": "jordanlee",
        "occupation": "Principal AI Engineer",
        "organization": "Orbit Systems",
        "location": "Boston, MA",
        "education": "Ph.D. Artificial Intelligence, Everest University",
        "bio": "Principal AI Engineer at Orbit Systems. Researching neuro-symbolic AI and verifiable knowledge graphs.",
        "website_url": "https://jordanlee.ai",
        "avatar_url": "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400",
        "birth_year": 1989,
        "external_accounts": [
            {
                "provider": "github",
                "username": "jordanlee-ai",
                "profile_url": "https://github.com/jordanlee-ai",
                "is_verified": True,
                "identity_confidence": 0.98,
                "bio": "Principal AI Engineer @orbitsystems.",
            },
            {
                "provider": "website",
                "username": "jordanlee.ai",
                "profile_url": "https://jordanlee.ai",
                "is_verified": True,
                "identity_confidence": 1.0,
                "bio": "AI research notes and publication archive.",
            },
        ],
        "claims": [
            {
                "claim_type": "works_at",
                "claim_text": "Works as Principal AI Engineer at Orbit Systems",
                "value_json": {"role": "Principal AI Engineer", "company": "Orbit Systems"},
                "confidence": 0.97,
                "status": "supported",
            },
            {
                "claim_type": "studied_at",
                "claim_text": "Ph.D. in AI from Everest University",
                "value_json": {"degree": "Ph.D. Artificial Intelligence", "school": "Everest University"},
                "confidence": 0.96,
                "status": "supported",
            },
        ],
        "connections": [
            {
                "target_identifier": "sam_carter",
                "connection_type": "studied_at_same_institution",
                "strength": 0.90,
                "confidence": 0.93,
                "reason": "Both earned degrees at Everest University.",
            },
            {
                "target_identifier": "alex_morgan",
                "connection_type": "public_collaboration",
                "strength": 0.88,
                "confidence": 0.90,
                "reason": "Co-authored public open-source benchmark for distributed graph storage.",
            },
        ],
        "timeline": [
            {
                "event_type": "joined_organization",
                "title": "Joined Orbit Systems as Principal AI Engineer",
                "description": "Leading the applied machine learning research lab.",
                "occurred_at": (datetime.now(timezone.utc) - timedelta(days=600)).isoformat(),
            }
        ],
        "content": [],
        "media": [],
        "topics": ["Artificial Intelligence", "Machine Learning", "Graph Databases", "Python"],
    },
    "taylor_kim": {
        "canonical_name": "Taylor Kim",
        "display_name": "Taylor Kim",
        "username": "taylorkim",
        "occupation": "Staff Infrastructure Engineer",
        "organization": "Nova Labs",
        "location": "San Francisco, CA",
        "education": "B.S. Software Engineering, Everest University",
        "bio": "Staff Infrastructure Engineer at Nova Labs. Specialized in Linux kernel internals and network fabrics.",
        "website_url": "https://taylorkim.io",
        "avatar_url": "https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400",
        "birth_year": 1993,
        "external_accounts": [
            {
                "provider": "github",
                "username": "taylorkim",
                "profile_url": "https://github.com/taylorkim",
                "is_verified": True,
                "identity_confidence": 0.97,
            }
        ],
        "claims": [
            {
                "claim_type": "works_at",
                "claim_text": "Works as Staff Infrastructure Engineer at Nova Labs",
                "value_json": {"role": "Staff Infrastructure Engineer", "company": "Nova Labs"},
                "confidence": 0.98,
                "status": "supported",
            }
        ],
        "connections": [
            {
                "target_identifier": "alex_morgan",
                "connection_type": "works_at_same_company",
                "strength": 0.95,
                "confidence": 0.96,
                "reason": "Both listed on Nova Labs official public engineering directory.",
            }
        ],
        "timeline": [],
        "content": [],
        "media": [],
        "topics": ["Cloud Architecture", "Distributed Systems", "Linux"],
    },
    "sam_carter": {
        "canonical_name": "Sam Carter",
        "display_name": "Sam Carter",
        "username": "samcarter",
        "occupation": "Director of Engineering",
        "organization": "PixelWorks",
        "location": "New York, NY",
        "education": "M.S. Computer Engineering, Everest University",
        "bio": "Director of Engineering at PixelWorks. Passionate about interactive visualization and distributed UI engines.",
        "website_url": "https://samcarter.tech",
        "avatar_url": "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400",
        "birth_year": 1988,
        "external_accounts": [
            {
                "provider": "github",
                "username": "samcarter",
                "profile_url": "https://github.com/samcarter",
                "is_verified": True,
                "identity_confidence": 0.96,
            }
        ],
        "claims": [
            {
                "claim_type": "works_at",
                "claim_text": "Director of Engineering at PixelWorks",
                "value_json": {"role": "Director of Engineering", "company": "PixelWorks"},
                "confidence": 0.97,
                "status": "supported",
            }
        ],
        "connections": [
            {
                "target_identifier": "jordan_lee",
                "connection_type": "studied_at_same_institution",
                "strength": 0.90,
                "confidence": 0.93,
                "reason": "Both earned degrees at Everest University.",
            }
        ],
        "timeline": [],
        "content": [],
        "media": [],
        "topics": ["Visualization", "Cloud Architecture", "Python"],
    },
    "maya_sharma": {
        "canonical_name": "Maya Sharma",
        "display_name": "Maya Sharma",
        "username": "mayasharma",
        "occupation": "Mobile Engineering Lead",
        "organization": "Everest Tech",
        "location": "Kathmandu, Nepal",
        "education": "B.E. Computer Engineering, Kathmandu Tech Institute",
        "bio": "Mobile Engineering Lead at Everest Tech. Flutter enthusiast, open source contributor, and community organizer.",
        "website_url": "https://mayasharma.dev",
        "avatar_url": "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400",
        "birth_year": 1994,
        "external_accounts": [
            {
                "provider": "github",
                "username": "mayasharma",
                "profile_url": "https://github.com/mayasharma",
                "is_verified": True,
                "identity_confidence": 0.98,
            }
        ],
        "claims": [
            {
                "claim_type": "works_at",
                "claim_text": "Works as Mobile Engineering Lead at Everest Tech",
                "value_json": {"role": "Mobile Engineering Lead", "company": "Everest Tech"},
                "confidence": 0.98,
                "status": "supported",
            }
        ],
        "connections": [
            {
                "target_identifier": "alex_morgan",
                "connection_type": "studied_at_same_institution",
                "strength": 0.85,
                "confidence": 0.92,
                "reason": "Both alumni of Kathmandu Tech Institute.",
            }
        ],
        "timeline": [],
        "content": [],
        "media": [],
        "topics": ["Mobile Development", "Flutter", "Cross-Platform UI"],
    },
}


class MockProvider(BaseProvider):
    """Provides complete, authentic mock public data without requiring external network or API keys."""

    def __init__(self):
        super().__init__(name="mock")

    async def search_person(self, query: str) -> List[ProviderResult]:
        q = query.lower().strip()
        results = []
        for key, p in MOCK_PEOPLE_DATABASE.items():
            if (
                q in p["canonical_name"].lower()
                or q in p["username"].lower()
                or q in p.get("occupation", "").lower()
                or q in p.get("organization", "").lower()
            ):
                source_record = {
                    "provider": "mock",
                    "url": f"https://mock-public-web.linklens.app/people/{key}",
                    "title": f"Public Profile of {p['canonical_name']}",
                    "visibility": "public",
                    "source_type": "profile",
                    "reliability_level": 0.95,
                }
                results.append(
                    ProviderResult(
                        provider=self.name,
                        success=True,
                        data=p,
                        sources=[source_record],
                    )
                )
        return results

    async def get_person(self, identifier: str) -> ProviderResult:
        key = identifier.lower().replace(" ", "_").replace("-", "_")
        person = MOCK_PEOPLE_DATABASE.get(key)
        if not person:
            # Fallback search by canonical name or username
            for k, p in MOCK_PEOPLE_DATABASE.items():
                if p["username"].lower() == key or p["canonical_name"].lower() == identifier.lower():
                    person = p
                    key = k
                    break

        if not person:
            return ProviderResult(
                provider=self.name,
                success=False,
                errors=[f"Person '{identifier}' not found in mock database."],
            )

        source_record = {
            "provider": "mock",
            "url": f"https://mock-public-web.linklens.app/people/{key}",
            "title": f"Public Profile of {person['canonical_name']}",
            "visibility": "public",
            "source_type": "profile",
            "reliability_level": 0.95,
        }
        return ProviderResult(
            provider=self.name,
            success=True,
            data=person,
            sources=[source_record],
        )

    async def get_profile(self, username: str) -> ProviderResult:
        return await self.get_person(username)

    async def get_content(self, identifier: str) -> ProviderResult:
        res = await self.get_person(identifier)
        if not res.success:
            return res
        return ProviderResult(
            provider=self.name,
            success=True,
            data={"content": res.data.get("content", [])},
            sources=res.sources,
        )

    async def get_connections(self, identifier: str) -> ProviderResult:
        res = await self.get_person(identifier)
        if not res.success:
            return res
        return ProviderResult(
            provider=self.name,
            success=True,
            data={"connections": res.data.get("connections", [])},
            sources=res.sources,
        )

    async def get_sources(self, identifier: str) -> ProviderResult:
        res = await self.get_person(identifier)
        if not res.success:
            return res
        return ProviderResult(
            provider=self.name,
            success=True,
            data={"sources": res.sources},
            sources=res.sources,
        )
