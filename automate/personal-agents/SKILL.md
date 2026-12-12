---
name: personal-agents
description: Safe deployment, scheduling, and sandboxing for personal/headless AI agents (Hermes, ZeroClaw, Nanobot, NanoClaw, Goose, claude -p, codex exec) using OS timers, stateless invocations, two-layer budgets, and srt/container isolation.
---

# Personal & Headless Agents Skill

Run personal and background AI agents as deterministic, stateless OS-scheduled jobs—never as always-on idle LLM polling loops or unauthenticated localhost daemons.

## Agent Runtime Selection Matrix

| Agent / CLI | Runtime / Footprint | Primary Strength | Safe Headless Invocation |
| :--- | :--- | :--- | :--- |
| **`claude -p`** | Official Claude Code CLI | Print/non-interactive mode, `--max-turns`, `PreToolUse` hooks | `timeout 180 claude -p --max-turns 6 ...` (never `--resume` in cron) |
| **`codex exec`** | OpenAI Codex CLI | Non-interactive repo/task execution with sandbox policies | `timeout 180 codex exec --sandbox workspace-write ...` |
| **Goose (`aaif-goose/goose`)** | Rust/CLI + MCP extensions | Local-first extensible developer recipes & toolkits | `timeout 180 goose run --no-session -t ...` |
| **ZeroClaw** | Rust binary | Minimal memory footprint, strict static safety, fast startup | Wrap behind `srt` / `systemd` `MemoryMax=` & `TimeoutStartSec=` |
| **Nanobot** | Lightweight Python agent | Compact hackable personal assistant loop | Run in container/venv with explicit allowlisted tools & `timeout` |
| **NanoClaw** | Minimal containerized agent | Per-task container isolation for personal workflows | Isolate per run with read-only mounts and no host Docker socket |
| **Hermes** | Personal agent framework | Scheduled personal/workspace automation & routing | Enforce stateless runs, `HEARTBEAT_OK` short-circuit, and tool hooks |

## Core Architecture & Safeguards

1. **OS Scheduler Outer Loop:** Use `systemd` timers (`systemd-agent-job.timer`) or OS `cron`/`launchd` as the outer loop. **Never** run an idle LLM polling daemon that burns tokens checking "is there work?".
2. **Stateless Cron Runs:** Never pass `--resume` or `--continue` in recurring cron/`systemd` jobs. Replaying ever-growing transcripts causes **quadratic token burn** and stale-context hallucinations. Pass fresh, bounded context per run.
3. **`HEARTBEAT_OK` Short-Circuit:** Run a zero-LLM deterministic pre-check first (e.g., queue empty / no unread items -> emit `HEARTBEAT_OK` and exit `0`). If the model is invoked and determines nothing needs action, require it to return `HEARTBEAT_OK` and halt immediately without tool calls.
4. **Two-Layer Budgets:** Combine an agent-level turn cap (`--max-turns N`) with an OS-level wall-clock cap (`timeout 180s` + `systemd` `RuntimeMaxSec=`).
5. **Deterministic Hooks:** Enforce policy with deterministic `PreToolUse` / per-tool hooks (path allowlists, command denylists, human confirmation gates for external writes) rather than relying solely on prompt instructions.
6. **Runtime & Host Isolation:**
   - Wrap agent commands with **`anthropics/sandbox-runtime` (`srt`)** or an unprivileged container (`--cap-drop=ALL`, read-only rootfs, restricted egress).
   - Run personal-agent daemons on a **dedicated non-browsing host/VM** (never on your daily web-browsing laptop) to prevent cross-site localhost WebSocket hijacks such as **OpenClaw CVE-2026-25253**.
