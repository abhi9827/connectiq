"""Source provenance endpoints."""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.services.evidence_service import EvidenceService
from app.schemas.common import APIResponse
from app.schemas.evidence import SourceRead

router = APIRouter(prefix="/sources", tags=["Sources"])


@router.get("/{source_id}", response_model=APIResponse[SourceRead])
async def get_source_details(
    source_id: str,
    db: AsyncSession = Depends(get_db),
):
    """Retrieve full provenance and metadata for a public source."""
    service = EvidenceService(db)
    source = await service.get_source(source_id)
    return APIResponse(data=source)
