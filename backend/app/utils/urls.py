"""URL utilities and normalization."""

from urllib.parse import urlparse, urlunparse
from app.core.security import validate_public_url


def normalize_url(url: str) -> str:
    """
    Clean and normalize URL for canonical comparisons and deduplication:
    - Lowercase scheme and domain
    - Strip trailing slashes
    - Strip tracking parameters (utm_*, ref, etc.)
    """
    if not url:
        return ""

    url = url.strip()
    if not (url.startswith("http://") or url.startswith("https://")):
        url = "https://" + url

    # Validate against SSRF
    validate_public_url(url)

    parsed = urlparse(url)
    scheme = parsed.scheme.lower()
    netloc = parsed.netloc.lower()

    # Strip port 80/443 if default
    if netloc.endswith(":80") and scheme == "http":
        netloc = netloc[:-3]
    elif netloc.endswith(":443") and scheme == "https":
        netloc = netloc[:-4]

    path = parsed.path.rstrip("/")
    if not path:
        path = ""

    # Filter out marketing/tracking query parameters
    query_parts = []
    if parsed.query:
        params = parsed.query.split("&")
        for p in params:
            if not any(p.lower().startswith(prefix) for prefix in ("utm_", "ref", "fbclid", "gclid")):
                query_parts.append(p)
    query = "&".join(sorted(query_parts))

    return urlunparse((scheme, netloc, path, parsed.params, query, ""))


def extract_domain(url: str) -> str:
    """Extract domain from URL without www."""
    try:
        parsed = urlparse(url)
        domain = parsed.netloc.lower()
        if domain.startswith("www."):
            domain = domain[4:]
        return domain
    except Exception:
        return ""
