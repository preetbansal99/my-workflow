# Windmill Hard Rules & Guardrails

1. **Workspace Initialization (`wmill init`)**
   - Always bootstrap new Windmill repositories with `wmill init` so `AGENTS.md`, `CLAUDE.md`, and `wmill.yaml` stay aligned with the workspace schema.

2. **GitSync Verification Before Push**
   - Always inspect sync state with `wmill gitsync-settings status` before running `wmill sync push` to avoid overwriting remote-only workspace config.

3. **Typed `main(...)` Signatures**
   - Every script must expose a strictly typed `main(...)` function (explicit TypeScript types or Python type annotations) to drive Windmill's auto-UI forms and webhook input validation.

4. **Secrets & Public Repo Safety (`$var:` / `$res:`)**
   - Reference secrets exclusively with `$var:<path>` or `$res:<path>` (or Windmill `wmill.getVariable` / `wmill.getResource`).
   - In public or shared repositories, keep `skipVariables: true` and `skipResources: true` in `wmill.yaml` so secrets and resource payloads are never synced into Git.

5. **Explicit Step Retries**
   - Configure explicit `retry` counts/backoff on every flow step that touches external APIs, webhooks, or third-party databases.

6. **Managed Postgres Prerequisite (`windmill_admin` + `BYPASSRLS`)**
   - When connecting Windmill to managed Postgres (where superuser is unavailable), pre-create the `windmill_admin` role with `BYPASSRLS` privilege before starting `windmill_server` migrations.

7. **Code-First Engine Selection Boundaries**
   - **Trigger.dev**: Self-hosting disables warm starts/checkpoints and requires **ClickHouse 25.8+** (higher ops footprint).
   - **Inngest**: Enforces a **24h idempotency window**; any dedupe window > 24 hours must be enforced in application/database state.
   - **Hatchet**: Runs **Postgres-only** (no ClickHouse/Redis dependency), ideal when pure Postgres-backed durable queues are desired.
