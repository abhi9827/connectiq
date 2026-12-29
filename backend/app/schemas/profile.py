from typing import List, Optional, Any, Union
from pydantic import BaseModel, HttpUrl, Field
from datetime import datetime
import uuid

class EntityStatistics(BaseModel):
    followers: Optional[int] = None
    following: Optional[int] = None
    posts_count: Optional[int] = None

class OrganizationSchema(BaseModel):
    name: str
    role: Optional[str] = None
    start_date: Optional[str] = None
    end_date: Optional[str] = None
    is_current: bool = False
    confidence: float = 1.0
    source: Optional[str] = None

class EducationSchema(BaseModel):
    institution: str
    degree: Optional[str] = None
    field_of_study: Optional[str] = None
    graduation_year: Optional[str] = None
    confidence: float = 1.0
    source: Optional[str] = None

class NormalizedProfile(BaseModel):
    platform: str
    platform_id: Optional[str] = None
    username: Optional[str] = None
    display_name: Optional[str] = None
    bio: Optional[str] = None
    profile_url: Union[HttpUrl, str]
    avatar_url: Optional[Union[HttpUrl, str]] = None
    website: Optional[str] = None
    location: Optional[str] = None
    
    organizations: List[OrganizationSchema] = Field(default_factory=list)
    education: List[EducationSchema] = Field(default_factory=list)
    
    statistics: EntityStatistics = Field(default_factory=EntityStatistics)
    
    source: str
    data_quality: str = "medium"
    collected_at: datetime = Field(default_factory=datetime.utcnow)

class PublicPost(BaseModel):
    post_url: Union[HttpUrl, str]
    content: Optional[str] = None
    published_at: Optional[datetime] = None
    likes_count: int = 0
    comments_count: int = 0

class PublicContent(BaseModel):
    posts: List[PublicPost] = Field(default_factory=list)

class RelationshipSignal(BaseModel):
    type: str
    organization: Optional[str] = None
    location: Optional[str] = None
    confidence: str # "confirmed", "strong_signal", "possible", "unknown"
    evidence: List[str] = Field(default_factory=list)

class AnalysisResult(BaseModel):
    summary: str
    relationship_signals: List[RelationshipSignal] = Field(default_factory=list)
    uncertainties: List[str] = Field(default_factory=list)

class AnalyzeProfileRequest(BaseModel):
    url_or_handle: str
    platform: Optional[str] = "generic"

class AnalyzeConnectionsRequest(BaseModel):
    profile_a: str
    profile_b: str
    platform_a: Optional[str] = "generic"
    platform_b: Optional[str] = "generic"

class AnalysisJobResponse(BaseModel):
    job_id: str
    status: str # queued, processing, completed, failed
    progress: int = 0 # 0..100
    current_step: str = "Initializing analysis"
    profile_a: Optional[NormalizedProfile] = None
    profile_b: Optional[NormalizedProfile] = None
    result: Optional[AnalysisResult] = None
    error: Optional[str] = None

