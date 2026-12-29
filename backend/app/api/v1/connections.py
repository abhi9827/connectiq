"""Connection and Graph endpoints."""

from typing import List
from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.repositories.connections import PostgresGraphRepository
from app.services.graph_service import GraphService
from app.schemas.common import APIResponse
from app.schemas.connections import ConnectionRead, GraphData, GraphPathResponse

router = APIRouter(prefix="/people", tags=["Connections & Graph"])


@router.get("/{person_id}/connections", response_model=APIResponse[List[ConnectionRead]])
async def get_person_connections(
    person_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Retrieve 1-hop public connections for a person."""
    repo = PostgresGraphRepository(db)
    conns = await repo.get_connections_for_person(person_id)
    return APIResponse(data=[ConnectionRead.model_validate(c) for c in conns])


@router.get("/{person_id}/graph", response_model=APIResponse[GraphData])
async def get_connection_graph(
    person_id: str,
    hops: int = Query(2, ge=1, le=3, description="Graph traversal depth (1 to 3)"),
    db: AsyncSession = Depends(get_db),
):
    """Traverse graph outward up to 3 hops with cycle avoidance."""
    service = GraphService(db)
    graph = await service.get_graph(person_id, hops=hops)
    return APIResponse(data=graph)


@router.get("/{person_id}/paths/{target_id}", response_model=APIResponse[GraphPathResponse])
async def find_connection_paths(
    person_id: str,
    target_id: str,
    max_hops: int = Query(3, ge=1, le=3),
    db: AsyncSession = Depends(get_db),
):
    """Find evidence-backed multi-hop connection paths between two individuals."""
    service = GraphService(db)
    paths = await service.find_paths(person_id, target_id, max_hops=max_hops)
    return APIResponse(data=paths)
