"""Custom exceptions and standard error response format for LinkLens."""

from typing import Any, Dict, Optional
from fastapi import status


class LinkLensException(Exception):
    """Base exception for all LinkLens errors."""

    def __init__(
        self,
        code: str,
        message: str,
        status_code: int = status.HTTP_400_BAD_REQUEST,
        details: Optional[Dict[str, Any]] = None,
    ):
        super().__init__(message)
        self.code = code
        self.message = message
        self.status_code = status_code
        self.details = details or {}


class EntityNotFoundException(LinkLensException):
    def __init__(self, entity_name: str, entity_id: Any):
        super().__init__(
            code=f"{entity_name.upper()}_NOT_FOUND",
            message=f"{entity_name} with identifier '{entity_id}' was not found.",
            status_code=status.HTTP_404_NOT_FOUND,
            details={"entity": entity_name, "id": str(entity_id)},
        )


class ValidationException(LinkLensException):
    def __init__(self, message: str, details: Optional[Dict[str, Any]] = None):
        super().__init__(
            code="VALIDATION_ERROR",
            message=message,
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            details=details,
        )


class ConflictException(LinkLensException):
    def __init__(self, message: str, details: Optional[Dict[str, Any]] = None):
        super().__init__(
            code="RESOURCE_CONFLICT",
            message=message,
            status_code=status.HTTP_409_CONFLICT,
            details=details,
        )


class UnauthorizedException(LinkLensException):
    def __init__(self, message: str = "Authentication credentials were not provided or are invalid."):
        super().__init__(
            code="UNAUTHORIZED",
            message=message,
            status_code=status.HTTP_401_UNAUTHORIZED,
        )


class ForbiddenException(LinkLensException):
    def __init__(self, message: str = "You do not have permission to perform this action."):
        super().__init__(
            code="FORBIDDEN",
            message=message,
            status_code=status.HTTP_403_FORBIDDEN,
        )


class ProviderUnavailableException(LinkLensException):
    def __init__(self, provider: str, reason: str = "Provider is currently unavailable or missing credentials."):
        super().__init__(
            code="PROVIDER_UNAVAILABLE",
            message=f"Provider '{provider}' unavailable: {reason}",
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            details={"provider": provider, "reason": reason},
        )


class RateLimitExceededException(LinkLensException):
    def __init__(self, limit_type: str, limit: int, retry_after_seconds: int = 60):
        super().__init__(
            code="RATE_LIMIT_EXCEEDED",
            message=f"Rate limit exceeded for {limit_type}. Allowed: {limit}. Please retry in {retry_after_seconds}s.",
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            details={"limit_type": limit_type, "limit": limit, "retry_after_seconds": retry_after_seconds},
        )


class PrivacyViolationException(LinkLensException):
    def __init__(self, message: str):
        super().__init__(
            code="PRIVACY_RESTRICTION",
            message=f"Privacy rule enforced: {message}",
            status_code=status.HTTP_400_BAD_REQUEST,
        )
