# Automate Workflow Kit

A self-contained, zero-symlink kit for building **deterministic, bounded, failure-proof automations** across Tiers 0–6 (`CLI/script -> Windmill -> Activepieces/Kestra -> n8n -> Hermes -> Browser -> Desktop OS`).

See [`AGENTS.md`](./AGENTS.md) for hard 2025–2026 blocklists and [`ROUTER.md`](./ROUTER.md) / [`router.yaml`](./router.yaml) for tier selection and USD caps.

## Quickstart

```bash
# 1. Bootstrap a project with Windmill + Data Pipelines + shared reliability primitives
./automate/scripts/bootstrap-automate.sh --target /path/to/my-project --tools windmill,data-pipelines

# 2. Run static preflight gate before committing or deploying
python3 /path/to/my-project/primitives/preflight_check.py /path/to/my-project

# 3. Run unattended scripts with runtime secret injection + Healthchecks.io liveness
op run --env-file=.env -- /path/to/my-project/primitives/heartbeat.sh -- python3 sync_job.py --dry-run
```

## 10 Tool Sub-Kits

| Sub-Kit | Tier | Purpose |
| :--- | :---: | :--- |
| `devops-ci/` | 0 | Deterministic CLI scripts, GitHub Actions, pinned containers, `--dry-run` deploy gates |
| `data-pipelines/` | 0–1 | Idempotent ETL/ELT syncs, Postgres `ON CONFLICT`, DLQ replay, row-count checks |
| `windmill/` | 1 | Typed Python/TS/Bash scripts, flows, schedules, and internal admin apps |
| `activepieces/` | 2 | SaaS OAuth triggers/actions, MCP pieces, and lightweight webhook glue |
| `kestra/` | 2 | Event-driven polyglot orchestration and Kestra 2.1+ built-in MCP workflows |
| `n8n/` | 3 | Docker v3.0+ internal visual workflows (strictly compliant with Community SUL) |
| `hermes/` | 4 | Adaptive personal/chat agent gateway with bounded USD and loop-kill guardrails |
| `personal-agents/` | 4 | Personal assistant routines, memory patterns, and fail-closed HITL approvals |
| `browser/` | 5 | Non-root sandboxed Playwright and `browser-use >= 1.0.12` web automation |
| `desktop-os/` | 6 | Last-resort native GUI / accessibility automation (no `UI-TARS-desktop` / Hammerspoon v1) |

## Reliability Primitives (`primitives/`)

Every unattended automation wraps these 6 modules (implementing the 8 reliability primitives):

| File | What It Enforces |
| :--- | :--- |
| [`primitives/idempotency.py`](./primitives/idempotency.py) | Postgres `ON CONFLICT DO NOTHING` / `23505`, Redis `SET NX EX` delivery lock, monotonic `updated_at` check |
| [`primitives/webhook_ingest.py`](./primitives/webhook_ingest.py) | Raw-body HMAC-SHA256 verification, delivery-ID dedupe, non-blocking queue enqueue, `<200ms` `202` ACK |
| [`primitives/retry_dlq.py`](./primitives/retry_dlq.py) | `sdk_max_retries=0` enforcement, jittered `429`/`5xx` exponential backoff, durable JSONL & SQLite DLQ |
| [`primitives/circuit_breaker.py`](./primitives/circuit_breaker.py) | Per-run USD budget cap (`BudgetExceededError`) and 3x normalized identical tool-call loop killer |
| [`primitives/heartbeat.sh`](./primitives/heartbeat.sh) | Healthchecks.io `/start`, success, `/fail` EXIT trap wrapper + green-but-empty validation hook |
| [`primitives/preflight_check.py`](./primitives/preflight_check.py) | Static AST/regex gate blocking hardcoded secrets, missing HTTP timeouts, missing `--dry-run`, unpinned images |

Plus runtime invariants in `router.yaml`: `op run` / Doppler / SOPS secret wrappers and `approval_timeout_mode: "fail_closed"`.

## `scripts/bootstrap-automate.sh` Usage

```bash
# Non-interactive with selected sub-kits
./automate/scripts/bootstrap-automate.sh --target /path/to/repo --tools n8n,kestra,devops-ci

# Bootstrap ALL 10 sub-kits + core files + primitives/
./automate/scripts/bootstrap-automate.sh --target /path/to/repo --tools all

# Preview without modifying target
./automate/scripts/bootstrap-automate.sh --target /path/to/repo --tools hermes,browser --dry-run

# Interactive prompt mode (requires TTY stdin; exits 2 on non-TTY without flags)
./automate/scripts/bootstrap-automate.sh
```

The bootstrapper physically copies (`cp -RL`, zero symlinks, skipping `.DS_Store`, `.git`, `__pycache__`) `AGENTS.md`, `CLAUDE.md`, `ROUTER.md`, `router.yaml`, `primitives/`, and the selected sub-kits, generates a tailored `.env.example`, and verifies `find "<target>" -type l` returns `0`.
