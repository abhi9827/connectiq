"""Repositories package exports."""

from app.repositories.people import PeopleRepository
from app.repositories.connections import GraphRepository, PostgresGraphRepository
from app.repositories.evidence import EvidenceRepository
from app.repositories.sources import SourceRepository
from app.repositories.research import ResearchRepository

__all__ = [
    "PeopleRepository",
    "GraphRepository",
    "PostgresGraphRepository",
    "EvidenceRepository",
    "SourceRepository",
    "ResearchRepository",
]
