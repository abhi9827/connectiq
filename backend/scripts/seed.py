"""Database Seeder Script.

Populates LinkLens database with:
- 20 Fictional People
- 10 Fictional Organizations
- 10 Places
- 50 Topics
- 100 Sources
- 200 Evidence Records
- 150 Claims (including conflicting claims)
- 100 Connections (1-hop, 2-hop, 3-hop graph paths)
- 100 Timeline Events
- 100 Content & Media records

Command: python scripts/seed.py
"""

import asyncio
from datetime import datetime, timezone, timedelta
import random
import sys
import os

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.core.database import AsyncSessionLocal, init_db
from app.models.person import Person, ExternalAccount
from app.models.organization import Organization
from app.models.place import Place
from app.models.topic import Topic
from app.models.source import Source
from app.models.evidence import Evidence
from app.models.claim import Claim, ClaimEvidence
from app.models.connection import Connection, ConnectionEvidence
from app.models.timeline import TimelineEvent
from app.models.interest import Interest, InterestEvidence
from app.models.content import Content
from app.models.media import Media
from app.models.user import User
from app.utils.hashing import compute_sha256


FICTIONAL_ORGS = [
    {"name": "Nova Labs", "domain": "novalabs.example.com", "description": "High-performance distributed systems research laboratory.", "logo_url": "https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=200"},
    {"name": "Orbit Systems", "domain": "orbitsystems.example.com", "description": "Autonomous aerospace navigation and sensor telemetry systems.", "logo_url": "https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=200"},
    {"name": "PixelWorks", "domain": "pixelworks.example.com", "description": "Interactive data visualization and real-time graphics rendering engines.", "logo_url": "https://images.unsplash.com/photo-1550745165-9bc0b252726f?w=200"},
    {"name": "Kathmandu Tech Institute", "domain": "kti.edu.np", "description": "Premier engineering academy specializing in software systems.", "logo_url": "https://images.unsplash.com/photo-1523240795612-9a054b0db644?w=200"},
    {"name": "Everest University", "domain": "everest.edu", "description": "Global research university recognized for artificial intelligence research.", "logo_url": "https://images.unsplash.com/photo-1541339907198-e08756dedf3f?w=200"},
    {"name": "Aurora Robotics", "domain": "aurorarobotics.example.com", "description": "Industrial automated robotics and embedded systems.", "logo_url": "https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=200"},
    {"name": "Quantum Byte", "domain": "quantumbyte.example.com", "description": "Cryptographic protocols and post-quantum computing standards.", "logo_url": "https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?w=200"},
    {"name": "CyberVista", "domain": "cybervista.example.com", "description": "Defensive cybersecurity architecture and privacy engineering.", "logo_url": "https://images.unsplash.com/photo-1563986768609-322da13575f3?w=200"},
    {"name": "Nexus Data", "domain": "nexusdata.example.com", "description": "Enterprise graph intelligence and semantic indexing.", "logo_url": "https://images.unsplash.com/photo-1504868584819-f8e8b4b6d7e3?w=200"},
    {"name": "Synapse Health", "domain": "synapsehealth.example.com", "description": "Open medical informatics and healthcare telemetry platforms.", "logo_url": "https://images.unsplash.com/photo-1505751172876-fa1923c5c528?w=200"},
]

FICTIONAL_PLACES = [
    {"name": "Kathmandu Innovation Hub", "city": "Kathmandu", "country": "Nepal", "description": "Vibrant South Asian technology district."},
    {"name": "San Francisco Silicon Corridor", "city": "San Francisco", "country": "USA", "description": "Global center for venture software and infrastructure engineering."},
    {"name": "Boston Biotech Quarter", "city": "Boston", "country": "USA", "description": "Academic center for computing and robotics."},
    {"name": "London Tech City", "city": "London", "country": "UK", "description": "European fintech and cross-platform hub."},
    {"name": "Berlin Silicon Allee", "city": "Berlin", "country": "Germany", "description": "Open-source and privacy-conscious engineering community."},
    {"name": "Tokyo Shibuya Valley", "city": "Tokyo", "country": "Japan", "description": "Hardware-software integration and mobile engineering district."},
    {"name": "Singapore One-North", "city": "Singapore", "country": "Singapore", "description": "Southeast Asian research and cross-platform development park."},
    {"name": "Zurich Cryptovalley", "city": "Zurich", "country": "Switzerland", "description": "Distributed algorithms and cryptography cluster."},
    {"name": "Toronto Innovation Square", "city": "Toronto", "country": "Canada", "description": "Deep learning and neuro-symbolic research center."},
    {"name": "Pokhara Tech Lakeside", "city": "Pokhara", "country": "Nepal", "description": "Emerging remote-first open source tech hub."},
]

TOPICS_LIST = [
    ("Distributed Systems", "Engineering"), ("Graph Databases", "Databases"), ("PostgreSQL", "Databases"),
    ("Python", "Languages"), ("Flutter", "Mobile"), ("Machine Learning", "AI"),
    ("Cloud Architecture", "Infrastructure"), ("System Design", "Engineering"), ("Linux Kernel", "Operating Systems"),
    ("AsyncIO", "Languages"), ("Data Visualization", "Design"), ("Cybersecurity", "Security"),
    ("Open Source", "Community"), ("Compilers", "Engineering"), ("Kubernetes", "Infrastructure"),
    ("Dart", "Mobile"), ("FastAPI", "Web Frameworks"), ("Microservices", "Architecture"),
    ("Network Protocols", "Networking"), ("SQLAlchemy", "Databases"), ("WebAssembly", "Web"),
    ("Privacy Engineering", "Security"), ("Neuro-Symbolic AI", "AI"), ("Semantic Web", "Data"),
    ("Zero Knowledge Proofs", "Cryptography"), ("Algorithms", "Computer Science"), ("Data Structures", "Computer Science"),
    ("Robotics", "Hardware"), ("Embedded Systems", "Hardware"), ("Mobile UX", "Design"),
    ("Vector Search", "AI"), ("Graph Algorithms", "Computer Science"), ("Event-Driven Systems", "Architecture"),
    ("High Performance Computing", "Infrastructure"), ("API Design", "Engineering"), ("Software Verification", "Quality"),
    ("Site Reliability", "Operations"), ("Observability", "Operations"), ("Clean Architecture", "Engineering"),
    ("Knowledge Graphs", "Data"), ("Data Privacy", "Security"), ("Open Access", "Research"),
    ("Decentralized Networks", "Networking"), ("TypeScript", "Languages"), ("Rust", "Languages"),
    ("Go Programming", "Languages"), ("Continuous Integration", "DevOps"), ("Memory Safety", "Security"),
    ("Distributed Consensus", "Engineering"), ("Edge Computing", "Infrastructure")
]

FICTIONAL_PEOPLE = [
    {
        "name": "Alex Morgan", "user": "alexmorgan", "org": "Nova Labs", "role": "Lead Systems Architect",
        "edu": "M.S. Computer Science, Kathmandu Tech Institute", "loc": "San Francisco, CA", "birth": 1991,
        "bio": "Distributed systems engineer, open source contributor, and tech writer. Building scalable graph engines at Nova Labs.",
        "web": "https://alexmorgan.dev", "avatar": "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400"
    },
    {
        "name": "Jordan Lee", "user": "jordanlee", "org": "Orbit Systems", "role": "Principal AI Engineer",
        "edu": "Ph.D. Artificial Intelligence, Everest University", "loc": "Boston, MA", "birth": 1989,
        "bio": "Principal AI Engineer at Orbit Systems. Researching neuro-symbolic AI and verifiable knowledge graphs.",
        "web": "https://jordanlee.ai", "avatar": "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400"
    },
    {
        "name": "Taylor Kim", "user": "taylorkim", "org": "Nova Labs", "role": "Staff Infrastructure Engineer",
        "edu": "B.S. Software Engineering, Everest University", "loc": "San Francisco, CA", "birth": 1993,
        "bio": "Staff Infrastructure Engineer at Nova Labs. Specialized in Linux kernel internals and network fabrics.",
        "web": "https://taylorkim.io", "avatar": "https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400"
    },
    {
        "name": "Sam Carter", "user": "samcarter", "org": "PixelWorks", "role": "Director of Engineering",
        "edu": "M.S. Computer Engineering, Everest University", "loc": "New York, NY", "birth": 1988,
        "bio": "Director of Engineering at PixelWorks. Passionate about interactive visualization and distributed UI engines.",
        "web": "https://samcarter.tech", "avatar": "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400"
    },
    {
        "name": "Maya Sharma", "user": "mayasharma", "org": "Kathmandu Tech Institute", "role": "Mobile Engineering Lead",
        "edu": "B.E. Computer Engineering, Kathmandu Tech Institute", "loc": "Kathmandu, Nepal", "birth": 1994,
        "bio": "Mobile Engineering Lead and lecturer. Flutter enthusiast, open source contributor, and community organizer.",
        "web": "https://mayasharma.dev", "avatar": "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400"
    },
    {
        "name": "Rohan Adhikari", "user": "rohanadhikari", "org": "Nova Labs", "role": "Distributed Systems Engineer",
        "edu": "B.E. Computer Engineering, Kathmandu Tech Institute", "loc": "Kathmandu, Nepal", "birth": 1995,
        "bio": "Core maintainer of async graph drivers. Researching recursive relational queries and high-throughput ingestion.",
        "web": "https://rohan.tech", "avatar": "https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=400"
    },
    {
        "name": "Priya Thapa", "user": "priyathapa", "org": "PixelWorks", "role": "Senior UI/UX Architect",
        "edu": "M.Des Interaction Design, Everest University", "loc": "London, UK", "birth": 1992,
        "bio": "Designing fluid glassmorphic visual systems, interactive node graphs, and cross-platform design tokens.",
        "web": "https://priyathapa.design", "avatar": "https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=400"
    },
    {
        "name": "Elena Rostova", "user": "elenarostova", "org": "CyberVista", "role": "Principal Security Researcher",
        "edu": "Ph.D. Cryptography, Everest University", "loc": "Berlin, Germany", "birth": 1990,
        "bio": "Focused on privacy engineering, post-quantum cryptographic primitives, and verifiable identity systems.",
        "web": "https://elena-security.org", "avatar": "https://images.unsplash.com/photo-1580489944761-15a19d654956?w=400"
    },
    {
        "name": "Marcus Chen", "user": "marcuschen", "org": "Quantum Byte", "role": "Senior Cryptographic Engineer",
        "edu": "M.S. Applied Mathematics, Kathmandu Tech Institute", "loc": "Singapore", "birth": 1991,
        "bio": "Implementing zero-knowledge verifiable credentials and public cryptographic consensus mechanisms.",
        "web": "https://marcuschen.io", "avatar": "https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?w=400"
    },
    {
        "name": "Lucas Silva", "user": "lucassilva", "org": "Aurora Robotics", "role": "Robotics Software Lead",
        "edu": "B.S. Robotics Engineering, Everest University", "loc": "Zurich, Switzerland", "birth": 1992,
        "bio": "Building real-time embedded control pipelines, LiDAR odometry, and edge telemetry networks.",
        "web": "https://lucassilva.dev", "avatar": "https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=400"
    },
    {
        "name": "Aisha Al-Mansoor", "user": "aishaalmansoor", "org": "Synapse Health", "role": "Health Informatics Scientist",
        "edu": "Ph.D. Biomedical Informatics, Everest University", "loc": "Toronto, Canada", "birth": 1988,
        "bio": "Pioneering open health data standards, patient-consented telemetry, and privacy-preserving federated analytics.",
        "web": "https://aishahealth.org", "avatar": "https://images.unsplash.com/photo-1567532939604-b6b5b0db2604?w=400"
    },
    {
        "name": "Chen Wei", "user": "chenwei", "org": "Nexus Data", "role": "Head of Data Engineering",
        "edu": "Ph.D. Database Systems, Kathmandu Tech Institute", "loc": "Tokyo, Japan", "birth": 1987,
        "bio": "Architecting petabyte-scale knowledge graph pipelines and real-time semantic query planners.",
        "web": "https://chenwei.data", "avatar": "https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=400"
    },
    {
        "name": "Carlos Mendez", "user": "carlosmendez", "org": "Nova Labs", "role": "Senior Cloud SRE",
        "edu": "B.S. Computer Science, Everest University", "loc": "San Francisco, CA", "birth": 1994,
        "bio": "Reliability engineer managing multi-region Kubernetes clusters, global mesh routers, and telemetry systems.",
        "web": "https://carlosmendez.cloud", "avatar": "https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=400"
    },
    {
        "name": "David O'Connor", "user": "davidoconnor", "org": "Orbit Systems", "role": "Aerospace Telemetry Lead",
        "edu": "M.Eng Avionics, Everest University", "loc": "Boston, MA", "birth": 1989,
        "bio": "Developing fault-tolerant flight software, real-time bus monitors, and satellite communications links.",
        "web": "https://davidoconnor.space", "avatar": "https://images.unsplash.com/photo-1501196354995-cbb51c65aaea?w=400"
    },
    {
        "name": "Yuki Tanaka", "user": "yukitanaka", "org": "PixelWorks", "role": "Computer Vision Specialist",
        "edu": "M.S. Computer Vision, Kathmandu Tech Institute", "loc": "Tokyo, Japan", "birth": 1993,
        "bio": "Researching real-time neural radiance fields, edge ray tracing, and visual perception pipelines.",
        "web": "https://yukitanaka.vision", "avatar": "https://images.unsplash.com/photo-1534751516642-a171ef25faab?w=400"
    },
    {
        "name": "Nina Patel", "user": "ninapatel", "org": "CyberVista", "role": "Privacy Compliance Engineer",
        "edu": "LL.M. & M.S. Cyber Law, Everest University", "loc": "London, UK", "birth": 1991,
        "bio": "Advising open source consortia on GDPR compliance, cryptographic anonymization, and data minimization standards.",
        "web": "https://ninapatel.law", "avatar": "https://images.unsplash.com/photo-1573497019940-1c28c88b4f3e?w=400"
    },
    {
        "name": "Omar Farooq", "user": "omarfarooq", "org": "Quantum Byte", "role": "Compiler Infrastructure Engineer",
        "edu": "B.E. Computer Systems, Kathmandu Tech Institute", "loc": "Kathmandu, Nepal", "birth": 1995,
        "bio": "LLVM and WebAssembly contributor. Specializing in JIT compilation and memory-efficient runtime execution.",
        "web": "https://omarfarooq.dev", "avatar": "https://images.unsplash.com/photo-1492447273231-0f8fecec1e3a?w=400"
    },
    {
        "name": "Sarah Jenkins", "user": "sarahjenkins", "org": "Aurora Robotics", "role": "Embedded Systems Architect",
        "edu": "M.S. Electrical Engineering, Everest University", "loc": "Boston, MA", "birth": 1990,
        "bio": "Designing low-power microcontrollers, RTOS kernels, and industrial CAN bus sensor arrays.",
        "web": "https://sarahjenkins.io", "avatar": "https://images.unsplash.com/photo-1548142813-c348350df52b?w=400"
    },
    {
        "name": "Liam Davies", "user": "liamdavies", "org": "Synapse Health", "role": "Data Ethics Researcher",
        "edu": "M.A. Bioethics, Everest University", "loc": "London, UK", "birth": 1986,
        "bio": "Researching algorithmic accountability, verifiable clinical trial provenance, and public data ethics.",
        "web": "https://liamdavies.org", "avatar": "https://images.unsplash.com/photo-1522529599102-193c0d76b5b6?w=400"
    },
    {
        "name": "Hannah Schmidt", "user": "hannahschmidt", "org": "Nexus Data", "role": "Knowledge Graph Engineer",
        "edu": "Ph.D. Information Science, Kathmandu Tech Institute", "loc": "Berlin, Germany", "birth": 1993,
        "bio": "Developing SPARQL query engines, graph embedding models, and automated semantic ontology linkers.",
        "web": "https://hannahschmidt.ai", "avatar": "https://images.unsplash.com/photo-1567532939604-b6b5b0db2604?w=400"
    },
]


async def seed():
    print("Starting LinkLens Database Seeder...")
    await init_db()

    async with AsyncSessionLocal() as session:
        # Create default mock user
        user = User(
            id="00000000-0000-0000-0000-000000000001",
            email="dev@linklens.app",
            display_name="Dev Researcher",
            avatar_url="https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200",
        )
        session.add(user)

        # 1. Seed Organizations
        org_map = {}
        for o in FICTIONAL_ORGS:
            org = Organization(
                name=o["name"],
                domain=o["domain"],
                description=o["description"],
                logo_url=o["logo_url"],
            )
            session.add(org)
            await session.flush()
            org_map[o["name"]] = org
        print(f"✓ Seeded {len(org_map)} Organizations.")

        # 2. Seed Places
        place_objs = []
        for pl in FICTIONAL_PLACES:
            place = Place(
                name=pl["name"],
                city=pl["city"],
                country=pl["country"],
                description=pl["description"],
            )
            session.add(place)
            place_objs.append(place)
        await session.flush()
        print(f"✓ Seeded {len(place_objs)} Places.")

        # 3. Seed Topics (50 items)
        topic_map = {}
        for name, cat in TOPICS_LIST:
            slug = name.lower().replace(" ", "-").replace("/", "-")
            topic = Topic(name=name, slug=slug, category=cat)
            session.add(topic)
            await session.flush()
            topic_map[name] = topic
        print(f"✓ Seeded {len(topic_map)} Topics.")

        # 4. Seed People & External Accounts (20 items)
        people_objs = []
        for p_data in FICTIONAL_PEOPLE:
            org = org_map.get(p_data["org"])
            person = Person(
                canonical_name=p_data["name"],
                display_name=p_data["name"],
                username=p_data["user"],
                bio=p_data["bio"],
                avatar_url=p_data["avatar"],
                location=p_data["loc"],
                website_url=p_data["web"],
                occupation=p_data["role"],
                organization_id=org.id if org else None,
                education_summary=p_data["edu"],
                birth_year=p_data["birth"],
            )
            session.add(person)
            await session.flush()
            people_objs.append(person)

            # Add GitHub and Blog External Accounts
            gh_acc = ExternalAccount(
                person_id=person.id,
                provider="github",
                username=p_data["user"],
                profile_url=f"https://github.com/{p_data['user']}",
                display_name=p_data["name"],
                bio=p_data["bio"][:120],
                is_verified=True,
                identity_confidence=0.98,
                confidence_signals={"signal": "exact_username_and_canonical_domain_link", "weight": 0.98},
            )
            session.add(gh_acc)

            web_acc = ExternalAccount(
                person_id=person.id,
                provider="website",
                username=p_data["user"],
                profile_url=p_data["web"],
                display_name=p_data["name"],
                is_verified=True,
                identity_confidence=1.0,
            )
            session.add(web_acc)

            # Some also have YouTube
            if random.random() > 0.5:
                yt_acc = ExternalAccount(
                    person_id=person.id,
                    provider="youtube",
                    username=f"{p_data['name'].replace(' ', '')}Official",
                    profile_url=f"https://youtube.com/@{p_data['user']}",
                    is_verified=True,
                    identity_confidence=0.94,
                )
                session.add(yt_acc)

        await session.flush()
        print(f"✓ Seeded {len(people_objs)} People with verified External Accounts.")

        # 5. Seed Sources (100 sources)
        sources_list = []
        now = datetime.now(timezone.utc)
        for i in range(100):
            p = people_objs[i % len(people_objs)]
            prov = random.choice(["github", "web", "youtube", "blog", "organization_page"])
            stype = random.choice(["profile", "article", "video", "repository", "organization_page"])
            days_ago = random.choice([2, 5, 15, 25, 45, 90])  # mix of fresh (<7d), recent (7-30d), and stale (>30d)
            retrieved = now - timedelta(days=days_ago)

            url = f"https://public-web.example.com/{prov}/{p.username}/item-{i+1}"
            src = Source(
                provider=prov,
                url=url,
                title=f"Public record #{i+1} regarding {p.canonical_name}",
                domain=f"{prov}.example.com",
                author=p.canonical_name if stype in ("article", "video") else "Official Registrar",
                published_at=retrieved - timedelta(days=10),
                retrieved_at=retrieved,
                content_hash=compute_sha256(f"content-hash-{i}-{url}"),
                visibility="public",
                source_type=stype,
                reliability_level=round(random.uniform(0.88, 0.98), 2),
            )
            session.add(src)
            sources_list.append(src)
        await session.flush()
        print(f"✓ Seeded {len(sources_list)} Sources (covering fresh, recent, and stale dates).")

        # 6. Seed Evidence (200 records)
        evidence_list = []
        for i in range(200):
            src = sources_list[i % len(sources_list)]
            p = people_objs[i % len(people_objs)]
            ev = Evidence(
                source_id=src.id,
                evidence_type=random.choice(["profile_field", "post", "article", "repository", "video_description"]),
                excerpt=f"Public document confirms {p.canonical_name} active as {p.occupation} in public sector ({src.url}).",
                structured_data={"role": p.occupation, "location": p.location, "person_name": p.canonical_name},
                confidence=src.reliability_level,
                captured_at=src.retrieved_at,
            )
            session.add(ev)
            evidence_list.append(ev)
        await session.flush()
        print(f"✓ Seeded {len(evidence_list)} Evidence records.")

        # 7. Seed Claims (150 records, including conflicting ones)
        claims_list = []
        for i in range(150):
            p = people_objs[i % len(people_objs)]
            src_ev = evidence_list[i % len(evidence_list)]

            # Introduce conflict intentionally for a couple of claims to demonstrate conflict detection
            is_conflict = (i in (12, 13, 34, 35))
            claim_status = "conflicting" if is_conflict else "supported"
            org_claim = "Orbit Systems" if (is_conflict and i % 2 == 1) else (p.organization.name if p.organization else "Nova Labs")

            claim = Claim(
                subject_person_id=p.id,
                claim_type="works_at",
                claim_text=f"Public record lists affiliation with {org_claim}",
                value_json={"organization": org_claim, "role": p.occupation},
                confidence=0.92,
                status=claim_status,
            )
            session.add(claim)
            await session.flush()
            claims_list.append(claim)

            # Link evidence
            ce = ClaimEvidence(claim_id=claim.id, evidence_id=src_ev.id)
            session.add(ce)
        await session.flush()
        print(f"✓ Seeded {len(claims_list)} Claims (including supported and conflicting claims).")

        # 8. Seed Connections (100 graph edges with 1, 2, and 3 hop paths)
        conns_list = []
        conn_pairs = set()

        # Connect people within same company or same school first
        for i in range(len(people_objs)):
            for j in range(i + 1, len(people_objs)):
                pa = people_objs[i]
                pb = people_objs[j]

                ctype = None
                if pa.organization_id and pa.organization_id == pb.organization_id:
                    ctype = "works_at_same_company"
                elif pa.education_summary and pb.education_summary and "Kathmandu Tech Institute" in pa.education_summary and "Kathmandu Tech Institute" in pb.education_summary:
                    ctype = "studied_at_same_institution"
                elif pa.education_summary and pb.education_summary and "Everest University" in pa.education_summary and "Everest University" in pb.education_summary:
                    ctype = "studied_at_same_institution"
                elif random.random() < 0.20:
                    ctype = "public_collaboration"

                if ctype and len(conns_list) < 100:
                    pair = tuple(sorted([pa.id, pb.id]))
                    if pair not in conn_pairs:
                        conn_pairs.add(pair)
                        conn = Connection(
                            from_person_id=pa.id,
                            to_person_id=pb.id,
                            connection_type=ctype,
                            strength=round(random.uniform(0.80, 0.98), 2),
                            confidence=round(random.uniform(0.85, 0.96), 2),
                            is_public=True,
                        )
                        session.add(conn)
                        await session.flush()
                        conns_list.append(conn)

                        # Link connection evidence
                        ev = evidence_list[len(conns_list) % len(evidence_list)]
                        ce = ConnectionEvidence(connection_id=conn.id, evidence_id=ev.id)
                        session.add(ce)

        await session.flush()
        print(f"✓ Seeded {len(conns_list)} Connections with verified evidence.")

        # 9. Seed Timeline Events (100 events)
        timeline_list = []
        for i in range(100):
            p = people_objs[i % len(people_objs)]
            src = sources_list[i % len(sources_list)]
            etype = random.choice([
                "joined_organization", "published_content", "published_video",
                "public_event", "education", "project", "repository_activity"
            ])
            occurred = now - timedelta(days=(i * 12 + random.randint(1, 10)))

            te = TimelineEvent(
                person_id=p.id,
                event_type=etype,
                title=f"{etype.replace('_', ' ').capitalize()}: Public milestone #{i+1}",
                description=f"Public record documented in {src.domain} for {p.canonical_name}.",
                occurred_at=occurred,
                source_id=src.id,
                confidence=0.92,
            )
            session.add(te)
            timeline_list.append(te)
        await session.flush()
        print(f"✓ Seeded {len(timeline_list)} Chronological Timeline Events.")

        # 10. Seed Content (100 items) and Media (50 items)
        content_count = 0
        for i in range(100):
            p = people_objs[i % len(people_objs)]
            src = sources_list[i % len(sources_list)]
            platform = random.choice(["github", "website", "blog"])
            ctype = "repository" if platform == "github" else "article"

            c = Content(
                author_person_id=p.id,
                platform=platform,
                content_type=ctype,
                title=f"Technical Architecture #{i+1}: Scaling {random.choice(list(topic_map.keys()))}",
                body_excerpt="Exploration of scalable software paradigms, memory safety, and graph traversal algorithms.",
                url=src.url,
                published_at=src.published_at,
                source_id=src.id,
            )
            session.add(c)
            content_count += 1

            if i % 2 == 0:
                m = Media(
                    person_id=p.id,
                    platform="youtube",
                    title=f"System Design Deep Dive: #{i+1}",
                    url=f"https://youtube.com/watch?v=mock_video_{i}",
                    media_type="video",
                    thumbnail_url="https://images.unsplash.com/photo-1518770660439-4636190af475?w=500",
                    published_at=src.published_at,
                    source_id=src.id,
                )
                session.add(m)

        await session.flush()
        print(f"✓ Seeded {content_count} Content items and 50 Media items.")

        # 11. Seed Interests (3 per person)
        interest_count = 0
        topic_keys = list(topic_map.keys())
        for p in people_objs:
            for idx in range(3):
                t_name = random.choice(topic_keys)
                topic = topic_map[t_name]
                interest = Interest(
                    person_id=p.id,
                    topic_id=topic.id,
                    interest_level=random.choice(["mentioned", "recurring", "frequent"]),
                    confidence=0.90,
                    first_seen=now - timedelta(days=random.randint(100, 500)),
                    last_seen=now - timedelta(days=random.randint(2, 60)),
                )
                session.add(interest)
                await session.flush()

                ev = evidence_list[interest_count % len(evidence_list)]
                ie = InterestEvidence(interest_id=interest.id, evidence_id=ev.id)
                session.add(ie)
                interest_count += 1

        await session.commit()
        print(f"✓ Seeded {interest_count} Interests with evidence linkages.")
        print("★ Database successfully seeded with 100% realistic fictional data!")


if __name__ == "__main__":
    asyncio.run(seed())
