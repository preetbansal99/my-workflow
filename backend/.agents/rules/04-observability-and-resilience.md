# Rule 04: OpenTelemetry Observability, Graceful Drain & Real-Infra Testing

> Backends must be observable end-to-end, fail safely on shutdown, and be tested against real containers rather than SQLite/in-memory mocks.

## 1. OpenTelemetry & Structured Zero-PII Logging
- Instrument every API handler, database pool, queue worker, and external HTTP call with **OpenTelemetry** traces, metrics, and log correlation (`trace_id`, `span_id`).
- Export structured single-line JSON logs:
  - **Node.js / TypeScript:** **`pino`** with mandatory **`redact`** paths (`["req.headers.authorization", "req.headers.cookie", "*.password", "*.token", "*.secret", "*.apiKey", "*.ssn"]`).
  - **Python:** **`structlog`** with custom secret-scrubbing processor before JSON rendering.
- **ZERO raw PII, JWTs, OAuth codes, credit card fields, or DB connection strings in logs.**

## 2. Health Probes & Graceful `SIGTERM` Shutdown
- Expose separate lightweight HTTP endpoints:
  - **`GET /healthz`** (liveness): fast process/event-loop responsiveness check (`200 OK` without hammering DB pools).
  - **`GET /readyz`** (readiness): checks active Postgres (`SELECT 1`), Valkey/Redis ping, and drain state.
- **Immediate Drain on `SIGTERM`:**
  1. Immediately flip internal readiness state so **`/readyz` returns `503 Service Unavailable`** right away (load balancer stops sending new traffic).
  2. Allow an in-flight request drain grace period (`@godaddy/terminus` / `fastify/under-pressure` / framework shutdown hook).
  3. Cleanly flush OTel spans, close HTTP keep-alive sockets, drain queue workers, and close Postgres/Valkey connection pools before exiting `0`.

## 3. Real-Infra Testing, Contract Fuzzing & Load SLOs
- **NO mock-only DB tests for RLS or SQL migrations:** Run integration & two-tenant RLS tests against real **PostgreSQL + Valkey containers** via **Testcontainers** (`testcontainers`).
- **Contract Fuzzing:** Run **Schemathesis** against the live server's OpenAPI 3.1 schema in CI to catch `500` unhandled edge cases, validation mismatches, and serialization leaks.
- **Load & Tail Latency Gate:** Validate critical read/write endpoints with **k6** (`k6-load-testing`) enforcing `p95` / `p99` latency and zero `5xx` SLO thresholds prior to major releases.
