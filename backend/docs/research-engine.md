# Background Research Engine

## Workflow Lifecycle

1. **Job Enqueue (`POST /api/v1/research`)**:
   - Quota check via `UsageBudgetService`.
   - Creates `ResearchProject` with status `queued`.
   - Spawns background task via `LocalJobQueue`.
   - Returns project metadata and HTTP `202 Accepted` immediately.

2. **Pipeline Steps**:
   - `discovering` (15%): Multi-provider discovery query across selected platforms.
   - `fetching` (35%): Retrieves public records and raw documents.
   - `normalizing` (50%): Cross-platform schema mapping and hashing.
   - `resolving` (65%): Candidate matching based on explicit signals (cross-platform links, bio similarity, username match).
   - `extracting` & `verifying` (80%): Creating evidence records and claims.
   - `building_graph` (90%): Linking graph nodes, edges, and computing point-in-time `ResearchSnapshot`.
   - `completed` (100%): Triggers `ResearchCompleted` event and notifies user.

3. **Job Cancellation (`POST /api/v1/research/{id}/cancel`)**:
   - Workers periodically verify `cancel_requested`.
   - Exits gracefully within milliseconds and updates status to `cancelled`.

4. **Change Detection & Research Diff (`GET /api/v1/research/{id}/diff`)**:
   - Compares current snapshot vs previous snapshot.
   - Outputs: `new_claims`, `removed_claims`, `changed_claims`, `new_sources`, `new_connections`.
