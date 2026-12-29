# Security & Privacy Architecture

## Security Controls

1. **SSRF (Server-Side Request Forgery) Protection**:
   - `validate_public_url` in `app/core/security.py` resolves domain names and blocks:
     - Localhost / loopback (`127.0.0.1`, `::1`)
     - Private IPv4 ranges (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`)
     - Cloud metadata endpoints (`169.254.169.254`)
     - Non-HTTP/HTTPS schemes.

2. **API Key & Secret Isolation**:
   - Provider tokens (GitHub, YouTube) and database credentials exist exclusively in server environment variables.
   - Flutter client never receives or stores third-party API credentials.
   - Audit logging automatically redacts keys, passwords, and authorization tokens.

3. **Audit Trails & IP Privacy**:
   - `AuditLog` records significant operations (`LOGIN`, `PERSON_VIEWED`, `ENTITY_MERGED`, `REMOVAL_REQUESTED`).
   - Client IP addresses are stored exclusively as one-way SHA-256 hashes (`ip_hash`) to protect end-user privacy.

4. **Rate Limiting & Cost Guardrails**:
   - In-memory / PostgreSQL sliding-window limiter on authentication, search, research, and reports.
   - `UsageBudgetService` enforces tier budgets before expensive provider or LLM calls.
