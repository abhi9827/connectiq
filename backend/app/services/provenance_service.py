"""Data Provenance Tracking Service.

Tracks every data extraction and transformation operation with cryptographically
reproducible hashes and execution timestamps.
"""

from datetime import datetime, timezone
import json
from typing import Any, Optional
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.provenance import DataProcessingLog
from app.utils.hashing import compute_sha256


def _hash_payload(data: Any) -> Optional[str]:
    if data is None:
        return None
    if isinstance(data, (dict, list)):
        payload_str = json.dumps(data, sort_keys=True, default=str)
    else:
        payload_str = str(data)
    return compute_sha256(payload_str)


class ProvenanceService:
    @staticmethod
    async def start_operation(
        db: AsyncSession,
        operation: str,
        provider: str,
        source_id: Optional[str] = None,
        input_payload: Any = None,
        processing_version: str = "v1",
    ) -> DataProcessingLog:
        input_hash = _hash_payload(input_payload)
        log = DataProcessingLog(
            source_id=source_id,
            provider=provider,
            operation=operation,
            input_hash=input_hash,
            processing_version=processing_version,
            status="started",
            started_at=datetime.now(timezone.utc),
        )
        db.add(log)
        await db.commit()
        await db.refresh(log)
        return log

    @staticmethod
    async def complete_operation(
        db: AsyncSession,
        log_id: str,
        output_payload: Any = None,
    ) -> Optional[DataProcessingLog]:
        result = await db.execute(select(DataProcessingLog).where(DataProcessingLog.id == log_id))
        log = result.scalars().first()
        if not log:
            return None

        log.output_hash = _hash_payload(output_payload)
        log.status = "completed"
        log.completed_at = datetime.now(timezone.utc)
        await db.commit()
        return log

    @staticmethod
    async def fail_operation(
        db: AsyncSession,
        log_id: str,
        error_message: str,
    ) -> Optional[DataProcessingLog]:
        result = await db.execute(select(DataProcessingLog).where(DataProcessingLog.id == log_id))
        log = result.scalars().first()
        if not log:
            return None

        log.status = "failed"
        log.error_message = error_message[:1024]
        log.completed_at = datetime.now(timezone.utc)
        await db.commit()
        return log
