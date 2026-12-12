# Rule 02: OWASP API Security Top 10, Webhooks & Banned 2026 Packages

> Mandatory HTTP/RPC API security floor plus hard dependency guardrails across TypeScript, Python, Go, and Rust backends.

## 1. OWASP API Top 10 (API1–API10) Core Controls
- **API1 (BOLA / Object Authorization):** Enforce resource ownership at BOTH service layer (`WHERE id = $1 AND tenant_id = $2`) AND PostgreSQL RLS (`FORCE ROW LEVEL SECURITY`).
- **API2 & API5 (AuthN & Function AuthZ):** Standardize on **`Better Auth`** (with `organization` plugin) or **`Unkey`** for API keys/scopes; fail closed on missing/expired tokens and verify admin/role gates at handler entry.
- **API3 (Schema & Property Filtering):** Validate ALL inputs and filter serialized outputs strictly via **Zod v4**, **Valibot**, or **Pydantic v2** schemas—never bind raw `req.body` into ORM writes.
- **API4 (Rate Limiting & Quotas):** Protect auth, webhook, search, and mutating routes with distributed rate limiting (**`@upstash/ratelimit`** / **`node-rate-limiter-flexible`** backed by Valkey/Redis) + **`Arcjet`** bot/shield policies where applicable.
- **Idempotency on Mutations:** Require Stripe-style **`Idempotency-Key`** headers (e.g., `idempot-js`, `hono-idempotency`, or Postgres `UNIQUE(tenant_id, idempotency_key)`) on all billing, webhook, and state-mutating POST/PATCH endpoints.
- **API10 & SSRF Protection:** Validate all user-supplied outbound webhook/avatar/fetch URLs through hardened SSRF guards blocking RFC 1918/loopback/link-local/cloud metadata (`169.254.169.254`) and DNS rebinding (`vercel-labs/guarded-fetch`, `azu/request-filtering-agent >= 2.0.0`, or `Zaczero/httpx-secure`).

## 2. Standard Webhooks & Async Verification
- Verify inbound webhooks using **Standard Webhooks HMAC signatures** + strict timestamp replay window (`<= 5 min`), return `2xx` only after durable enqueue/commit (`Trigger.dev`, `Inngest`, `Restate`, `DBOS`, or `QStash`), and process idempotently via event ID dedup.

## 3. File Uploads & Media Pipeline Hardening
- Stream uploads via **presigned S3 / R2 URLs** (`aws4fetch` on edge workers, `better-upload` / `dimah-s3`) rather than buffering large binaries inside API web workers.
- Enforce **magic-byte inspection** (`file-type` / `python-magic` / mimetype check — never trust `Content-Type` header or filename extension alone).
- Quarantine untrusted uploads until scanned with **ClamAV**, and strip image EXIF/GPS metadata on ingest using **`sharp`** or **`imgproxy`**.

## 4. Banned / Deprecated Packages (as of Dec 2026 — HARD BAN)
NEVER install or generate imports for these unmaintained/vulnerable packages:
- **`openapi-typescript`** (maintenance mode) -> **Use `@hey-api/openapi-ts`**
- **`fluent-ffmpeg`** (archived) -> **Spawn native `ffmpeg` directly from an isolated background worker (`Trigger.dev` / container job)**
- **`welefen/ssrf-agent`** (unpatched SSRF bypasses) -> **Use `vercel-labs/guarded-fetch`, `azu/request-filtering-agent >= 2.0.0`, or `Zaczero/httpx-secure`**
- **`@mux/mux-node`** (stopped/legacy) -> **Use `@mux/ts`**
- **`meilisearch-mcp`** (deprecated standalone bridge) -> **Use Meilisearch v1.54+ native `/mcp` endpoint**
