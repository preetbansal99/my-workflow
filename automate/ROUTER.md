# Automation Tier Router (`ROUTER.md`)

Machine-readable policy: [`router.yaml`](./router.yaml).

## Decision Principle
Always route to the **lowest-abstraction deterministic tier** that solves the job reliably. Escalate one tier only when the lower tier lacks a required capability (OAuth connector, multi-step DAG state, natural-language judgment, DOM access, or native GUI). Use LLMs at **authoring time** to write deterministic Tier 0–2 code rather than paying for runtime LLM loops.

## Tiers 0–6 Decision Tree

```text
Does an API / CLI / SQL / webhook exist?
  ├─ YES: Single script, cron, or CI job? ──────────────────────────▶ Tier 0: CLI / script ($0.00/run)
  ├─ YES: Needs typed webhook/DAG runner or internal admin UI? ──────▶ Tier 1: Windmill ($0.05/run)
  ├─ YES: SaaS OAuth pieces or event-driven polyglot data pipelines? ▶ Tier 2: Activepieces / Kestra ($0.25/run)
  ├─ YES: Complex internal visual branching / HITL wait nodes? ──────▶ Tier 3: n8n Docker v3.0+ ($0.50/run)
  └─ YES/PARTIAL: Unstructured intent or chat gateway orchestration? ▶ Tier 4: Hermes ($2.00/run)
  └─ NO API/CLI: Web UI only? ───────────────────────────────────────▶ Tier 5: Browser ($1.50/run)
  └─ NO Web/API: Legacy native desktop app only? ────────────────────▶ Tier 6: Desktop OS ($1.00/run)
```

## Per-Tier Policy & USD Run Caps

| Tier | Engine / Sub-kit | Max USD / Run | Runtime LLM | Primary Fit & Hard Guardrails |
| :--- | :--- | :---: | :---: | :--- |
| **0** | **CLI / script** (`devops-ci`, `data-pipelines`) | `$0.00` | No | Bash/Python/SQL/gh/jq; must support `--dry-run` |
| **1** | **Windmill** (`windmill`, `data-pipelines`) | `$0.05` | No | Typed Python/TS/Bash scripts, DAGs, internal UIs |
| **2** | **Activepieces / Kestra** (`activepieces`, `kestra`) | `$0.25` | No | SaaS OAuth glue (Activepieces) or Kestra 2.1+ built-in MCP |
| **3** | **n8n** (`n8n`) | `$0.50` | Optional | Docker v3.0+ only; internal workflows only under Community SUL |
| **4** | **Hermes** (`hermes`, `personal-agents`) | `$2.00` | Yes | Adaptive personal/chat agent; strict USD + 3x loop breaker |
| **5** | **Browser** (`browser`) | `$1.50` | Optional | Non-root Playwright sandbox; `browser-use >= 1.0.12` |
| **6** | **Desktop OS** (`desktop-os`) | `$1.00` | Optional | Last-resort native GUI/accessibility; no `UI-TARS-desktop` / Hammerspoon v1 |

## Global Runtime Invariants
Every production automation across Tiers 0–6 must enforce:
- `dry_run_required: true` — CLI/script automations must implement `--dry-run` and pass `primitives/preflight_check.py`.
- `sdk_max_retries: 0` — Disable hidden SDK retries; handle transient `429`/`5xx` explicitly via `primitives/retry_dlq.py`.
- `loop_repeat_limit: 3` — Kill agent/tool loops on the 3rd normalized identical call via `primitives/circuit_breaker.py`.
- `approval_timeout_mode: "fail_closed"` — Any human-in-the-loop approval timeout must deny and abort, never auto-approve.
- **Runtime Secret Wrapper**: Execute jobs under `op run`, `doppler run`, or `sops exec-env` (`plaintext_env_in_prod: false`). Never bake secrets into repo files, prompts, or CLI flags.
- **External Healthchecks.io Liveness**: Wrap unattended schedules in `primitives/heartbeat.sh` (`/start`, success, `/fail` EXIT trap) with a green-but-empty check so silent zero-row runs page instead of passing silently.
