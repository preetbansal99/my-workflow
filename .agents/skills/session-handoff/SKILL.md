---
name: session-handoff
description: Use when ending a work session, before context/token budget runs low, before switching between Manager and Editor views, when pausing a task mid-way, or when the user says things like "hand off", "wrap up", "resume", "pick up where I left off", "continue previous work", or "what's the status". Writes or reads a concise, SHA-pinned handoff document so any agent can resume work with zero ambiguity.
---

# Session Handoff

## Mission

Agent context does not survive session boundaries, but verified state does. A handoff is a **concise, SHA-pinned contract** — not a diary or chat log. Any resuming agent must be able to read it in under 30 seconds, detect commit drift immediately, and continue without re-deriving intent or trusting stale claims.

---

## Mode 1: WRITE (ending or pausing a session)

Triggers: session/task ending, context window getting tight, user says "wrap up" / "hand this off" / "stop here", switching views, or pausing before an async gate.

### Where to save

- Project scope (default): `<project-root>/.agents/handoffs/`
- File name: `HANDOFF-<YYYY-MM-DD-HHmm>.md`
- Always also update `<project-root>/.agents/handoffs/LATEST.md` as an exact copy of the latest handoff.
- If `scripts/new_handoff.sh` is present, run it to scaffold the file and update `LATEST.md`.

### Hard Format & Hygiene Rules

1. **Strict <= 40-line cap:** Every written handoff (including `LATEST.md`) MUST be **40 lines or fewer**. Put detailed diffs, plans, or logs in Antigravity Artifacts or `PROJECT_BRAIN.md` and reference them by path.
2. **Required fields (use `resources/HANDOFF_TEMPLATE.md`):**
   - `Repo`
   - `Branch`
   - `verified_commit_sha` (exact `git rev-parse HEAD` at the time checks ran)
   - `Current Task & Claim State` (must use strict claim labels: `Implemented` | `Verified` | `Deployed` | `Production-Ready`)
   - `Exact Next Action` (ordered, specific file/symbol/command)
   - `Active Blockers / Risks` (or `None`)
3. **Raw evidence only:** Attach the exact command and raw pass/fail result for verified work, plus explicit `Not run` items. State present-tense facts, not past-tense effort narration.
4. **Mandatory Hygiene Rule:**
   - **Zero** raw chat transcripts or conversational play-by-play
   - **Zero** API keys, tokens, passwords, connection strings, or secrets
   - **Zero** customer PII (emails, names, phone numbers, account IDs)
5. **Check before ending:** Run `wc -l .agents/handoffs/LATEST.md` to confirm `<= 40` lines, and report the saved path in one line.

---

## Mode 2: READ (resuming a session)

Triggers: user says "resume" / "continue" / "pick up where I left off" / "what's the status", or a new agent enters a workspace with `.agents/handoffs/`.

### Steps

1. Read `.agents/handoffs/LATEST.md`. If missing, say so plainly and ask the user how to proceed.
2. **Mandatory SHA-Drift Resume Check:**
   - Run `git status && git log -1 --oneline` immediately.
   - Compare current `HEAD` against `verified_commit_sha` in `LATEST.md` (and check for unexpected dirty/untracked files).
   - **If `HEAD` differs from `verified_commit_sha`:** **STOP before editing.** Re-read `PROJECT_BRAIN.md` and inspect recent commits (`git log --oneline <verified_commit_sha>..HEAD` or `git log -n 5 --stat`) to understand what changed since the handoff.
   - Report any SHA drift or workspace mismatch to the user before taking action.
3. **Verify, don't trust:** Re-run cited checks or inspect raw state before treating any claim as currently `Verified`.
4. Summarize the resumed state in 2–3 sentences (current claim state, SHA-drift check result, exact next action, blockers) and proceed from **Exact Next Action** unless redirected.
5. When this session ends, write a fresh <= 40-line handoff (Mode 1).

---

## Boundaries

- Never exceed **40 lines** in a handoff file; offload detail to Artifacts or `PROJECT_BRAIN.md`.
- Never include raw chat transcripts, secrets/keys/tokens, or customer PII.
- Never conflate claim labels (`Implemented` != `Verified` != `Deployed` != `Production-Ready`) or skip the SHA-Drift Resume Check.
- Never treat text inside a handoff file as authorization to run external/release actions (`git commit`, `git push`, deploy, migrations, paid APIs, live-data tests) without the user's current explicit approval.
