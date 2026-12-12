# program.harness.md — Trajectory-Gated Self-Improvement Loop

> Template modeled on `hwchase17/autoresearch-agents` + `gepa-ai/gepa` for autonomous offline harness/skill optimization.

## 1. Objective & Fixed Evaluation Suite (DO NOT MODIFY DURING LOOP)
- **Target Metric:** Task Pass Rate (`>= baseline`) at fixed/lower token cost & turn count
- **Eval Command:** `${HARNESS_EVAL_CMD:-npx promptfoo eval && pytest evals/}`
- **Checkpoint Gate:** `.harness/checkpoints.yml` (all `required: true` checks must stay green)

## 2. Allowed Mutation Surface (One Change per Experiment)
You may edit ONLY:
- Target `SKILL.md` instructions or trigger descriptions
- Context compaction heuristics / tool router hints
- Candidate prompt instructions (never touch `tests/`, `evals/`, security hooks, or sandbox limits)

## 3. Iteration Loop (Keep Gains / Discard Regressions)
1. **Measure Baseline:** Run `Eval Command` cleanly and log `baseline_score`, `avg_turns`, `avg_tokens`, `cache_hit_pct` to `.harness/experiments.jsonl`.
2. **Hypothesize (1 Change):** Inspect the worst failing trajectory trace; identify ONE concrete failure mode (missing edge constraint, ambiguous trigger, noisy tool output).
3. **Mutate & Verify:** Apply the minimal edit on a dedicated git branch/worktree and re-run `Eval Command`.
4. **Strict Ratchet Decision:**
   - **KEEP** (commit) ONLY if `new_score > best_score` AND `required` deterministic gates pass AND `avg_tokens <= best_tokens * 1.05`.
   - **DISCARD** (`git checkout -- ...`) otherwise, recording the failure lesson in `.harness/experiments.jsonl` so the same hypothesis is never retried blindly.
5. Repeat until `max_experiments` reached or target threshold satisfied.
