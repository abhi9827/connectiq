"""Evidence-grounded AI inference endpoints."""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import get_db
from app.services.ai_service import AIService
from app.schemas.common import APIResponse
from app.schemas.ai import (
    AskRequest,
    AskResponse,
    ExplainRequest,
    ExplainResponse,
    SummarizeRequest,
    SummarizeResponse,
)

router = APIRouter(prefix="/ai", tags=["AI & Verification"])


@router.post("/ask", response_model=APIResponse[AskResponse])
async def ask_linklens(
    req: AskRequest,
    db: AsyncSession = Depends(get_db),
):
    """
    Ask a question about a person.
    AI answers strictly using verified database evidence and returns source citations.
    Never invents or speculates.
    """
    service = AIService(db)
    res = await service.ask_linklens(req)
    return APIResponse(data=res)


@router.post("/explain", response_model=APIResponse[ExplainResponse])
async def explain_claim(
    req: ExplainRequest,
    db: AsyncSession = Depends(get_db),
):
    """
    Explain why a specific claim exists in LinkLens.
    Returns supporting and any conflicting evidence.
    """
    service = AIService(db)
    res = await service.explain_claim(req)
    return APIResponse(data=res)


@router.post("/summarize", response_model=APIResponse[SummarizeResponse])
async def summarize_person(
    req: SummarizeRequest,
    db: AsyncSession = Depends(get_db),
):
    """Generate a factual, evidence-cited summary of a public person."""
    service = AIService(db)
    res = await service.summarize_person(req)
    return APIResponse(data=res)
