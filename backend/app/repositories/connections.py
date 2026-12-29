"""Connection and Graph Repository with 1/2/3 hop BFS traversal and cycle detection."""

from abc import ABC, abstractmethod
from typing import Any, Dict, List, Optional, Set, Tuple
from sqlalchemy import select, or_, and_
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.connection import Connection
from app.models.person import Person


class GraphRepository(ABC):
    """Abstract interface for graph traversal operations."""

    @abstractmethod
    async def get_connections_for_person(self, person_id: str) -> List[Connection]:
        pass

    @abstractmethod
    async def traverse_subgraph(self, root_person_id: str, max_hops: int = 3) -> Dict[str, Any]:
        pass

    @abstractmethod
    async def find_paths(self, from_person_id: str, to_person_id: str, max_hops: int = 3) -> List[Dict[str, Any]]:
        pass


class PostgresGraphRepository(GraphRepository):
    """
    Graph repository executing recursive / BFS traversals with cycle avoidance.
    Portable across PostgreSQL and SQLite.
    """

    def __init__(self, db: AsyncSession):
        self.db = db

    async def create(self, connection: Connection) -> Connection:
        self.db.add(connection)
        await self.db.flush()
        return connection

    async def get_by_id(self, connection_id: str) -> Optional[Connection]:
        stmt = select(Connection).where(Connection.id == connection_id)
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def get_existing_connection(self, person_a: str, person_b: str) -> Optional[Connection]:
        stmt = select(Connection).where(
            or_(
                and_(Connection.from_person_id == person_a, Connection.to_person_id == person_b),
                and_(Connection.from_person_id == person_b, Connection.to_person_id == person_a),
            )
        )
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def get_connections_for_person(self, person_id: str) -> List[Connection]:
        stmt = select(Connection).where(
            or_(
                Connection.from_person_id == person_id,
                Connection.to_person_id == person_id,
            )
        )
        result = await self.db.execute(stmt)
        return list(result.scalars().all())

    async def traverse_subgraph(self, root_person_id: str, max_hops: int = 3) -> Dict[str, Any]:
        """
        Traverse graph outward up to max_hops (clamped between 1 and 3).
        Collects all visited nodes (people) and edges (connections).
        """
        max_hops = min(max(max_hops, 1), 3)

        visited_nodes: Dict[str, int] = {root_person_id: 0}  # person_id -> hop level
        current_level_nodes = {root_person_id}
        collected_edges: Dict[str, Connection] = {}  # connection_id -> connection

        for hop in range(1, max_hops + 1):
            if not current_level_nodes:
                break

            # Fetch all connections involving nodes in current level
            stmt = select(Connection).where(
                or_(
                    Connection.from_person_id.in_(current_level_nodes),
                    Connection.to_person_id.in_(current_level_nodes),
                )
            )
            result = await self.db.execute(stmt)
            connections = result.scalars().all()

            next_level_nodes: Set[str] = set()
            for conn in connections:
                collected_edges[conn.id] = conn

                # Determine the adjacent node
                other_id = (
                    conn.to_person_id
                    if conn.from_person_id in current_level_nodes
                    else conn.from_person_id
                )

                if other_id not in visited_nodes:
                    visited_nodes[other_id] = hop
                    next_level_nodes.add(other_id)

            current_level_nodes = next_level_nodes

        # Retrieve person records for all visited nodes
        person_ids = list(visited_nodes.keys())
        p_stmt = select(Person).where(Person.id.in_(person_ids))
        p_res = await self.db.execute(p_stmt)
        people = {p.id: p for p in p_res.scalars().all()}

        nodes_data = []
        for pid, hop in visited_nodes.items():
            p = people.get(pid)
            if p:
                nodes_data.append({
                    "id": p.id,
                    "label": p.display_name,
                    "canonical_name": p.canonical_name,
                    "avatar_url": p.avatar_url,
                    "occupation": p.occupation,
                    "hop": hop,
                })

        edges_data = []
        for conn in collected_edges.values():
            edges_data.append({
                "id": conn.id,
                "source": conn.from_person_id,
                "target": conn.to_person_id,
                "connection_type": conn.connection_type,
                "strength": conn.strength,
                "confidence": conn.confidence,
                "evidence_count": len(conn.evidence_items) if hasattr(conn, "evidence_items") else 0,
            })

        return {
            "root_id": root_person_id,
            "hops": max_hops,
            "nodes": nodes_data,
            "edges": edges_data,
        }

    async def find_paths(
        self, from_person_id: str, to_person_id: str, max_hops: int = 3
    ) -> List[Dict[str, Any]]:
        """
        Find shortest paths up to max_hops (<= 3) using Breadth-First Search (BFS).
        Returns list of path details with evidence and relationship types.
        """
        if from_person_id == to_person_id:
            return []

        max_hops = min(max_hops, 3)

        # BFS queue elements: (current_person_id, [path_of_person_ids], [path_of_connections])
        queue: List[Tuple[str, List[str], List[Connection]]] = [
            (from_person_id, [from_person_id], [])
        ]
        found_paths = []

        while queue:
            curr_id, path, conns = queue.pop(0)

            if len(conns) >= max_hops:
                continue

            # Fetch outgoing/incoming connections for curr_id
            stmt = select(Connection).where(
                or_(
                    Connection.from_person_id == curr_id,
                    Connection.to_person_id == curr_id,
                )
            )
            result = await self.db.execute(stmt)
            neighbors = result.scalars().all()

            for conn in neighbors:
                next_id = conn.to_person_id if conn.from_person_id == curr_id else conn.from_person_id

                if next_id in path:
                    # Prevent cycles
                    continue

                new_path = path + [next_id]
                new_conns = conns + [conn]

                if next_id == to_person_id:
                    # Found a valid path
                    rel_types = [c.connection_type for c in new_conns]
                    avg_conf = sum(c.confidence for c in new_conns) / len(new_conns)

                    all_evidence = []
                    for c in new_conns:
                        all_evidence.extend(c.evidence_items)

                    found_paths.append({
                        "path": new_path,
                        "path_length": len(new_conns),
                        "relationship_types": rel_types,
                        "confidence": round(avg_conf, 2),
                        "evidence": all_evidence,
                    })
                else:
                    queue.append((next_id, new_path, new_conns))

        return found_paths
