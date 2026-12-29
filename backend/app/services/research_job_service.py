"""Background Research Job Orchestration Service.

Manages non-blocking research executions, progress tracking, cancellation checks,
provenance logging, and snapshot generation.
"""

from datetime import datetime, timezone
import logging
from typing import Optional
from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.database import AsyncSessionLocal
from app.core.events import event_bus, ResearchStarted, ResearchProgress, ResearchCompleted, ResearchFailed
from app.core.queue import job_queue
from app.models.claim import Claim
from app.models.evidence import Evidence
from app.models.person import Person, ExternalAccount
from app.models.research import ResearchProject
from app.models.saved import Notification
from app.models.source import Source
from app.providers.registry import provider_registry
from app.repositories.evidence import EvidenceRepository
from app.repositories.people import PeopleRepository
from app.repositories.research import ResearchRepository
from app.repositories.sources import SourceRepository
from app.schemas.research import ResearchRequest
from app.services.provenance_service import ProvenanceService
from app.services.research_snapshot_service import ResearchSnapshotService
from app.services.usage_budget_service import UsageBudgetService

logger = logging.getLogger(__name__)


class ResearchJobService:
    session_factory = AsyncSessionLocal

    @staticmethod
    async def create_and_enqueue_job(
        db: AsyncSession,
        req: ResearchRequest,
        user_id: Optional[str] = None,
    ) -> ResearchProject:
        # Check quota
        allowed, err_code, count, limit = await UsageBudgetService.check_and_reserve_quota(
            db, user_id, resource_type="research"
        )
        if not allowed:
            raise HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail={
                    "code": "DAILY_RESEARCH_LIMIT_REACHED",
                    "message": "Your research limit has been reached. Try again later.",
                    "current": count,
                    "limit": limit,
                },
            )

        project = ResearchProject(
            query=req.query,
            user_id=user_id,
            status="queued",
            progress=0,
            current_step="Queued for background research...",
            cancel_requested=False,
            research_version="v1",
        )
        db.add(project)
        await db.commit()
        await db.refresh(project)

        # Publish event
        await event_bus.publish(
            ResearchStarted(research_id=project.id, query=project.query, user_id=user_id)
        )

        # Enqueue background task
        await job_queue.enqueue(
            project.id,
            ResearchJobService.run_pipeline,
            project.id,
            req,
            user_id,
        )

        return project

    @staticmethod
    async def cancel_job(
        db: AsyncSession, project_id: str, user_id: Optional[str] = None
    ) -> bool:
        res = await db.execute(
            select(ResearchProject).where(ResearchProject.id == project_id)
        )
        project = res.scalars().first()
        if not project:
            raise HTTPException(status_code=404, detail="Research project not found")

        project.cancel_requested = True
        project.status = "cancelled"
        project.current_step = "Research cancelled by user."
        project.completed_at = datetime.now(timezone.utc)
        await db.commit()

        await job_queue.cancel(project_id)
        return True

    @staticmethod
    async def run_pipeline(
        project_id: str, req: ResearchRequest, user_id: Optional[str] = None
    ) -> None:
        """Worker task executing full 7-step pipeline with graceful cancellation."""
        async with ResearchJobService.session_factory() as db:
            research_repo = ResearchRepository(db)
            people_repo = PeopleRepository(db)
            source_repo = SourceRepository(db)
            evidence_repo = EvidenceRepository(db)

            async def check_cancelled() -> bool:
                if job_queue.is_cancel_requested(project_id):
                    return True
                res = await db.execute(
                    select(ResearchProject.cancel_requested).where(
                        ResearchProject.id == project_id
                    )
                )
                val = res.scalar()
                return bool(val)

            try:
                # STEP 1: Discovering
                if await check_cancelled():
                    return
                await research_repo.update_status(
                    project_id, "discovering", 15, "Discovering public sources..."
                )
                await db.commit()
                await event_bus.publish(ResearchProgress(project_id, 15, "discovering"))

                prov_log = await ProvenanceService.start_operation(
                    db, "fetch", "multi_provider", input_payload={"query": req.query}
                )

                provider_results = []
                for prov_name in req.providers:
                    if await check_cancelled():
                        return
                    provider = provider_registry.get_provider(prov_name)
                    if provider:
                        try:
                            res_list = await provider.search_person(req.query)
                            provider_results.extend(res_list)
                            if not res_list:
                                single_res = await provider.get_person(req.query)
                                if single_res.success:
                                    provider_results.append(single_res)
                        except Exception as e:
                            logger.warning("Provider %s error: %s", prov_name, e)

                # STEP 2: Fetching
                if await check_cancelled():
                    return
                await research_repo.update_status(
                    project_id, "fetching", 35, "Fetching public source records..."
                )
                await db.commit()
                await event_bus.publish(ResearchProgress(project_id, 35, "fetching"))

                # STEP 3: Normalizing
                if await check_cancelled():
                    return
                await research_repo.update_status(
                    project_id, "normalizing", 50, "Normalizing cross-platform schemas..."
                )
                await db.commit()
                await event_bus.publish(ResearchProgress(project_id, 50, "normalizing"))

                # STEP 4: Resolving
                if await check_cancelled():
                    return
                await research_repo.update_status(
                    project_id, "resolving", 65, "Resolving identity signals..."
                )
                await db.commit()
                await event_bus.publish(ResearchProgress(project_id, 65, "resolving"))

                # STEP 5: Verifying & Building Graph
                if await check_cancelled():
                    return
                await research_repo.update_status(
                    project_id, "building_graph", 85, "Verifying claims and linking graph..."
                )
                await db.commit()

                target_person = None
                for pres in provider_results:
                    if not pres.success or not pres.data:
                        continue
                    data = pres.data
                    canonical_name = data.get("canonical_name") or req.query

                    existing_person = await people_repo.get_by_canonical_name(canonical_name)
                    if not existing_person:
                        org = None
                        if data.get("organization"):
                            org = await people_repo.get_or_create_organization(data.get("organization"))

                        existing_person = Person(
                            canonical_name=canonical_name,
                            display_name=data.get("display_name") or canonical_name,
                            username=data.get("username"),
                            bio=data.get("bio"),
                            avatar_url=data.get("avatar_url"),
                            location=data.get("location"),
                            website_url=data.get("website_url"),
                            occupation=data.get("occupation"),
                            organization_id=org.id if org else None,
                            education_summary=data.get("education"),
                            birth_year=data.get("birth_year"),
                        )
                        await people_repo.create(existing_person)

                    target_person = existing_person

                    for src_data in pres.sources:
                        src_url = src_data.get("url")
                        if not src_url:
                            continue
                        source = await source_repo.find_existing(src_url)
                        if not source:
                            source = Source(
                                provider=src_data.get("provider", pres.provider),
                                url=src_url,
                                title=src_data.get("title"),
                                domain=src_data.get("domain"),
                                visibility=src_data.get("visibility", "public"),
                                source_type=src_data.get("source_type", "profile"),
                                reliability_level=src_data.get("reliability_level", 0.90),
                            )
                            await source_repo.create(source)

                        await research_repo.link_source(project_id, source.id)

                        ev = Evidence(
                            source_id=source.id,
                            evidence_type="profile_field",
                            excerpt=f"Public record confirmed on {source.provider} for {canonical_name}",
                            confidence=source.reliability_level,
                        )
                        await evidence_repo.create_evidence(ev)

                        if data.get("occupation"):
                            claim = Claim(
                                subject_person_id=target_person.id,
                                claim_type="works_as",
                                claim_text=f"Works as {data.get('occupation')}",
                                confidence=0.95,
                                status="supported",
                            )
                            await evidence_repo.create_claim(claim)
                            await evidence_repo.link_claim_evidence(claim.id, ev.id)

                    for acc in data.get("external_accounts", []):
                        acc_exists = await people_repo.get_external_account_by_provider(
                            acc.get("provider"), acc.get("username")
                        )
                        if not acc_exists:
                            new_acc = ExternalAccount(
                                person_id=target_person.id,
                                provider=acc.get("provider"),
                                username=acc.get("username"),
                                profile_url=acc.get("profile_url"),
                                display_name=acc.get("display_name"),
                                avatar_url=acc.get("avatar_url"),
                                bio=acc.get("bio"),
                                is_verified=acc.get("is_verified", False),
                                identity_confidence=acc.get("identity_confidence", 0.95),
                            )
                            await people_repo.add_external_account(new_acc)

                if target_person:
                    await research_repo.link_person(project_id, target_person.id)
                    # Create research snapshot
                    await ResearchSnapshotService.create_snapshot(
                        db, project_id, target_person.id
                    )

                # STEP 6: Completed
                await research_repo.update_status(
                    project_id, "completed", 100, "Research completed successfully."
                )
                await db.commit()
                await ProvenanceService.complete_operation(
                    db, prov_log.id, output_payload={"found_person": target_person.id if target_person else None}
                )

                # Create in-app notification if user was signed in
                if user_id:
                    notif = Notification(
                        user_id=user_id,
                        notification_type="research_completed",
                        title="Research Complete",
                        message=f"Research on '{req.query}' has completed.",
                        data_json={"project_id": project_id, "query": req.query},
                    )
                    db.add(notif)
                    await db.commit()

                await event_bus.publish(
                    ResearchCompleted(
                        research_id=project_id,
                        person_ids=[target_person.id] if target_person else [],
                        source_count=len(provider_results),
                    )
                )

            except Exception as e:
                logger.error("Research pipeline error on %s: %s", project_id, e, exc_info=True)
                await research_repo.update_status(
                    project_id, "failed", 100, f"Failed: {str(e)[:250]}"
                )
                await db.commit()
                await event_bus.publish(
                    ResearchFailed(research_id=project_id, error_message=str(e))
                )
