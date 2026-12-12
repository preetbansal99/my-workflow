# Database & Backend Engineering Workflow Kit

A **100% self-contained, zero-symlink kit** covering **10 production layers** from PostgreSQL 17–19 & Multi-Tenant RLS to OWASP API Top 10, Durable Workflows, Webhooks, Search/OLAP, OpenTelemetry, Distroless Containers, and Cross-Client OpenAPI/ConnectRPC Contracts.

## Directory Layout

```text
backend/
├── AGENTS.md                         # Concise 3–5 skill routing & DB/API verification protocol
├── README.md
├── PROJECT_BRAIN.backend.template.md
├── .agents/
│   ├── rules/
│   │   ├── 01-postgres-rls-and-migrations.md
│   │   ├── 02-api-security-and-banned-packages.md
│   │   ├── 03-multi-client-contract.md
│   │   └── 04-observability-and-resilience.md
│   ├── skills/                       # 89+ physical skill packs across Core + Layers 1–10
│   └── mcp.template.json             # postgres-mcp, dbhub, clickhouse, motherduck, grafana, signoz, sentry
├── ci/
│   ├── backend-security-and-db.yml   # Squawk + Testcontainers RLS + Schemathesis + Hadolint + Trivy + OSV
│   ├── squawk.toml                   # Zero-downtime PG 17+ DDL rules
│   └── Dockerfile.distroless.template# Hardened multi-stage nodejs24-debian13:nonroot template
└── scripts/
    └── wire-backend.sh               # Physically copies rules, targeted skills & CI into any repo
```

## Quick Start — Wire Into Any Project

```bash
# Wire backend rules, core skills, and web client contract hints
./backend/scripts/wire-backend.sh --target /path/to/repo --client web

# Wire for native mobile / desktop / AI clients
./backend/scripts/wire-backend.sh --target /path/to/repo --client apple
./backend/scripts/wire-backend.sh --target /path/to/repo --client android-app
./backend/scripts/wire-backend.sh --target /path/to/repo --client chatbot

# Install all 10 backend layers + overwrite existing managed files
./backend/scripts/wire-backend.sh --target /path/to/repo --client all --force
```

## 10 Covered Engineering Layers
1. **PostgreSQL 17–19 & Zero-Downtime DDL:** `uuidv7()`, partial/covering/BRIN indexes, `lock_timeout`, `CONCURRENTLY`, expand-and-contract (`Atlas`), `squawk`.
2. **Multi-Client Type-Safe APIs & Auth:** Hono, tRPC + OpenAPI, FastAPI, Better Auth (+ organizations), Unkey, `@hey-api/openapi-ts` / ConnectRPC.
3. **Multi-Tenant RLS & PITR Disaster Recovery:** `ENABLE` + `FORCE ROW LEVEL SECURITY`, `SET LOCAL app.current_tenant_id`, non-`BYPASSRLS` role, `security_invoker` views, pgBackRest / Litestream restore drills.
4. **Caching, Queues & Durable Workflows:** Valkey / Redis, Upstash (`ratelimit`, `qstash`, `workflow`), Trigger.dev, Inngest, DBOS, Restate.
5. **Real-Time & Webhooks:** Standard Webhooks HMAC verification, replay protection, Hookdeck, Cloudflare Durable Objects & Workers.
6. **Object Storage & Media:** Presigned R2/S3 (`dimah-s3`, `better-upload`), magic-byte inspection, ClamAV scan, `sharp`/`imgproxy` EXIF strip, `@mux/ts`.
7. **Search, Vector & OLAP Isolation:** ParadeDB `pg_search` BM25 + `pgvectorscale`, ClickHouse, MotherDuck / DuckDB.
8. **OWASP API Top 10 & Audits:** BOLA checks, Zod v4 / Pydantic v2 validation, SSRF guards (`guarded-fetch` / `httpx-secure`), Trail of Bits security audits, Arcjet.
9. **OpenTelemetry & Triage:** Structured zero-PII `pino`/`structlog` JSON logs, Grafana LGTM, Dash0 OTLP/OTTL, Sentry issue triage, graceful `SIGTERM` `/readyz` `503` drain.
10. **Testing, Containers & IaC:** Testcontainers real Postgres/Valkey two-tenant RLS tests, Schemathesis OpenAPI fuzzing, k6 SLOs, Distroless non-root Dockerfiles, Terraform policy/style.
