# Personal Gateway Specification (24/7 Daemon, Memory & Multi-Channel Ops)

> Reference architecture for an always-on Hermes / OpenClaw-class personal & ops gateway harness.

## 1. Proven Open-Source Reference Architectures

| Project | Core Patterns Adopted in This Overlay |
| --- | --- |
| **`NousResearch/hermes-agent`** | `gateway/run.py` daemon loop, suspend-aware watchdog (`monotonic` vs wall-clock sleep drift recovery), persistent `~/.hermes/` state & auto-crystallized skills |
| **`openclaw/openclaw`** | `HEARTBEAT.md` standing orders + wake checklist, 3-layer memory (append-only JSONL session log + daily Markdown notes + indexed SQLite vector/FTS store) |
| **`zeroclaw-labs/zeroclaw`** | Single-binary Rust daemon efficiency, structured SOP engine (`sop.toml`), cryptographic signed **tool receipts** for every side-effecting action |
| **`nanocoai/nanoclaw`** | Strong per-agent container isolation (each agent/channel runs in its own filesystem/network sandbox) |
| **`rightnow-ai/openfang`** | Declarative `HAND.toml` 24/7 autonomous workers (schedules, budgets, guarded capabilities, escalation contacts) |

## 2. Channel Adapter Contract
Every inbound channel normalizes into one canonical `GatewayEnvelope` so the core loop and skills behave identically across surfaces:

| Surface | Transport / Protocol | Required Guardrails |
| --- | --- | --- |
| **Telegram / Discord / Slack** | Webhook or WebSocket bot adapter | Allowlisted `sender_id` / workspace check BEFORE LLM invocation |
| **WhatsApp Business** | Meta Cloud API / bridge | Strict sender allowlist + 24-hour session window & approved template gate |
| **CLI / TUI / Web** | Local UNIX socket / JSON-RPC / WebSocket | Origin/token auth, live `steer()` & `followUp()` injection |
| **ACP (IDE / Editor)** | `agentclientprotocol/agent-client-protocol` | Scoped workspace capability handshake + permission callback |

Every outbound side-effect MUST emit a durable receipt (`receipt_id`, `channel`, `action`, `idempotency_key`, `args_hash`, `timestamp`).

## 3. Daemon Lifecycle & Resilience Rules
- **Suspend-Aware Watchdog:** Detect laptop sleep / VM suspend via wall-clock vs. monotonic clock deltas (`> 60s` skew triggers graceful missed-cron coalescing instead of firing 50 queued jobs at once).
- **Quiet Hours & Escalation Budget:** Enforce configurable quiet hours in `CRON_JOBS.yaml` / `HAND.toml`; batch non-urgent notifications into morning digests while reserving instant push for high-severity alerts.
- **Persistent Workspace Hygiene:** Keep durable daemon config, secrets references (brokered — never plaintext in context), SQLite memory DB, and `HEARTBEAT.md` under a dedicated state root (e.g. `~/.harness/` or `~/.hermes/`).
