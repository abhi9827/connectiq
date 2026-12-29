"""People and Organization Repository."""

from typing import List, Optional
from sqlalchemy import func, select, or_
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.person import Person, ExternalAccount
from app.models.organization import Organization
from app.models.topic import Topic


class PeopleRepository:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_by_id(self, person_id: str) -> Optional[Person]:
        stmt = select(Person).where(Person.id == person_id)
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def get_by_username(self, username: str) -> Optional[Person]:
        stmt = select(Person).where(Person.username == username)
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def get_by_canonical_name(self, name: str) -> Optional[Person]:
        stmt = select(Person).where(func.lower(Person.canonical_name) == func.lower(name))
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    async def search(self, query: str, limit: int = 20, offset: int = 0) -> List[Person]:
        pattern = f"%{query}%"
        stmt = (
            select(Person)
            .where(
                or_(
                    Person.canonical_name.ilike(pattern),
                    Person.display_name.ilike(pattern),
                    Person.username.ilike(pattern),
                    Person.occupation.ilike(pattern),
                    Person.bio.ilike(pattern),
                )
            )
            .limit(limit)
            .offset(offset)
        )
        result = await self.db.execute(stmt)
        return list(result.scalars().all())

    async def list_all(self, limit: int = 20, offset: int = 0) -> List[Person]:
        stmt = select(Person).order_by(Person.canonical_name).limit(limit).offset(offset)
        result = await self.db.execute(stmt)
        return list(result.scalars().all())

    async def count(self) -> int:
        stmt = select(func.count(Person.id))
        result = await self.db.execute(stmt)
        return result.scalar_one()

    async def create(self, person: Person) -> Person:
        self.db.add(person)
        await self.db.flush()
        return person

    async def update(self, person: Person) -> Person:
        await self.db.flush()
        return person

    async def add_external_account(self, account: ExternalAccount) -> ExternalAccount:
        self.db.add(account)
        await self.db.flush()
        return account

    async def get_external_account_by_provider(
        self, provider: str, username: str
    ) -> Optional[ExternalAccount]:
        stmt = select(ExternalAccount).where(
            ExternalAccount.provider == provider,
            func.lower(ExternalAccount.username) == func.lower(username),
        )
        result = await self.db.execute(stmt)
        return result.scalar_one_or_none()

    # Organization helpers
    async def get_or_create_organization(self, name: str, domain: Optional[str] = None) -> Organization:
        stmt = select(Organization).where(func.lower(Organization.name) == func.lower(name))
        result = await self.db.execute(stmt)
        org = result.scalar_one_or_none()
        if not org:
            org = Organization(name=name, domain=domain)
            self.db.add(org)
            await self.db.flush()
        return org

    # Topic helpers
    async def get_or_create_topic(self, name: str, category: Optional[str] = None) -> Topic:
        slug = name.lower().replace(" ", "-").replace("/", "-")
        stmt = select(Topic).where(Topic.slug == slug)
        result = await self.db.execute(stmt)
        topic = result.scalar_one_or_none()
        if not topic:
            topic = Topic(name=name, slug=slug, category=category)
            self.db.add(topic)
            await self.db.flush()
        return topic
