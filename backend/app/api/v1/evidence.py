"""Evidence endpoints."""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.services.evidence_service import EvidenceService
from app.schemas.common import APIResponse
from app.schemas.evidence import EvidenceRead

router = APIRouter(prefix="/evidence", tags=["Evidence"])


@router.get("/{evidence_id}", response_model=APIResponse[EvidenceRead])
async def get_evidence_details(
    evidence_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Retrieve raw excerpt and structured metadata for an evidence record."""
    service = EvidenceService(db)
    ev = await service.get_evidence(evidence_id)
    return APIResponse(data=ev)
