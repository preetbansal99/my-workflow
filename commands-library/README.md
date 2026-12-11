# Built-In & Portable `/` Commands Library

This folder archives Antigravity's built-in skills and portable `/` command definitions outside `.agents/skills/` so dropping `.agents/` into a workspace does **not** accidentally shadow Antigravity IDE's native built-in commands.

## Contents

### 1. Portable Definitions for IDE-Native `/` Commands
- `teamwork/` (`/teamwork`) — Full multi-agent pipeline (Sentinel → Orchestrator → Explorers → Workers → Reviewers + Adversarial Challengers + Forensic Integrity Auditor → Remediation Loop → Victory Auditor, plus `DISPATCH.md`/`GATE_STATUS.md`/`BRIEFING.md`/`sentinel/handoff.md` templates)
- `grill-me/` (`/grill-me`) — Interactive 5-dimension decision-tree interview + Decision Register lock
- `plan/` (`/plan`) — Read-only discovery, Ponytail check, atomic file-level plan template, and Halt Gate
- `goal/` (`/goal`) — Persistent autonomous build → verify → self-heal convergence loop + Git Confirmation Gate
- `boost/` (`/boost`) — Deep-thinking mode with 3-perspective stress test (Architect/Ponytail + Bug Hunter + Security)
- `learn/` (`/learn`) — Distill corrections/invariants and route cleanly to `PROJECT_BRAIN.md`, rules, or skills
- `compact/` (`/compact`) — Anchored iterative summarization, `.agents/handoffs/HANDOFF-YYYY-MM-DD-HHmm.md` + `LATEST.md` Write/Read/Verify protocol, and full `HANDOFF_TEMPLATE`
- `schedule/` (`/schedule`) — Recurring cron & one-shot timer orchestration (`schedule` / `manage_task`)
- `browser/` (`/browser`) — Live webview browser subagent delegation, file staging, and auth/payment gate handling

> **Warning:** In Antigravity IDE, `.agents/skills/<name>/SKILL.md` overrides built-in commands of the same name. Only copy items from this folder into `.agents/skills/` if you intentionally want a custom workspace override (or if you are using another agent tool that doesn't provide these built-ins).

### 2. Disk-Backed Antigravity Built-In Skills
Copied from Antigravity's `builtin/skills/`:
- `agy-customizations`, `antigravity_guide`, `automation` (`/automation`), `conversations`, `generative_ui`, `mcp-app-development`, `migrate-agent-settings`, `migrate-workflows`, `plugin` (`/plugin`), `run-workflow`, `ui-plugin-navigation`

*(Note: `/task`, `/skip`, `/growth`, `/graphify`, and `/ponytail*` are already active inside `.agents/skills/`, and the `swarm` plugin + 5 `swarm*` skills are in `plugins-library/swarm/`.)*
