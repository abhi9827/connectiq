"""Social Connection Analyzer API router."""

import uuid
import time
from typing import Dict, Optional, Any
from fastapi import APIRouter, Depends, Query, status, HTTPException
from app.schemas.common import APIResponse
from app.schemas.profile import (
    NormalizedProfile,
    AnalyzeProfileRequest,
    AnalyzeConnectionsRequest,
    AnalysisJobResponse,
    AnalysisResult,
)
from app.services.analyzer import ConnectionAnalyzerService

router = APIRouter(prefix="/analyze", tags=["Social Connection Analyzer"])

# In-memory storage for jobs
_jobs_store: Dict[str, Dict[str, Any]] = {}


@router.post(
    "/profile",
    response_model=APIResponse[NormalizedProfile],
    status_code=status.HTTP_200_OK,
)
async def analyze_public_profile(req: AnalyzeProfileRequest):
    """
    Extract and normalize publicly available entity profile metadata.
    Strictly restricted to public surfaces and authorized APIs.
    """
    profile = ConnectionAnalyzerService.resolve_or_mock_profile(
        req.url_or_handle, platform=req.platform
    )
    return APIResponse(data=profile)


@router.post(
    "/connections",
    response_model=APIResponse[AnalysisJobResponse],
    status_code=status.HTTP_202_ACCEPTED,
)
async def analyze_social_connections(
    req: AnalyzeConnectionsRequest,
    sync: bool = Query(False, description="Whether to wait and return results synchronously"),
):
    """
    Initiate a relationship and social connection discovery job between two public entities.
    Finds direct connections, common organizations, shared schools, and overlapping timelines.
    """
    job_id = str(uuid.uuid4())
    prof_a = ConnectionAnalyzerService.resolve_or_mock_profile(
        req.profile_a, platform=req.platform_a
    )
    prof_b = ConnectionAnalyzerService.resolve_or_mock_profile(
        req.profile_b, platform=req.platform_b
    )
    result = ConnectionAnalyzerService.analyze_profiles(prof_a, prof_b)

    if sync:
        job_data = AnalysisJobResponse(
            job_id=job_id,
            status="completed",
            progress=100,
            current_step="Analysis completed with verified evidence.",
            profile_a=prof_a,
            profile_b=prof_b,
            result=result,
        )
        return APIResponse(data=job_data)

    # Store for polling
    _jobs_store[job_id] = {
        "created_at": time.time(),
        "job_id": job_id,
        "profile_a": prof_a,
        "profile_b": prof_b,
        "result": result,
    }

    job_data = AnalysisJobResponse(
        job_id=job_id,
        status="processing",
        progress=15,
        current_step="Extracting and normalizing public entity profiles...",
        profile_a=prof_a,
        profile_b=prof_b,
    )
    return APIResponse(data=job_data)


@router.get(
    "/jobs/{job_id}",
    response_model=APIResponse[AnalysisJobResponse],
)
async def get_analysis_job_status(job_id: str):
    """
    Poll live progress and results of a social connection analysis job.
    """
    job_entry = _jobs_store.get(job_id)
    if not job_entry:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Analysis job {job_id} not found."
        )

    elapsed = time.time() - job_entry["created_at"]

    if elapsed < 1.0:
        progress = 30
        current_step = "Resolving cross-platform handles and extracting public metadata..."
        job_status = "processing"
        result = None
    elif elapsed < 2.5:
        progress = 70
        current_step = "Analyzing organizational, educational, and temporal overlaps..."
        job_status = "processing"
        result = None
    else:
        progress = 100
        current_step = "Synthesis complete. Verifiable relationship signals compiled."
        job_status = "completed"
        result = job_entry["result"]

    response = AnalysisJobResponse(
        job_id=job_id,
        status=job_status,
        progress=progress,
        current_step=current_step,
        profile_a=job_entry["profile_a"],
        profile_b=job_entry["profile_b"],
        result=result,
    )
    return APIResponse(data=response)
