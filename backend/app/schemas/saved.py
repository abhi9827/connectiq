"""Saved items, Notifications, Reports, and Privacy schemas."""

from datetime import datetime
from typing import Any, Dict, List, Optional
from pydantic import BaseModel, ConfigDict, Field
from app.schemas.people import PersonRead
from app.schemas.evidence import SourceRead


class SavedPersonRead(BaseModel):
    id: str
    user_id: str
    person_id: str
    created_at: datetime
    person: Optional[PersonRead] = None

    model_config = ConfigDict(from_attributes=True)


class SavedSourceRead(BaseModel):
    id: str
    user_id: str
    source_id: str
    created_at: datetime
    source: Optional[SourceRead] = None

    model_config = ConfigDict(from_attributes=True)


class NotificationRead(BaseModel):
    id: str
    user_id: str
    notification_type: str
    title: str
    message: str
    is_read: bool
    data_json: Optional[Dict[str, Any]] = Field(default_factory=dict)
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class ReportCreate(BaseModel):
    target_type: str  # person, source, claim, connection
    target_id: str
    reason: str  # incorrect_information, incorrect_identity_match, outdated_information, privacy_concern, copyright_concern, wrong_source
    description: Optional[str] = None


class ReportRead(ReportCreate):
    id: str
    user_id: Optional[str] = None
    status: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class PrivacyPolicyRead(BaseModel):
    principles: List[str]
    allowed_data: List[str]
    prohibited_actions: List[str]
    opt_out_available: bool = True
    contact_email: str = "privacy@linklens.app"


class PrivacyRemovalRequest(BaseModel):
    target_type: str  # person, external_account, content
    target_identifier: str
    reason: str
    contact_email: str
