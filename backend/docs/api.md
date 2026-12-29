# LINKLENS API Specification (v1)

All endpoints return a standardized envelope:
```json
{
  "data": { ... },
  "meta": {
    "request_id": "9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d",
    "timestamp": "2026-09-27T16:00:00Z"
  }
}
```

## Primary Endpoints

### People & Graph
- `GET /api/v1/people`: Paginated list of people
- `GET /api/v1/people/{id}`: Detailed person dossier
- `GET /api/v1/people/{id}/graph?max_hops=1|2|3`: Multi-hop network graph
- `GET /api/v1/people/{id}/timeline`: Chronological career and event timeline
- `GET /api/v1/people/{id}/interests`: Weighted interest topics with evidence
- `GET /api/v1/people/{id}/claims`: Verified claims and conflict states

### Search & Discovery
- `GET /api/v1/search?q=query&limit=25`: Multi-entity universal search
- `GET /api/v1/discovery`: Explainable connection suggestions
- `GET /api/v1/compare/{id1}/{id2}`: Objective common ground comparison

### Research Jobs
- `POST /api/v1/research`: Enqueue background research job
- `GET /api/v1/research/{id}`: Fetch research project details
- `GET /api/v1/research/{id}/status`: Poll progress (0..100) and step
- `POST /api/v1/research/{id}/cancel`: Cancel active research job
- `GET /api/v1/research/{id}/diff`: Compare snapshot changes

### Health & Operations
- `GET /health`: Root system health check
- `GET /api/v1/health`: API, DB, Worker, Storage health
- `GET /api/v1/health/providers`: External provider statuses
- `GET /api/v1/flags`: Client feature flags

### Admin Endpoints (RBAC: Moderator / Admin)
- `GET /api/v1/admin/users`: List users and roles
- `PATCH /api/v1/admin/users/{id}/role`: Update user role
- `GET /api/v1/admin/research`: Inspect research jobs
- `GET /api/v1/admin/providers`: Inspect provider quotas and health
- `POST /api/v1/admin/providers/{provider}/toggle`: Toggle provider
- `GET /api/v1/admin/reports`: Review user reports
- `PATCH /api/v1/admin/reports/{id}`: Resolve report
- `GET /api/v1/admin/entities/candidates`: List resolution candidates
- `POST /api/v1/admin/entities/merge`: Perform safe merge
- `POST /api/v1/admin/entities/split/{event_id}`: Revert merge (split)
- `GET /api/v1/admin/system/stats`: Subsystem counts
- `GET /api/v1/admin/system/audit-logs`: Sanitized audit trails
- `POST /api/v1/admin/system/rebuild-index`: Trigger search index rebuild
