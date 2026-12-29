"""Research Project and Workspace Pydantic schemas."""

from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, ConfigDict, Field
from app.schemas.people import PersonRead
from app.schemas.evidence import SourceRead


class ResearchRequest(BaseModel):
    query: str
    providers: List[str] = Field(default_factory=lambda: ["github", "youtube", "web"])


class ResearchStatusResponse(BaseModel):
    id: str
    query: str
    status: str  # queued, discovering, fetching, processing, resolving, building_graph, completed, failed
    progress: int  # 0..100
    current_step: str
    started_at: datetime
    completed_at: Optional[datetime] = None
    error: Optional[str] = None


class ResearchProjectRead(ResearchStatusResponse):
    user_id: Optional[str] = None
    name: Optional[str] = None
    description: Optional[str] = None
    people: List[PersonRead] = Field(default_factory=list)
    sources: List[SourceRead] = Field(default_factory=list)

    model_config = ConfigDict(from_attributes=True)


class WorkspaceCreate(BaseModel):
    name: str
    description: Optional[str] = None
    query: Optional[str] = ""


class WorkspaceUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
