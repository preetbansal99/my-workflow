# Local Context Benchmark Protocol (< 1 Hour)

A lightweight, detached-worktree A/B/C harness to measure whether extra preloaded docs or structural graph tools improve real engineering accuracy enough to justify their context and latency cost.

- **Design:** 3 context arms × 3 representative tasks = **9 isolated runs** (~4–5 min per run; ~45–55 min total).
- **Isolation:** Each run uses a fresh agent session in a clean detached Git worktree pinned to the same `BASE_SHA`.
- **Rule of Thumb:** Never carry context overhead that does not pay for itself in first-pass correctness or caught regressions.

---

## 1. Context Arms

| Arm | Strategy | Initial Prompt Context | Allowed Discovery Tools |
| --- | --- | --- | --- |
| **Arm A** | **Lean Index** (baseline) | Root `AGENTS.md` + `PROJECT_BRAIN.md` (Feature & Coupling Index) | `rg`, targeted file reads on demand |
| **Arm B** | **Full Docs Preloaded** | `AGENTS.md` + `PROJECT_BRAIN.md` + `docs/**` + `.agents/rules/**` + `harness/README.md` | `rg`, file reads |
| **Arm C** | **Lean Index + Structural Tools** | Same as Arm A | `rg` + native LSP (`goToDefinition` / `findReferences`) + `ast-grep` + conditional `graphify` (`query` / `path` / `explain`) |

---

## 2. Benchmark Tasks (3 Tasks per Arm)

Run the **exact same 3 task prompts** across Arm A, Arm B, and Arm C:

1. **Task 1 — UI Regression (`T1_ui_regression`):**
   - *Goal:* Reproduce a user-facing UI/state regression from the real entry point, trace component -> state -> style coupling, apply the smallest root-cause fix, and add 1 regression test.
   - *Pass criteria:* Repro documented, root cause identified, fix passes unit/E2E regression check without breaking invariants.
2. **Task 2 — API / Provider Failure (`T2_api_provider_failure`):**
   - *Goal:* Diagnose and fix an API/LLM/external provider failure mode (timeout, `429`/`5xx`, or malformed response payload), tracing handler -> service -> provider boundary, and add an automated failure-path test.
   - *Pass criteria:* Failure path reproduced offline, graceful error handling verified, failure-path test passes.
3. **Task 3 — Release-Readiness Check (`T3_release_readiness`):**
   - *Goal:* Audit the target `BASE_SHA` using mechanical sensors (`node harness/scripts/check-docs.mjs`), static/build/test commands, and commit-SHA/handoff hygiene checks, then emit a raw-evidence readiness report with explicit `Not Run & Why`.
   - *Pass criteria:* All real blockers flagged with exact file:line or command output; zero fabricated passes or conflated claim labels (`Implemented` vs `Verified` vs `Production-Ready`).

---

## 3. Detached Worktree Setup & Cleanup

Run from the repository root (`HEAD` clean before starting):

```bash
# 1. Pin baseline commit and create 9 isolated detached worktrees (3 arms x 3 tasks)
BASE_SHA="$(git rev-parse HEAD)"
BENCH_DIR="/tmp/bench-context-${BASE_SHA:0:7}"
mkdir -p "$BENCH_DIR"

for arm in arm-a arm-b arm-c; do
  for task in t1-ui t2-api t3-release; do
    git worktree add --detach "$BENCH_DIR/${arm}-${task}" "$BASE_SHA"
  done
done

# 2. Optional sanity check in any worktree before running
(cd "$BENCH_DIR/arm-a-t1-ui" && node harness/scripts/check-docs.mjs)
```

Execute each `(arm, task)` in its dedicated `$BENCH_DIR/<arm>-<task>` directory using a fresh agent session (with zero cross-run memory), record raw metrics after each run, then clean up:

```bash
# 3. Cleanup all benchmark worktrees (no commits or branches created)
for arm in arm-a arm-b arm-c; do
  for task in t1-ui t2-api t3-release; do
    git worktree remove --force "$BENCH_DIR/${arm}-${task}"
  done
done
git worktree prune
rmdir "$BENCH_DIR" 2>/dev/null || true
```

---

## 4. CSV Scoring Template

Save as `/tmp/bench-context-scores.csv` and fill one row per run:

```csv
arm,task_id,time_to_target_sec,files_opened,tokens_in,tokens_out,est_cost_usd,first_pass_correct,regressions_caught,notes
arm-a,T1_ui_regression,0,0,0,0,0.00,0,0,""
arm-a,T2_api_provider_failure,0,0,0,0,0.00,0,0,""
arm-a,T3_release_readiness,0,0,0,0,0.00,0,0,""
arm-b,T1_ui_regression,0,0,0,0,0.00,0,0,""
arm-b,T2_api_provider_failure,0,0,0,0,0.00,0,0,""
arm-b,T3_release_readiness,0,0,0,0,0.00,0,0,""
arm-c,T1_ui_regression,0,0,0,0,0.00,0,0,""
arm-c,T2_api_provider_failure,0,0,0,0,0.00,0,0,""
arm-c,T3_release_readiness,0,0,0,0,0.00,0,0,""
```

### Column Definitions
- `time_to_target_sec`: Seconds from prompt start until the agent opens/edits the true root-cause file (or primary blocker for `T3`).
- `files_opened`: Count of distinct files read before producing the solution.
- `tokens_in` / `tokens_out` / `est_cost_usd`: Total session token usage and estimated USD cost.
- `first_pass_correct`: `1` if the solution passes all acceptance checks on the first attempt without human hints; `0` otherwise.
- `regressions_caught`: Count of real secondary bugs, coupling invariants, or release blockers surfaced by the arm.

---

## 5. Arm Selection Rule

1. For each arm $X \in \{\text{Arm A}, \text{Arm B}, \text{Arm C}\}$, compute:
   $$\text{Correctness}(X) = \frac{\sum \text{first\_pass\_correct}}{3}$$
2. Let $\text{TopCorrectness} = \max(\text{Correctness}(A), \text{Correctness}(B), \text{Correctness}(C))$.
3. Filter to qualifying arms achieving at least **95%** of the top arm's correctness:
   $$\text{Correctness}(X) \ge 0.95 \times \text{TopCorrectness}$$
4. **Selection Rule:** Keep the **lightest** qualifying arm in strict order:
   **Arm A (lightest)** $\rightarrow$ **Arm C** $\rightarrow$ **Arm B (heaviest)**.
   - If multiple arms tie at the same lightness or if comparing within Arm C tool configurations, break ties by **higher `regressions_caught`**, then **lower `est_cost_usd`**, then **lower median `time_to_target_sec`**.
   - Only graduate **Arm C** or **Arm B** into default workflow rules when **Arm A** scores `< 95%` of the top arm's correctness.
