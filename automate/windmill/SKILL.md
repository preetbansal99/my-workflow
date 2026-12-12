---
name: windmill-automation
description: Develop, type-check, and GitSync Windmill TypeScript/Python scripts and flows with wmill CLI, secret references, managed Postgres BYPASSRLS setup, and sibling engine trade-offs.
---

# Windmill Automation Sub-Kit (Code-First)

Use this sub-kit for **code-first** scripts, typed flows, auto-generated admin UIs, and webhook endpoints on **Windmill**, as well as choosing between Windmill and durable-execution siblings (Trigger.dev, Inngest, Hatchet).

## Files in This Sub-Kit
- [RULES.md](file:///Users/preetbansal/Downloads/my-workflow/automate/windmill/RULES.md) — `wmill` CLI GitOps, typed `main(...)`, `$var:`/`$res:` secret handling, retries, `windmill_admin` `BYPASSRLS`, and sibling engine decision matrix.
- [wmill.yaml.template](file:///Users/preetbansal/Downloads/my-workflow/automate/windmill/wmill.yaml.template) — Safe `wmill.yaml` template with `skipVariables` and `skipResources` enabled for public/shared repos.
- [docker-compose.yml](file:///Users/preetbansal/Downloads/my-workflow/automate/windmill/docker-compose.yml) — Windmill Server + Worker + PostgreSQL stack.

## Workflow

1. **Initialize repository with `wmill init`**
   ```bash
   wmill init
   ```
   - Generates `AGENTS.md`, `CLAUDE.md`, and `wmill.yaml` (`wmill.yaml.template` shows safe defaults).
2. **Write strictly typed `main(...)` entrypoints**
   - Use typed `main(...)` signatures in TypeScript or Python so Windmill auto-generates validated UI forms, OpenAPI specs, and webhook schemas.
3. **Reference secrets via `$var:` / `$res:` (never literal secrets)**
   - Keep `skipVariables: true` and `skipResources: true` in `wmill.yaml` for public repositories so `wmill sync push` never leaks variables or resource credentials.
   - Add explicit per-step `retry` policies on external API/DB steps inside flows.
4. **Verify GitSync status before pushing**
   ```bash
   wmill gitsync-settings status
   wmill sync push
   ```
5. **Pre-create `windmill_admin` on managed Postgres**
   - Before first boot against RDS, Cloud SQL, Neon, or Supabase Postgres, create the `windmill_admin` role with `BYPASSRLS` (or run the official Windmill managed-Postgres bootstrap SQL).

## Sibling Engine Decision Notes
- **Windmill** — Best default when you want scripts + flows + auto-UI + webhooks on Postgres-only infra.
- **Trigger.dev** — Great for long-running TypeScript tasks on Trigger.dev Cloud; **self-hosting disables warm starts/checkpoints and requires ClickHouse 25.8+** alongside Postgres/Redis.
- **Inngest** — Strong event-driven step functions; note the **24h idempotency window** (deduplication keys expire after 24 hours—persist longer-lived idempotency in your own DB).
- **Hatchet** — **Postgres-only** durable task queue/DAG engine; choose Hatchet when you want pure Postgres queue/concurrency primitives without ClickHouse or Windmill's UI layer.
