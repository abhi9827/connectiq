"""Graph Service: Subgraph extraction and multi-hop pathfinding."""

from sqlalchemy.ext.asyncio import AsyncSession
from app.repositories.connections import PostgresGraphRepository
from app.schemas.connections import GraphData, GraphNode, GraphEdge, GraphPath, GraphPathResponse


class GraphService:
    def __init__(self, db: AsyncSession):
        self.db = db
        self.repo = PostgresGraphRepository(db)

    async def get_graph(self, person_id: str, hops: int = 2) -> GraphData:
        data = await self.repo.traverse_subgraph(person_id, max_hops=hops)
        nodes = [GraphNode(**n) for n in data.get("nodes", [])]
        edges = [GraphEdge(**e) for e in data.get("edges", [])]
        return GraphData(
            root_id=data["root_id"],
            hops=data["hops"],
            nodes=nodes,
            edges=edges,
        )

    async def find_paths(self, from_person_id: str, to_person_id: str, max_hops: int = 3) -> GraphPathResponse:
        raw_paths = await self.repo.find_paths(from_person_id, to_person_id, max_hops=max_hops)
        paths = []
        for p in raw_paths:
            paths.append(
                GraphPath(
                    path=p["path"],
                    path_length=p["path_length"],
                    relationship_types=p["relationship_types"],
                    confidence=p["confidence"],
                    evidence=p["evidence"],
                )
            )
        return GraphPathResponse(
            from_person_id=from_person_id,
            to_person_id=to_person_id,
            paths=paths,
        )
