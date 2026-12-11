---
name: plan
description: Produce a concrete, file-level technical implementation plan with architecture decisions, risk checks, and verification commands before making edits.
---

# /plan — Structured Implementation Planning

Portable, stack-agnostic definition capturing the full workflow after `/plan` is invoked.

> **Note for Antigravity IDE users:** `/plan` is built into Antigravity IDE natively. Keep this in `commands-library/plan/` as a portable blueprint (do not copy into `.agents/skills/` unless you intentionally want to override Antigravity's native `/plan`).

---

## Execution Protocol

### Phase 1: Read-Only Discovery
1. Check `PROJECT_BRAIN.md` constraints, protected/do-not-touch items, and rejected approaches.
2. Trace existing implementations and all callers (`grep`) of any function, schema, store, or endpoint to be modified.
3. Apply the **Ponytail Ladder** (YAGNI → reuse existing repo code → stdlib → native DB/platform constraints → installed deps only → minimal diff).

### Phase 2: Draft the Atomic Plan
Produce a concrete, file-level plan (no vague phrases like "update related files" or "handle edge cases"):

```markdown
IMPLEMENTATION PLAN
═══════════════════════════════════════════
Goal: [one-sentence goal]
Complexity: [small (1–3 files) | medium (4–10 files) | large (10+ files)]

## Pre-Conditions & Protected Files Check
- [Required state / env / migration prerequisites]
- Protected files touched: [None | ⚠️ exact path + justification]

## Ordered Steps
1. [CREATE | MODIFY | DELETE] `[exact/file/path]`
   - Changes: [exact symbols, signatures, schema/API behavior]
   - Depends on: [none | Step N]
2. [...]

## Architecture Decision (if non-trivial choice)
- Chosen: [approach] | Rejected alternatives: [why]

## Risks & Rollback
- [Risk + mitigation / migration rollback note]

## Verification Commands
- `[TYPECHECK_CMD]`
- `[LINT_CMD]`
- `[TEST_CMD]`
- `[BUILD_CMD]`
═══════════════════════════════════════════
Awaiting approval ("go" / "approved") before editing.
```

### Phase 3: Mandatory Plan Gate
**HALT AND WAIT** for explicit user confirmation before writing or modifying any code. (If major ambiguities block an atomic plan, recommend `/grill-me` first.)
