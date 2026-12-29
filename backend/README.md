# LINKLENS Backend

> **"Explore the public connections, content, and context behind people and organizations."**

LINKLENS is a public-information research, entity resolution, and social connection discovery platform built around **evidence-first provenance**, **strict privacy principles**, and a **modular, low-cost architecture**.

---

## 1. Architectural Highlights

- **Near-Zero Infrastructure Cost**: Designed for PostgreSQL (Supabase Free Tier) and standard Python asyncio for background tasks (`LocalJobQueue`). Does not mandate Kubernetes, Kafka, Redis, Elasticsearch, or Neo4j.
- **Evidence-First Provenance**: Every claim is directly anchored to an evidence excerpt and verifiable public source:
  $$\text{Person} \rightarrow \text{Claim} \rightarrow \text{Evidence} \rightarrow \text{Source}$$
- **Data Provenance System**: Complete operation tracking in `data_processing_logs` (`fetch`, `normalize`, `extract`, `resolve`, `claim_generation`, `ai_analysis`).
- **Entity Resolution & Safe Merge/Split**: Automated signal matching (`entity_resolution_candidates`, `entity_resolution_signals`). Merge operations preserve pre-merge snapshots (`snapshot_before`) and can be reversed (`split`) with zero data loss.
- **Non-Blocking Background Research**: `ResearchJobService` powered by `LocalJobQueue` with live polling (0..100%), pipeline step reporting, and graceful cancellation (`POST /api/v1/research/{id}/cancel`).
- **Research Snapshots & Versioning**: Point-in-time result snapshots (`research_snapshots`) and differential change analysis (`GET /api/v1/research/{id}/diff`).
- **Usage Limits & Cost Control**: Configurable daily budgets (`usage_limits`, `usage_counters`) and provider quota tracking (`provider_usage`).
- **Zero Surveillance**: Strict prohibition against facial recognition, scraping private accounts, accessing hidden connections, tracking geolocation, or inferring sensitive traits.
- **Full Admin Control & Auditing**: Role-based access control (`user`, `moderator`, `admin`) with privacy-sanitized, IP-hashed audit logs (`audit_logs`).

---

## 2. Technology Stack

- **Language**: Python 3.12+ / 3.13
- **Framework**: FastAPI (Async ASGI)
- **Database**: Supabase PostgreSQL (with portable fallback to SQLite for local development & testing)
- **ORM**: SQLAlchemy 2.x Async (`AsyncSession`)
- **Validation**: Pydantic v2
- **Auth**: Supabase Auth / JWT Validation with RBAC
- **Migrations**: Alembic
- **HTTP**: HTTPX (async client with SSRF protection)
- **Testing**: Pytest & pytest-asyncio (100% passing test suite)
- **Linting**: Ruff (clean, zero lint errors)

---

## 3. Directory Layout

```
backend/
├── app/
│   ├── main.py                     # FastAPI entry point, middleware, lifecycle
│   ├── core/
│   │   ├── config.py               # Pydantic Settings (.env, defaults)
│   │   ├── database.py             # SQLAlchemy Async Engine & get_db
│   │   ├── events.py               # Internal EventBus (InProcessEventBus)
│   │   ├── exceptions.py           # Centralized exception hierarchy
│   │   ├── logging.py              # Structured JSON logging (sanitized)
│   │   ├── queue.py                # JobQueue & LocalJobQueue abstraction
│   │   ├── rate_limit.py           # In-memory sliding-window rate limiter
│   │   └── security.py             # JWT verification & SSRF validation
│   ├── api/
│   │   ├── router.py               # Master v1 router aggregator
│   │   └── v1/
│   │       ├── admin/              # Admin endpoints (users, research, reports, etc.)
│   │       ├── compatibility.py    # Opt-in compatibility profile endpoints
│   │       ├── flags.py            # Dynamic feature flags endpoint
│   │       ├── health.py           # Provider & system health checks
│   │       ├── media_assets.py     # Media assets and moderation
│   │       ├── privacy.py          # Privacy & removal requests
│   │       ├── research.py         # Async research jobs & cancellation
│   │       └── ...                 # People, graph, search, timeline, claims
│   ├── models/                     # Declarative SQLAlchemy models (30+ tables)
│   ├── schemas/                    # Pydantic v2 request/response schemas
│   ├── repositories/               # Data access layer & SearchRepository
│   ├── services/                   # Business logic, Merge/Split, Provenance, Budget
│   ├── providers/                  # Public data providers (Mock, GitHub, YouTube, Web)
│   ├── ai/                         # Grounded AI providers (MockAI, Ollama)
│   ├── workers/                    # Cleanup worker & maintenance tasks
│   └── utils/                      # URL normalization, SHA256 hashing, freshness
├── docs/                           # Comprehensive technical documentation
│   ├── architecture.md
│   ├── database.md
│   ├── providers.md
│   ├── evidence-model.md
│   ├── research-engine.md
│   ├── security.md
│   ├── api.md
│   └── flutter-integration.md
├── scripts/
│   └── seed.py                     # Fictional realistic seed generator
└── tests/                          # 24 unit & integration tests
```

---

## 4. Local Development Setup

### Prerequisites
- Python 3.12+ (or 3.13)
- Git

### Quickstart

```bash
# 1. Navigate to backend
cd backend

# 2. Activate virtual environment
source .venv/bin/activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Copy environment variables
cp .env.example .env

# 5. Run database migrations
alembic upgrade head

# 6. Seed fictional database
python scripts/seed.py

# 7. Start development server
uvicorn app.main:app --reload --port 8000
```

The API docs are available at `http://localhost:8000/docs`.

---


## 5. Docker Deployment

Run the complete backend containerized via Docker and Docker Compose:

```bash
# Build and run backend container
docker compose up --build -d

# Check container logs
docker compose logs -f backend

# Run migrations inside container
docker compose exec backend alembic upgrade head

# Run fictional seed generator
docker compose exec backend python scripts/seed.py
```

---

## 6. Supabase Setup & Production Database

LINKLENS connects directly to Supabase PostgreSQL using asyncpg:

1. Create a project in [Supabase](https://supabase.com).
2. Retrieve the Database URI from **Settings -> Database -> Connection string -> URI**.
3. Set in `.env`:
   ```env
   DATABASE_URL=postgresql+asyncpg://postgres.[YOUR-PROJECT]:[YOUR-PASSWORD]@aws-0-[REGION].pooler.supabase.com:6543/postgres
   ```
4. Run migrations:
   ```bash
   alembic upgrade head
   ```
5. Apply Row-Level Security (RLS) policies by pasting `supabase_rls.sql` into the Supabase SQL Editor:
   ```bash
   # Or via psql:
   psql "$DATABASE_URL" -f supabase_rls.sql
   ```

---

## 7. Providers & AI Configuration

### Provider Modes
- **Mock Mode (Default & Zero-Cost)**: Set `PROVIDER_MODE=mock`. Does not require external API keys. Generates realistic, fully consistent public profiles, repositories, and evidence.
- **Live Mode**: Set `PROVIDER_MODE=live` and supply provider credentials:
  - `GITHUB_TOKEN`: GitHub Personal Access Token (public read scopes only).
  - `YOUTUBE_API_KEY`: Google Cloud YouTube Data API v3 key.
  - Public web scraping uses safe, SSRF-protected HTTPX fetchers.

### AI Engine Modes
- **Mock AI (Default)**: Set `AI_PROVIDER=mock`. Generates structured, citation-grounded syntheses without calling external LLM APIs.
- **Ollama (Self-Hosted Zero-Cost)**:
  1. Install Ollama (`curl -fsSL https://ollama.com/install.sh | sh`).
  2. Pull model: `ollama run llama3.2:3b`.
  3. In `.env`, set:
     ```env
     AI_PROVIDER=ollama
     OLLAMA_BASE_URL=http://localhost:11434
     OLLAMA_MODEL=llama3.2:3b
     ```

---

## 8. Environment Variables Reference

| Variable | Default | Purpose |
|---|---|---|
| `APP_NAME` | `LINKLENS Backend` | Application title |
| `APP_ENV` | `development` | `development`, `testing`, or `production` |
| `DATABASE_URL` | `sqlite+aiosqlite:///./linklens.db` | Supabase Postgres or SQLite database URI |
| `PROVIDER_MODE` | `mock` | `mock` or `live` |
| `AI_PROVIDER` | `mock` | `mock` or `ollama` |
| `GITHUB_TOKEN` | `""` | Optional GitHub public token |
| `YOUTUBE_API_KEY` | `""` | Optional YouTube API key |
| `RATE_LIMIT_SEARCH_PER_MINUTE` | `60` | Search endpoint sliding limit |
| `RATE_LIMIT_RESEARCH_PER_HOUR` | `10` | Research creation rate limit |
| `ALLOWED_ORIGINS` | `["*"]` | CORS origin whitelist |

---

## 9. Running Tests and Linting

```bash
# Run complete test suite (all 24 unit & integration tests)
pytest

# Run linter
ruff check .
```

---

## 10. Maintenance Cleanup Worker

A cron-compatible worker is available to purge stale cache, clean expired research jobs, and re-index search documents:

```bash
python -m app.workers.cleanup_worker
```

---

## 11. Troubleshooting

- **SQLite Database Lock / Asyncio Errors**: When testing with SQLite in pytest, ensure test engines use in-memory SQLite (`sqlite+aiosqlite:///:memory:`) with function-scoped fixtures.
- **SSRF Blocked URL**: If testing with internal URLs, the SSRF validator will block requests to `localhost`, `127.0.0.1`, or `169.254.169.254`. Only valid public FQDNs or IPs are permitted.
- **Provider Quota Exceeded**: When a provider's quota is reached, LINKLENS returns a graceful `PROVIDER_QUOTA_EXCEEDED` error without halting the overall pipeline.

---

## 12. Documentation Index

For deep-dive documentation, consult the `docs/` directory:
- [Architecture Guide](file:///Users/abhisheklamichhane-f1-mobilebanking/Documents/base_program/connectiq/backend/docs/architecture.md)
- [Database Schema & Models](file:///Users/abhisheklamichhane-f1-mobilebanking/Documents/base_program/connectiq/backend/docs/database.md)
- [External Providers Guide](file:///Users/abhisheklamichhane-f1-mobilebanking/Documents/base_program/connectiq/backend/docs/providers.md)
- [Evidence Model & Grounding](file:///Users/abhisheklamichhane-f1-mobilebanking/Documents/base_program/connectiq/backend/docs/evidence-model.md)
- [Background Research Engine](file:///Users/abhisheklamichhane-f1-mobilebanking/Documents/base_program/connectiq/backend/docs/research-engine.md)
- [Security & Privacy Model](file:///Users/abhisheklamichhane-f1-mobilebanking/Documents/base_program/connectiq/backend/docs/security.md)
- [API v1 Reference](file:///Users/abhisheklamichhane-f1-mobilebanking/Documents/base_program/connectiq/backend/docs/api.md)
- [Flutter Integration Guide](file:///Users/abhisheklamichhane-f1-mobilebanking/Documents/base_program/connectiq/backend/docs/flutter-integration.md)

