---
name: boost
description: Deep-thinking, multi-perspective engineering mode combining architectural critique, adversarial bug hunting, security auditing, Ponytail minimalism, and strict verification.
---

# /boost — Deep Thinking & Multi-Perspective Rigor

Portable, stack-agnostic definition capturing the workflow executed after `/boost` is invoked.

> **Note for Antigravity IDE users:** `/boost` is built into Antigravity IDE natively. Keep this in `commands-library/boost/` as a portable blueprint (do not copy into `.agents/skills/` unless you intentionally want to override Antigravity's native `/boost`).

---

## Execution Protocol

### Phase 1: Deep Discovery & First-Principles Trace
1. Read all affected files end-to-end and trace every caller (`grep`), data flow, schema constraint, and failure path.
2. Identify hidden coupling: concurrency/race conditions, cache invalidation, auth/permission boundaries, and backward compatibility.

### Phase 2: Three-Perspective Stress Test
Evaluate the design or diff through three distinct lenses before finalizing:
1. **Senior Architect + Ponytail (`senior-reviewer` + `ponytail-review`):** Is there a simpler stdlib/native/1-line approach? Any scope creep or speculative abstraction?
2. **Adversarial Bug Hunter (`bug-hunter`):** What happens on `null`, empty collections, concurrent requests, timeouts, retries, or unmounted/stale state?
3. **Security Auditor (`auth-security`):** Are inputs validated at trust boundaries, actor IDs derived server-side, access policies enforced on all operations, and secrets isolated?

### Phase 3: Implementation & Strict Verification
1. Apply the cleanest minimal diff addressing the root cause.
2. Ensure tests cover **both** the primary success path and failure/edge paths (`test-writer`).
3. Run `[TYPECHECK_CMD]`, `[LINT_CMD]`, `[TEST_CMD]`, and `[BUILD_CMD]` after the final edit and report exact observed outputs before the Git Confirmation Gate.
