# External Data Providers & Adapters

## Supported Providers
LINKLENS interfaces with external platforms exclusively through normalized provider adapters:

1. **Mock Provider (`MockProvider`)**:
   - Zero-cost, completely offline mock mode for development, demo, and continuous integration.
   - Generates realistic, fully consistent fictional public profiles, repositories, and videos.

2. **GitHub Provider (`GitHubProvider`)**:
   - Public API adapter querying users, repositories, stars, and organization memberships.
   - Enforces read-only public endpoints with quota reservation and caching.

3. **YouTube Provider (`YouTubeProvider`)**:
   - Public API adapter querying channels, video titles, descriptions, and playlists.
   - Extracts educational talks, podcasts, and media appearances.

4. **Public Web Provider (`WebProvider`)**:
   - Public HTML parser for verified company team pages, blogs, and conference speaker directories.
   - Protected with SSRF filters blocking loopbacks, private subnets, and cloud metadata IPs.

## Provider Resilience & Health
- Providers are decoupled through `BaseProvider` and `ProviderRegistry`.
- Health status is monitored at `/api/v1/health/providers`.
- Statuses: `healthy`, `degraded`, `unavailable`, `disabled`.
- A failure in one provider does not crash research pipeline execution.
