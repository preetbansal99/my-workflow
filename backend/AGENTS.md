# Database & Backend Engineering Workflow — Master Instructions

> 100% self-contained backend & PostgreSQL engineering kit. Enforces strict multi-tenant RLS isolation, zero-downtime migrations, OWASP API Top 10 security, OpenAPI/ConnectRPC contracts, and real-container testing.

## 1. Execution Protocol (Pick ONLY 3–5 Skills per Task)
Never flood context by loading all `.agents/skills/*` at once. On every task:
1. **Intention Gate:** Read `PROJECT_BRAIN.md` and produce a concise scope + migration/contract plan first. **HALT for user `go`** before editing schemas, auth, or routes.
2. **Load 3–5 Relevant Skills Only:** Match strictly to the layer under modification:
   - *Schema / Migration / RLS:* `postgres-best-practices`, `design-postgres-tables`, `atlas`, `plan-rls-audit`, `postgres-security-review`
   - *API / Auth / Webhooks:* `api-design`, `hono` or `fastapi-best-practices`, `better-auth-best-practices`, `webhook-handler-patterns`
   - *Caching / Durable Queues:* `valkey`, `upstash-ratelimit-js`, `trigger-tasks`, `inngest-durable-functions`, `dbos-typescript`
   - *Search / OLAP / Uploads:* `postgres-hybrid-text-search`, `paradedb-skill`, `clickhouse-best-practices`, `dimah-s3`, `file-uploads`
   - *Security / Observability / Containers:* `api-security-review`, `owasp-security`, `otel-instrumentation`, `docker-build-strategies`, `testcontainers-go`
3. **Follow Always-On Rules:** Strictly obey `.agents/rules/01-postgres-rls-and-migrations.md`, `02-api-security-and-banned-packages.md`, `03-multi-client-contract.md`, and `04-observability-and-resilience.md`.

## 2. Non-Negotiable Verification Before Claiming Done
Run and observe real outputs (zero unverified mocks for RLS/DDL):
- **SQL Migrations:** Zero violations under **`squawk`** (`ci/squawk.toml`) + explicit `lock_timeout` / `statement_timeout` + `CONCURRENTLY`.
- **Two-Tenant RLS Isolation:** Testcontainers real-Postgres test proving `tenant_a` and `tenant_b` cannot read/mutate each other's rows under `SET LOCAL app.current_tenant_id`.
- **API & Security:** **`schemathesis`** contract fuzzing against emitted OpenAPI 3.1 schema + zero banned 2026 dependencies (`openapi-typescript`, `fluent-ffmpeg`, `ssrf-agent`, `@mux/mux-node`, `meilisearch-mcp`).
- **Update State:** Record newly added tables, RLS policies, endpoints, queues, and verified commands in `PROJECT_BRAIN.md` before finishing.
