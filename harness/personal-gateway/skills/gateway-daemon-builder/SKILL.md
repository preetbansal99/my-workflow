---
name: gateway-daemon-builder
description: "Scaffold and harden a 24/7 multi-channel AI agent gateway daemon with suspend-aware heartbeat, cron scheduling, 3-layer memory, sender allowlists, and cryptographic tool receipts."
---

# Gateway Daemon Builder Skill

Use this skill when building or extending a persistent daemon harness (inspired by `NousResearch/hermes-agent`, `openclaw/openclaw`, `zeroclaw-labs/zeroclaw`, `nanocoai/nanoclaw`, and `rightnow-ai/openfang`).

## Architecture Checklist
1. **Normalized Channel Ingress (`GatewayEnvelope`):**
   - Normalize Telegram, WhatsApp, Slack, Discord, CLI, TUI, Web, and ACP payloads into one canonical struct (`channel`, `sender_id`, `thread_id`, `text`, `attachments`, `received_at`).
   - Enforce **sender/channel allowlists BEFORE calling any LLM**. Reject unknown senders deterministically at the transport layer.
2. **Suspend-Aware Scheduler & Heartbeat:**
   - Compare wall-clock time against monotonic tick elapsed time on wake; if system slept (`skew > 60s`), coalesce missed cron jobs (`coalesce_missed: true`) rather than flooding external APIs.
   - Read standing orders from `HEARTBEAT.md` and worker bounds from `HAND.toml`.
3. **3-Layer Persistent Memory (OpenClaw Pattern):**
   - Layer 1: Append-only JSONL conversation trees (`~/.harness/sessions/`).
   - Layer 2: Curated daily Markdown logs (`~/.harness/memory/daily/YYYY-MM-DD.md`).
   - Layer 3: Indexed SQLite FTS5 + vector store (`qmd` / `sqlite-vec`) synced nightly.
4. **Isolation & Signed Tool Receipts:**
   - Isolate untrusted/external worker execution per container (`nanoclaw`) or microVM.
   - Write an append-only receipt (`receipt_id`, `action`, `idempotency_key`, `args_sha256`, `approved_by`, `timestamp`) for every side-effecting action.
   - Enforce quiet hours and `hitl_required_actions` deterministically in hook code before execution.
