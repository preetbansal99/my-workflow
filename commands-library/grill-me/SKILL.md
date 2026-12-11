---
name: grill-me
description: Align on a plan through a focused, interactive decision-tree interview to resolve open design, architecture, scope, and edge-case questions before writing code.
---

# /grill-me — Interactive Design & Decision Interview

Portable, stack-agnostic definition capturing the full workflow after `/grill-me` is invoked.

> **Note for Antigravity IDE users:** `/grill-me` is built into Antigravity IDE natively. Keep this in `commands-library/grill-me/` as a portable blueprint (do not copy into `.agents/skills/` unless you intentionally want to override Antigravity's native `/grill-me`).

---

## Core Mandate

Never assume unstated requirements. Walk every open branch of the decision tree with the user until zero material ambiguity remains—while never asking questions the codebase or `PROJECT_BRAIN.md` already answers.

---

## Execution Protocol

### Phase 1: Silent Context Reconnaissance (No User Questions Yet)
1. Read `PROJECT_BRAIN.md` (or request a Task Briefing) and inspect relevant files/callers (`grep`).
2. Build an internal **Decision Tree** of open questions across 5 dimensions:
   - **Scope & YAGNI:** What is explicitly in-scope vs. out-of-scope? Can we cut complexity?
   - **Data & Schema:** Ownership, migrations, nullability, backward compatibility, constraints.
   - **API & Contracts:** Auth boundaries, rate limits, error codes, sync vs. async behavior.
   - **UX & Failure States:** Loading, empty, error, permission-denied, mobile/dark-mode behavior.
   - **Operational & Safety:** Rollback plan, protected files, resource/budget limits.

### Phase 2: Branch-by-Branch Interview
1. Present **2–5 high-leverage questions per round** (never a 20-question wall of text).
2. For bounded choices, use structured options with a **(Recommended)** default and a 1-line trade-off rationale.
3. Whenever an answer opens a downstream dependency (e.g., choosing async jobs introduces retry/idempotency questions), drill into that branch next before moving on.
4. Keep track of settled choices so you never re-ask an answered question.

### Phase 3: Decision Register Lock
Once all branches are resolved, output a concise **Decision Register** and wait for confirmation to proceed to `/plan`, `/task`, or `/teamwork`:

```markdown
DECISION REGISTER
═══════════════════════════════════════════
Goal: [one-sentence goal]

Locked Decisions:
1. [Decision area]: [chosen option] — [rationale]
2. [Decision area]: [chosen option] — [rationale]

Explicit Non-Goals (YAGNI Cuts):
- [deferred/excluded item 1]

Open Risks / Constraints:
- [protected files, migration notes, or limits]
═══════════════════════════════════════════
Ready to proceed with /plan, /task, or /teamwork?
```
