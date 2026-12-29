"""Cursor-based pagination schemas."""

import base64
from typing import Generic, List, Optional, TypeVar
from pydantic import BaseModel

T = TypeVar("T")


class CursorPage(BaseModel, Generic[T]):
    items: List[T]
    next_cursor: Optional[str] = None
    has_next: bool = False


def encode_cursor(val: str) -> str:
    return base64.b64encode(val.encode("utf-8")).decode("utf-8")


def decode_cursor(cursor: Optional[str]) -> Optional[str]:
    if not cursor:
        return None
    try:
        return base64.b64decode(cursor.encode("utf-8")).decode("utf-8")
    except Exception:
        return None
