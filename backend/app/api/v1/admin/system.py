"""Admin System Health, Audit Logs, and Maintenance endpoints."""

from typing import Any, Dict, List
from fastapi import APIRouter, Depends, Query
from sqlalchemy import func, select, desc
from sqlalchemy.ext.asyncio import AsyncSession
from app.api.v1.admin.security import require_admin
from app.core.database import get_db
from app.models.audit import AuditLog
from app.models.person import Person
from app.models.organization import Organization
from app.models.source import Source
from app.models.claim import Claim
from app.models.connection import Connection
from app.schemas.common import APIResponse
from app.services.health_service import HealthService
from app.services.search_index_service import SearchIndexService

router = APIRouter(prefix="/system", tags=["Admin - System"])


@router.get("/health", response_model=APIResponse[Dict[str, str]])
async def get_system_health(
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Detailed health check for all subsystems."""
    health = await HealthService.get_system_health(db)
    return APIResponse(data=health)


@router.get("/stats", response_model=APIResponse[Dict[str, int]])
async def get_system_stats(
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Counts across primary data models."""
    people_count = (await db.execute(select(func.count(Person.id)))).scalar() or 0
    org_count = (await db.execute(select(func.count(Organization.id)))).scalar() or 0
    source_count = (await db.execute(select(func.count(Source.id)))).scalar() or 0
    claim_count = (await db.execute(select(func.count(Claim.id)))).scalar() or 0
    conn_count = (await db.execute(select(func.count(Connection.id)))).scalar() or 0
    audit_count = (await db.execute(select(func.count(AuditLog.id)))).scalar() or 0

    return APIResponse(
        data={
            "people": people_count,
            "organizations": org_count,
            "sources": source_count,
            "claims": claim_count,
            "connections": conn_count,
            "audit_logs": audit_count,
        }
    )


@router.get("/audit-logs", response_model=APIResponse[List[Dict[str, Any]]])
async def list_audit_logs(
    action: str | None = None,
    limit: int = Query(50, ge=1, le=100),
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Inspect privacy-sanitized security and administrative audit logs."""
    stmt = select(AuditLog).order_by(desc(AuditLog.created_at))
    if action:
        stmt = stmt.where(AuditLog.action == action.upper())
    stmt = stmt.limit(limit)

    res = await db.execute(stmt)
    logs = res.scalars().all()
    results = [
        {
            "id": entry.id,
            "user_id": entry.user_id,
            "action": entry.action,
            "resource_type": entry.resource_type,
            "resource_id": entry.resource_id,
            "request_id": entry.request_id,
            "ip_hash": entry.ip_hash,
            "user_agent": entry.user_agent,
            "metadata": entry.metadata_json,
            "created_at": entry.created_at.isoformat(),
        }
        for entry in logs
    ]
    return APIResponse(data=results)


@router.post("/rebuild-index", response_model=APIResponse[Dict[str, Any]])
async def rebuild_search_index(
    admin: Dict[str, Any] = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
):
    """Trigger manual re-indexing of all entities into the search document repository."""
    count = await SearchIndexService.rebuild_index(db)
    return APIResponse(data={"indexed_documents": count, "status": "completed"})
