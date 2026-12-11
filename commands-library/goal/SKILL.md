---
name: goal
description: Long-horizon autonomous execution loop that persists state, iterates through build/test/fix cycles until every acceptance criterion is verified, and halts only on true blockers or the Git Confirmation Gate.
---

# /goal — Persistent Autonomous Goal Loop

Portable, stack-agnostic definition capturing the workflow executed after `/goal` is invoked.

> **Note for Antigravity IDE users:** `/goal` is built into Antigravity IDE natively. Keep this in `commands-library/goal/` as a portable blueprint (do not copy into `.agents/skills/` unless you intentionally want to override Antigravity's native `/goal`).

---

## Execution Protocol

### Phase 1: Lock Goal & Acceptance Criteria
1. Restate the user's objective into concrete, verifiable **Acceptance Criteria** (`AC-1..AC-n`).
2. Read `PROJECT_BRAIN.md` and inspect affected files/callers so constraints and protected files are respected throughout the run.
3. Break the work into ordered milestones (`M1..Mn`) with zero speculative scope creep.

### Phase 2: Autonomous Build → Verify → Fix Loop
For each milestone:
1. **Implement** the minimal root-cause change following `.agents/rules/ponytail.md` (`full` mode).
2. **Verify immediately** with real commands (`[TYPECHECK_CMD]`, `[LINT_CMD]`, `[TEST_CMD]`, `[BUILD_CMD]`).
3. **Self-heal on failure:** Diagnose root cause (never suppress tests, never relax assertions, never fake mocks), fix, and re-run verification.
4. Track progress across iterations (update checklist via `update_steps` or scratch checkpoint notes if long-running).

### Phase 3: Final Convergence Audit
Before reporting completion:
- Re-run the **full** verification suite after the final edit (not a stale earlier run).
- If `graphify-out/` exists and code changed, run `graphify update .`.
- Cross-check every `AC-1..AC-n` against observed tool output (never claim unverified passes).

### When to Stop Early (Only Valid Exit Reasons)
1. **Blocked on external dependency/secret/CAPTCHA/destructive DB confirmation** — report exact blocker and options.
2. **All Acceptance Criteria verified** — present final diff summary, test evidence, and the **mandatory Git Confirmation Gate** before any `git add`, `git commit`, or `git push`.
