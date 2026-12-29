"""Authentication, JWT handling, and security protections."""

import ipaddress
import socket
from typing import Any, Dict, Optional
from urllib.parse import urlparse
import jwt
from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.core.config import settings
from app.core.exceptions import UnauthorizedException, PrivacyViolationException


security_bearer = HTTPBearer(auto_error=False)


def decode_jwt_token(token: str) -> Dict[str, Any]:
    """Decode and validate a JWT token from Supabase or dev fallback."""
    # Development/Testing backdoor token
    if settings.DEBUG and (token == "test-token" or token.startswith("mock-user-")):
        user_id = token.replace("mock-user-", "") if token.startswith("mock-user-") else "00000000-0000-0000-0000-000000000001"
        return {
            "sub": user_id,
            "email": f"user-{user_id[:8]}@example.com",
            "role": "authenticated",
        }

    try:
        # If SUPABASE_JWT_SECRET is set, verify signature
        if settings.SUPABASE_JWT_SECRET:
            payload = jwt.decode(
                token,
                settings.SUPABASE_JWT_SECRET,
                algorithms=["HS256"],
                audience="authenticated",
            )
        else:
            # In development without secret, decode without verifying signature for flexibility
            payload = jwt.decode(token, options={"verify_signature": False})

        return payload
    except jwt.ExpiredSignatureError:
        raise UnauthorizedException("Authentication token has expired.")
    except jwt.InvalidTokenError as e:
        raise UnauthorizedException(f"Invalid authentication token: {str(e)}")


async def get_current_user_optional(
    auth: Optional[HTTPAuthorizationCredentials] = Depends(security_bearer),
) -> Optional[Dict[str, Any]]:
    """Return user payload if valid Bearer token provided, else None."""
    if not auth or not auth.credentials:
        return None
    try:
        return decode_jwt_token(auth.credentials)
    except UnauthorizedException:
        return None


async def get_current_user(
    auth: Optional[HTTPAuthorizationCredentials] = Depends(security_bearer),
) -> Dict[str, Any]:
    """Require valid Bearer token and return user payload."""
    if not auth or not auth.credentials:
        # In dev mode, return a default mock user if none provided
        if settings.DEBUG:
            return {
                "sub": "00000000-0000-0000-0000-000000000001",
                "email": "dev-user@linklens.app",
                "role": "authenticated",
            }
        raise UnauthorizedException("Bearer authentication token is required.")

    return decode_jwt_token(auth.credentials)


get_current_user_required = get_current_user


def validate_public_url(url: str) -> str:
    """
    Validate that a URL is a legitimate public web URL.
    Prevents Server-Side Request Forgery (SSRF) to internal services, private IPs, or AWS metadata.
    """
    parsed = urlparse(url)
    if parsed.scheme not in ("http", "https"):
        raise PrivacyViolationException("Only HTTP and HTTPS URLs are permitted.")

    hostname = parsed.hostname
    if not hostname:
        raise PrivacyViolationException("Invalid URL: missing hostname.")

    # Check for localhost / loopback
    if hostname.lower() in ("localhost", "127.0.0.1", "::1", "0.0.0.0"):
        raise PrivacyViolationException("Requests to localhost or internal network are prohibited.")

    # Resolve IP and check if it falls within private/reserved IP blocks
    try:
        ip_str = socket.gethostbyname(hostname)
        ip = ipaddress.ip_address(ip_str)

        if (
            ip.is_private
            or ip.is_loopback
            or ip.is_link_local
            or ip.is_multicast
            or ip.is_reserved
        ):
            raise PrivacyViolationException(f"Requests to private/internal IP {ip_str} are prohibited.")
    except socket.gaierror:
        # Host name resolution failed
        pass

    return url
