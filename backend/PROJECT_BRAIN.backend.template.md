# PROJECT_BRAIN — Backend & Database Architecture State

> Durable backend truth index. Keep tables, RLS boundaries, API contract paths, workers, and verified commands current.

## 1. Service Identity & Stack
- **Service Name:** `[SERVICE_NAME]`
- **API Framework & Language:** `[Hono + Zod-OpenAPI | FastAPI + Pydantic v2 | Go chi+Huma | Rust axum+utoipa]`
- **Client SDK Targets:** `[web (@hey-api/openapi-ts) | apple | android-app | windows | linux | chatbot | harness]`
- **Auth & Rate Limiting:** `[Better Auth + Organization | Unkey]`, `[Valkey / @upstash/ratelimit / Arcjet]`

## 2. Database, Multi-Tenancy & DR Topology
- **Primary Engine:** PostgreSQL `17+` (PK default `uuidv7()`, `PgBouncer` transaction pooling)
- **App Runtime Role:** `[non-owner, non-BYPASSRLS role]`
- **Tenant Isolation Tables (RLS `ENABLE + FORCE` + `SET LOCAL app.current_tenant_id`):** `[tenants, users, ...]`
- **Views (`security_invoker = true`):** `[...]`
- **Backups / PITR:** `[pgBackRest / Litestream target bucket + last verified restore-drill date]`

## 3. Queues, Webhooks, Search & Storage
- **Durable Workflows / Queues:** `[Trigger.dev | Inngest | DBOS | Restate | QStash]`
- **Search / OLAP:** `[ParadeDB pg_search + pgvectorscale | ClickHouse | MotherDuck]`
- **Object Storage:** `[S3 / Cloudflare R2 presigned URLs + magic-byte check + ClamAV + EXIF strip]`

## 4. Verification & Security Commands
- **Unit & Testcontainers RLS Tests:** `[TEST_CMD]`
- **Migration Linter:** `squawk -c ci/squawk.toml db/migrations/**/*.sql`
- **Contract Fuzzer:** `schemathesis run <openapi-spec-or-url>`
- **Load Test:** `k6 run <script.js>`
- **Container / Supply Chain:** `hadolint`, `trivy`, `osv-scanner`
