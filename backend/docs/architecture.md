# LINKLENS Backend Architecture

## Overview
LINKLENS is an evidence-first public information research, entity resolution, and social connection discovery platform designed for production use on free or near-zero cost infrastructure.

```
Flutter Client (Mobile / Web)
       ↓  (HTTPS / JWT / REST Envelope)
FastAPI Modular Monolith
       ↓
PostgreSQL / Supabase (with SQLite portable dev mode)
       ↓
Data Provenance & Audit Logging
       ↓
Providers Layer (Mock, GitHub, YouTube, Web, LinkedIn)
       ↓
Evidence Engine & Claims Verification
       ↓
Entity Resolution (Merge / Split / Conflict Detection)
       ↓
Multi-hop Graph (1-3 hops) / Timeline / Discovery / AI Grounding
```

## Architectural Principles

1. **Evidence-First**:
   - The AI is never the source of truth.
   - Facts must originate from publicly verifiable sources and traceable evidence records.
   - Evidence → AI Interpretation → Validated Structured Result.

2. **Near-Zero Cost Modular Monolith**:
   - Uses PostgreSQL (Supabase Free Tier) and standard Python asyncio for background tasks (`LocalJobQueue`).
   - Does not require Kubernetes, Kafka, Redis, Elasticsearch, or Neo4j for MVP.
   - Database-backed `api_cache`, `usage_counters`, and `search_documents`.

3. **Privacy & Ethical Boundaries**:
   - Strictly public and authorized data.
   - No facial recognition, biometric analysis, or clandestine scraping.
   - Full support for opt-out, correction, and removal requests via `PrivacyRequest`.

4. **Decoupled Internal Event Bus**:
   - Built around `EventBus` / `InProcessEventBus` for lifecycle events (`ResearchStarted`, `SourceChanged`, `ClaimConflictDetected`, etc.).
   - Can transition to a message broker later without breaking application logic.
