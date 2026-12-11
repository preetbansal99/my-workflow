---
name: learn
description: Persist a user correction, architectural invariant, or hard-won setup discovery into PROJECT_BRAIN.md, workspace rules, or skills so it carries forward to future tasks.
---

# /learn — Persistent Rule & Memory Capture

Portable, stack-agnostic definition capturing the workflow executed after `/learn` is invoked.

> **Note for Antigravity IDE users:** `/learn` is built into Antigravity IDE natively. Keep this in `commands-library/learn/` as a portable blueprint (do not copy into `.agents/skills/` unless you intentionally want to override Antigravity's native `/learn`).

---

## Execution Protocol

### Phase 1: Distill the Lesson
Extract the exact reusable takeaway:
- **Trigger / Context:** When does this rule apply?
- **Invariant / Action:** What MUST or MUST NOT happen?
- **Why:** What bug, outage, or user correction motivated it?

### Phase 2: Route to the Canonical Target
Pick the single most appropriate location (avoid duplicating the same rule across multiple files):
- **Project-specific architecture, schema, protected files, or rejected approaches** → `PROJECT_BRAIN.md`
- **Project-wide always-on engineering/safety rule** → `.agents/AGENTS.md` or `.agents/rules/*.md`
- **Specialist agent behavior or checklist** → `.agents/skills/<agent-name>/SKILL.md` (and check `agent-manager` cross-references if roster/handoffs change)

### Phase 3: Propose & Confirm
Present the exact target file path and proposed diff to the user, and wait for confirmation before writing.
