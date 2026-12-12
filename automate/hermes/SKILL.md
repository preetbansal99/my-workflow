---
name: hermes-automation
description: Operate and configure Hermes autonomous agent schedules, isolated multi-user profile routes, iron-proxy egress controls, and zero-token Python pre-collectors.
---

# Hermes Automation Sub-Kit

Use this sub-kit when deploying **Hermes** as a personal or single-host scheduled agent runtime with strict token budgets, egress filtering, and per-user profile isolation.

## Files in This Sub-Kit
- [RULES.md](file:///Users/preetbansal/Downloads/my-workflow/automate/hermes/RULES.md) — Mandatory operational, token-budget, and security rules.
- [config.template.yaml](file:///Users/preetbansal/Downloads/my-workflow/automate/hermes/config.template.yaml) — Hermes configuration template (`profile_routes`, toolset pruning, cron defaults, `iron-proxy`).
- [docker-compose.yml](file:///Users/preetbansal/Downloads/my-workflow/automate/hermes/docker-compose.yml) — Localhost-bound (`127.0.0.1:8642`, `127.0.0.1:9119`) runtime with `/opt/data` persistence.
- [scripts/precheck-template.py](file:///Users/preetbansal/Downloads/my-workflow/automate/hermes/scripts/precheck-template.py) — Deterministic `--script` pre-collector emitting `[SILENT]` unless changes or thresholds trigger.

## Core Workflow

1. **Prune toolsets before running any agent turn**
   - Default 31 loaded tools burn ~30.6k fixed tokens per turn.
   - Disable unused toolsets in `config.template.yaml` and verify with:
     ```bash
     hermes prompt-size
     ```
   - Target **`<10k` fixed tokens** before enabling scheduled jobs.

2. **Gate cron schedules with Python `--script` pre-collectors**
   - Attach `--script ./scripts/precheck-template.py` so deterministic polling runs at zero LLM token cost.
   - Return `[SILENT]` when no state change or threshold breach occurred; the LLM turn only runs when actionable JSON is emitted.
   - Always configure:
     - `--failure-deliver local` (never spam external chat channels with cron stack traces)
     - `cron.catch_up_missed: false` (never replay missed ticks after host sleep/reboot)
     - `agent.max_turns` bounded (remember `HERMES_CRON_TIMEOUT` is **inactivity-only**, not a wall-clock cap)

3. **Isolate users on one host multiplexer**
   - Run a single host gateway multiplexer and map each user/channel to an isolated profile via `profile_routes`.
   - **Never share `MEMORY.md`** or workspace directories across users or tenants.

4. **Audit, confine egress, and keep an emergency stop**
   - Run `hermes security audit` after any config or toolset change.
   - Route outbound HTTP/HTTPS through `iron-proxy` (`127.0.0.1:9119`) and verify with `hermes egress`.
   - Use `hermes pause` as the immediate kill switch to halt all active schedules and turns.
