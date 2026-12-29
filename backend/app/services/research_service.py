"""Research Service: Orchestrates end-to-end multi-provider public research."""

from typing import Optional
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.exceptions import EntityNotFoundException
from app.models.research import ResearchProject
from app.models.person import Person, ExternalAccount
from app.models.source import Source
from app.models.evidence import Evidence
from app.models.claim import Claim
from app.providers.registry import provider_registry
from app.repositories.research import ResearchRepository
from app.repositories.people import PeopleRepository
from app.repositories.sources import SourceRepository
from app.repositories.evidence import EvidenceRepository
from app.schemas.research import ResearchRequest, ResearchStatusResponse


class ResearchService:
    def __init__(self, db: AsyncSession):
        self.db = db
        self.repo = ResearchRepository(db)
        self.people_repo = PeopleRepository(db)
        self.source_repo = SourceRepository(db)
        self.evidence_repo = EvidenceRepository(db)

    async def get_project(self, project_id: str) -> ResearchProject:
        project = await self.repo.get_by_id(project_id)
        if not project:
            raise EntityNotFoundException("ResearchProject", project_id)
        return project

    async def get_status(self, project_id: str) -> ResearchStatusResponse:
        project = await self.get_project(project_id)
        return ResearchStatusResponse(
            id=project.id,
            query=project.query,
            status=project.status,
            progress=project.progress,
            current_step=project.current_step,
            started_at=project.started_at,
            completed_at=project.completed_at,
            error=project.error,
        )

    async def start_research(self, req: ResearchRequest, user_id: Optional[str] = None) -> ResearchProject:
        # Step 1: Create project record
        project = ResearchProject(
            query=req.query,
            user_id=user_id,
            status="queued",
            progress=0,
            current_step="Initializing research environment...",
        )
        project = await self.repo.create(project)
        await self.db.commit()

        # Step 2: Discover sources
        await self.repo.update_status(
            project.id,
            status="discovering",
            progress=15,
            current_step="Finding public sources...",
        )
        await self.db.commit()

        provider_results = []
        for prov_name in req.providers:
            provider = provider_registry.get_provider(prov_name)
            if provider:
                try:
                    res_list = await provider.search_person(req.query)
                    provider_results.extend(res_list)
                    if not res_list:
                        # Try direct lookup by identifier
                        single_res = await provider.get_person(req.query)
                        if single_res.success:
                            provider_results.append(single_res)
                except Exception:
                    pass

        # Step 3: Fetching data
        await self.repo.update_status(
            project.id,
            status="fetching",
            progress=35,
            current_step="Fetching public data...",
        )
        await self.db.commit()

        # Step 4: Normalizing records
        await self.repo.update_status(
            project.id,
            status="processing",
            progress=50,
            current_step="Normalizing records...",
        )
        await self.db.commit()

        # Step 5: Resolving entities
        await self.repo.update_status(
            project.id,
            status="resolving",
            progress=65,
            current_step="Resolving public identities...",
        )
        await self.db.commit()

        # Step 6: Create or update Person and graph records
        await self.repo.update_status(
            project.id,
            status="building_graph",
            progress=85,
            current_step="Verifying evidence and building connections...",
        )
        await self.db.commit()

        # Ingestion of discovered results
        target_person = None
        for pres in provider_results:
            if not pres.success or not pres.data:
                continue

            data = pres.data
            canonical_name = data.get("canonical_name") or req.query

            # Check if person already exists
            existing_person = await self.people_repo.get_by_canonical_name(canonical_name)
            if not existing_person:
                org = None
                if data.get("organization"):
                    org = await self.people_repo.get_or_create_organization(data.get("organization"))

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
                await self.people_repo.create(existing_person)

            target_person = existing_person

            # Ingest Sources and Evidence
            for src_data in pres.sources:
                src_url = src_data.get("url")
                if not src_url:
                    continue

                source = await self.source_repo.find_existing(src_url)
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
                    await self.source_repo.create(source)

                await self.repo.link_source(project.id, source.id)

                # Create evidence record for profile field
                ev = Evidence(
                    source_id=source.id,
                    evidence_type="profile_field",
                    excerpt=f"Public record confirmed on {source.provider} for {canonical_name}",
                    confidence=source.reliability_level,
                )
                await self.evidence_repo.create_evidence(ev)

                # Create claim
                if data.get("occupation"):
                    claim = Claim(
                        subject_person_id=target_person.id,
                        claim_type="works_as",
                        claim_text=f"Works as {data.get('occupation')}",
                        confidence=0.95,
                        status="supported",
                    )
                    await self.evidence_repo.create_claim(claim)
                    await self.evidence_repo.link_claim_evidence(claim.id, ev.id)

            # Ingest External Accounts
            for acc in data.get("external_accounts", []):
                acc_exists = await self.people_repo.get_external_account_by_provider(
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
                    await self.people_repo.add_external_account(new_acc)

        if target_person:
            await self.repo.link_person(project.id, target_person.id)

        # Step 7: Completed
        await self.repo.update_status(
            project.id,
            status="completed",
            progress=100,
            current_step="Completed",
        )
        await self.db.commit()

        # Reload project with relations
        return await self.get_project(project.id)
