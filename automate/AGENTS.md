# Automate Kit Rules

## Core Rule
- Pick the **lowest-abstraction deterministic tier**:
  `CLI/script -> Windmill -> Activepieces/Kestra -> n8n -> Hermes -> Browser -> Desktop OS`
- Use AI to write **deterministic code**, not live LLM agent loops for fixed plumbing.
- Wrap every unattended automation in the **8 Reliability Primitives**:
  1. **Idempotency** (`primitives/idempotency.py`): Postgres `ON CONFLICT DO NOTHING` / `23505`, Redis `SET NX EX`, monotonic `updated_at`.
  2. **Webhook Fast-ACK** (`primitives/webhook_ingest.py`): raw-body HMAC-SHA256, delivery-ID dedupe, queue enqueue, `<200ms` `202`.
  3. **Retry + DLQ** (`primitives/retry_dlq.py`): `sdk_max_retries=0`, jittered `429`/`5xx` backoff, durable JSONL/SQLite DLQ.
  4. **Circuit Breaker** (`primitives/circuit_breaker.py`): per-tier USD run cap + 3x normalized identical tool-call loop kill.
  5. **External Liveness** (`primitives/heartbeat.sh`): Healthchecks.io `/start`, success/fail EXIT trap, green-but-empty check.
  6. **Preflight Gate** (`primitives/preflight_check.py`): block hardcoded secrets, missing HTTP timeouts, missing `--dry-run`, unpinned images.
  7. **Runtime Secret Wrapper**: run with `op run`, Doppler, or SOPS; never embed secrets in code, prompts, or CLI args.
  8. **Fail-Closed Approvals**: `approval_timeout_mode: "fail_closed"`—timed-out HITL gates abort, never auto-approve.
- Routing matrix and tier caps live in `ROUTER.md` and `router.yaml`.

## Hard 2025-2026 Blocklist (DO NOT USE)

### Blocked Archived / Sunset
- **Flowise** (EOL Aug 31, 2026)
- **Pipedream Workflows** (sunset Mar 31, 2027 — Connect MCP only)
- **`bytedance/UI-TARS-desktop`** (archived Nov 9, 2026)
- **`kestra-io/mcp-server-python`** (archived — use Kestra 2.1 built-in MCP)
- **`dagger/container-use`** & **`dagger/agents`**
- **`joesarre/claude-code-action`**
- **Hammerspoon v1**
- **Sweep AI**, **kaniko**, **CDKTF**

### Blocked n8n v3.0 Removals & License Limits
- `npm` / `npx n8n` (Docker-only)
- Nodes/modes: `Function`, `Function Item`, `Item Lists`, `Cron`, `Interval`, `Start`, `HTML Extract`, `Read/Write Binary File`, `Read PDF`, `AI Transform`, `AI Agent` v1 modes
- Expressions/sub-workflows: Pyodide `_input`, `$getPairedItem`, `$evaluateExpression()`, `Local File` / `URL` sub-workflows
- Exposing n8n to external users via UI, API, MCP, or agent under Community SUL

### Blocked Security Risks & Unsafe Flags
- Unpatched **OpenClaw** (`CVE-2026-25253` / `CVE-2026-44112`–`44118`)
- **`browser-use < 1.0.12`** (`CVE-2026-136452`)
- **`NodeRed-MCP` Admin API** in production
- **Playwright Docker** as `root` or with `--no-sandbox`

## Pre-Flight Discipline
- Run `python3 primitives/preflight_check.py <path>` before committing or deploying.
- Pin container images with `@sha256:` digests; never `:latest`.
- Every CLI script must support `--dry-run` and fail closed on missing env vars.
