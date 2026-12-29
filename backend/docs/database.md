# LINKLENS Database Schema & Data Models

## Relational Architecture
LINKLENS is backed by PostgreSQL (Supabase compatible) using SQLAlchemy 2.0 async and Alembic migrations.

### Core Entity Tables
- `people`: Canonical entities with display name, bio, occupation, organization link, merge status (`is_merged`, `merged_into_id`), and soft delete (`deleted_at`).
- `organizations`: Verified companies, universities, laboratories.
- `places`: Geographic locations and innovation hubs.
- `topics`: Hierarchical interest topics and tech domains.
- `external_accounts`: Connected public accounts (GitHub, YouTube, Web) with `identity_confidence` and signal traces.

### Evidence & Provenance
- `sources`: Public web links, platform profiles, video pages with content hashes, retrieval dates, and data retention windows (`first_seen_at`, `last_verified_at`, `expires_at`).
- `source_versions`: Historical snapshots tracking public text changes over time with cryptographic SHA-256 hashes.
- `evidence`: Specific excerpt citations from sources supporting claims.
- `claims`: Normalized assertions (`works_at`, `published`, etc.) with statuses (`supported`, `conflicting`, `expired`, `stale`).
- `claim_evidence`: Many-to-many junction binding claims directly to supporting evidence excerpts.
- `connections`: Graph edges linking people (1-hop, 2-hop, 3-hop) with strength and confidence metrics.
- `data_processing_logs`: Full data provenance for operations (`fetch`, `normalize`, `extract`, `resolve`, `claim_generation`, `ai_analysis`).

### Operations, Security & Auditing
- `audit_logs`: User actions (`LOGIN`, `PERSON_VIEWED`, `ENTITY_MERGED`, etc.) with hashed IPs and sanitized metadata.
- `usage_limits` & `usage_counters`: Configurable daily resource budgets (`searches`, `research`, `ai_questions`).
- `provider_usage`: External API quota monitoring.
- `entity_resolution_candidates` & `entity_resolution_signals`: Cross-platform identity candidates.
- `entity_merge_events`: Safe merges with pre-merge JSON snapshots for reversible splits.
- `search_documents`: Search index layer for full-text and trigram query acceleration.
- `media_assets`: Media assets with source references and moderation status.
- `feature_flags`: Dynamic feature switches.
- `privacy_requests`: Triage for user correction and removal workflows.
- `compatibility_profiles`: Explicit opt-in preferences.
- `api_cache`: Zero-infrastructure cached public API responses.
