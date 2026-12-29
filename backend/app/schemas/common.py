"""Common response envelopes, metadata, and pagination schemas."""

from datetime import datetime, timezone
from typing import Generic, List, Optional, TypeVar
import uuid
from pydantic import BaseModel, Field


def generate_request_id() -> str:
    return str(uuid.uuid4())


def current_iso_timestamp() -> str:
    return datetime.now(timezone.utc).isoformat()


T = TypeVar("T")


class ResponseMeta(BaseModel):
    request_id: str = Field(default_factory=generate_request_id)
    timestamp: str = Field(default_factory=current_iso_timestamp)


class APIResponse(BaseModel, Generic[T]):
    data: T
    meta: ResponseMeta = Field(default_factory=ResponseMeta)


class ErrorDetail(BaseModel):
    code: str
    message: str
    details: Optional[dict] = Field(default_factory=dict)


class ErrorResponse(BaseModel):
    error: ErrorDetail
    meta: ResponseMeta = Field(default_factory=ResponseMeta)


class PaginatedResponse(BaseModel, Generic[T]):
    items: List[T]
    page: int
    page_size: int
    total: int
    has_next: bool
    meta: ResponseMeta = Field(default_factory=ResponseMeta)
