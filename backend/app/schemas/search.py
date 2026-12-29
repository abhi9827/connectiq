"""Universal Search Pydantic schemas."""

from typing import Any, Dict, List, Optional
from pydantic import BaseModel, Field


class SearchResultItem(BaseModel):
    id: str
    type: str  # person, organization, place, topic, content
    title: str
    subtitle: Optional[str] = None
    avatar_url: Optional[str] = None
    url: Optional[str] = None
    relevance_score: float = 1.0
    confidence: float = 0.90
    metadata: Optional[Dict[str, Any]] = Field(default_factory=dict)


class SearchResponse(BaseModel):
    query: str
    total_results: int
    results: List[SearchResultItem] = Field(default_factory=list)
