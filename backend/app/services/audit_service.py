"""Audit Logging Service.

Records security and administrative events while strictly sanitizing sensitive data.
"""

from typing import Any, Dict, Optional
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.audit import AuditLog
from app.utils.hashing import compute_sha256

SENSITIVE_KEYS = {"password", "token", "access_token", "refresh_token", "api_key", "secret", "authorization"}


def _sanitize_metadata(data: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    if not data:
        return {}
    sanitized = {}
    for k, v in data.items():
        if any(sens in k.lower() for sens in SENSITIVE_KEYS):
            sanitized[k] = "[REDACTED]"
        elif isinstance(v, dict):
            sanitized[k] = _sanitize_metadata(v)
        else:
            sanitized[k] = v
    return sanitized


class AuditService:
    @staticmethod
    async def log_action(
        db: AsyncSession,
        action: str,
        user_id: Optional[str] = None,
        resource_type: Optional[str] = None,
        resource_id: Optional[str] = None,
        request_id: Optional[str] = None,
        ip_address: Optional[str] = None,
        user_agent: Optional[str] = None,
        metadata: Optional[Dict[str, Any]] = None,
    ) -> AuditLog:
        ip_hash = compute_sha256(ip_address) if ip_address else None
        cleaned_metadata = _sanitize_metadata(metadata)

        audit_entry = AuditLog(
            user_id=user_id,
            action=action.upper(),
            resource_type=resource_type,
            resource_id=resource_id,
            request_id=request_id,
            ip_hash=ip_hash,
            user_agent=user_agent[:512] if user_agent else None,
            metadata_json=cleaned_metadata,
        )
        db.add(audit_entry)
        await db.commit()
        return audit_entry
