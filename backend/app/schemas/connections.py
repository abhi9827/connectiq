"""Connection and Graph Pydantic schemas."""

from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, ConfigDict, Field
from app.schemas.evidence import EvidenceRead


class ConnectionBase(BaseModel):
    from_person_id: str
    to_person_id: str
    connection_type: str  # works_at_same_company, studied_at_same_institution, same_public_event, same_public_organization, public_collaboration, public_content_interaction, shared_public_interest, shared_public_source, explicit_public_association, same_public_community
    strength: float = 1.0
    confidence: float = 0.90
    is_public: bool = True


class ConnectionCreate(ConnectionBase):
    evidence_ids: List[str] = Field(default_factory=list)


class ConnectionRead(ConnectionBase):
    id: str
    created_at: datetime
    updated_at: datetime
    evidence_items: List[EvidenceRead] = Field(default_factory=list)

    model_config = ConfigDict(from_attributes=True)


class GraphNode(BaseModel):
    id: str
    label: str
    canonical_name: str
    avatar_url: Optional[str] = None
    occupation: Optional[str] = None
    hop: int = 0


class GraphEdge(BaseModel):
    id: str
    source: str
    target: str
    connection_type: str
    strength: float
    confidence: float
    evidence_count: int = 0


class GraphData(BaseModel):
    root_id: str
    hops: int
    nodes: List[GraphNode] = Field(default_factory=list)
    edges: List[GraphEdge] = Field(default_factory=list)


class GraphPath(BaseModel):
    path: List[str]  # person IDs in order: [A, B, C]
    path_length: int  # number of hops
    relationship_types: List[str]
    confidence: float
    evidence: List[EvidenceRead] = Field(default_factory=list)


class GraphPathResponse(BaseModel):
    from_person_id: str
    to_person_id: str
    paths: List[GraphPath] = Field(default_factory=list)
