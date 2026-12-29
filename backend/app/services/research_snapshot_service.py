"""Research Snapshot and Differential Analysis Service.

Creates point-in-time snapshots of research results and computes differences between runs.
"""

from typing import Any, Dict, List
from sqlalchemy import select, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.claim import Claim
from app.models.connection import Connection
from app.models.person import Person
from app.models.versioning import ResearchSnapshot


class ResearchSnapshotService:
    @staticmethod
    async def create_snapshot(
        db: AsyncSession,
        research_project_id: str,
        person_id: str,
    ) -> ResearchSnapshot:
        # Fetch person and related data
        person_res = await db.execute(select(Person).where(Person.id == person_id))
        person = person_res.scalars().first()

        claims_res = await db.execute(
            select(Claim).where(Claim.subject_person_id == person_id)
        )
        claims = claims_res.scalars().all()

        conns_res = await db.execute(
            select(Connection).where(
                (Connection.from_person_id == person_id) | (Connection.to_person_id == person_id)
            )
        )
        connections = conns_res.scalars().all()

        # Evidence count
        evidence_count = 0
        source_ids = set()
        for c in claims:
            for ev in getattr(c, "evidence_items", []):
                evidence_count += 1
                if ev.source_id:
                    source_ids.add(ev.source_id)

        summary_json = {
            "person_name": person.display_name if person else "Unknown",
            "claims": [
                {"id": c.id, "type": c.claim_type, "text": c.claim_text, "status": c.status}
                for c in claims
            ],
            "connections": [
                {
                    "id": conn.id,
                    "from_person_id": conn.from_person_id,
                    "to_person_id": conn.to_person_id,
                    "type": conn.connection_type,
                    "label": conn.connection_type,
                }
                for conn in connections
            ],
            "source_ids": list(source_ids),
        }

        snapshot = ResearchSnapshot(
            research_project_id=research_project_id,
            person_id=person_id,
            summary_json=summary_json,
            source_count=len(source_ids),
            evidence_count=evidence_count,
            claim_count=len(claims),
            connection_count=len(connections),
        )
        db.add(snapshot)
        await db.commit()
        await db.refresh(snapshot)
        return snapshot

    @staticmethod
    async def get_latest_snapshots(
        db: AsyncSession, person_id: str, limit: int = 2
    ) -> List[ResearchSnapshot]:
        res = await db.execute(
            select(ResearchSnapshot)
            .where(ResearchSnapshot.person_id == person_id)
            .order_by(desc(ResearchSnapshot.generated_at))
            .limit(limit)
        )
        return list(res.scalars().all())

    @staticmethod
    async def compute_diff(
        db: AsyncSession,
        current_snapshot_id: str,
        previous_snapshot_id: str,
    ) -> Dict[str, Any]:
        """Compute the delta between two research snapshots."""
        res_curr = await db.execute(
            select(ResearchSnapshot).where(ResearchSnapshot.id == current_snapshot_id)
        )
        curr = res_curr.scalars().first()

        res_prev = await db.execute(
            select(ResearchSnapshot).where(ResearchSnapshot.id == previous_snapshot_id)
        )
        prev = res_prev.scalars().first()

        if not curr or not prev:
            raise ValueError("Both snapshots must exist to compute a diff.")

        curr_data = curr.summary_json or {}
        prev_data = prev.summary_json or {}

        curr_claims = {c["id"]: c for c in curr_data.get("claims", [])}
        prev_claims = {c["id"]: c for c in prev_data.get("claims", [])}

        new_claims = [c for cid, c in curr_claims.items() if cid not in prev_claims]
        removed_claims = [c for cid, c in prev_claims.items() if cid not in curr_claims]
        changed_claims = [
            {"current": c, "previous": prev_claims[cid]}
            for cid, c in curr_claims.items()
            if cid in prev_claims and (c.get("status") != prev_claims[cid].get("status") or c.get("text") != prev_claims[cid].get("text"))
        ]

        curr_sources = set(curr_data.get("source_ids", []))
        prev_sources = set(prev_data.get("source_ids", []))
        new_sources = list(curr_sources - prev_sources)
        removed_sources = list(prev_sources - curr_sources)

        curr_conns = {c["id"]: c for c in curr_data.get("connections", [])}
        prev_conns = {c["id"]: c for c in prev_data.get("connections", [])}
        new_connections = [c for cid, c in curr_conns.items() if cid not in prev_conns]
        removed_connections = [c for cid, c in prev_conns.items() if cid not in curr_conns]

        return {
            "current_snapshot_id": current_snapshot_id,
            "previous_snapshot_id": previous_snapshot_id,
            "new_claims": new_claims,
            "removed_claims": removed_claims,
            "changed_claims": changed_claims,
            "new_sources": new_sources,
            "removed_sources": removed_sources,
            "new_connections": new_connections,
            "removed_connections": removed_connections,
        }
