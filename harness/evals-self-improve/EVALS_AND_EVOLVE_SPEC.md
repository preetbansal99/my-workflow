# Evaluation, Benchmarks & Trajectory-Gated Self-Improvement Spec

> A self-improving harness NEVER modifies prompts or skills blindly: every mutation must pass deterministic benchmarks and trajectory regression checks before promotion.

## 1. Multi-Tier Harness Evaluation Stack

| Tier | Tools & Frameworks | What It Measures |
| --- | --- | --- |
| **1. Sandbox & Coding Benchmarks** | **`harbor-framework/harbor`**, **`terminal-bench`**, **`UKGovernmentBEIS/inspect_ai`** | Real container task completion, patch correctness, and security containment |
| **2. Trajectory & Step Grading** | **`langchain-ai/agentevals`**, **`langchain-ai/openevals`**, **`promptfoo/promptfoo`** | Tool selection accuracy, trajectory efficiency, zero secret leaks, and cache hit stability |
| **3. Skill CI Regression** | **`olaservo/skilljack-evals`**, **`aws-samples/sample-agent-skill-eval`**, **`benchflow-ai/skillsbench`** | Skill trigger precision/recall, valid YAML frontmatter, instruction adherence, A/B lift vs baseline |

## 2. Automated Prompt, Skill & Harness Optimization
- **GEPA Prompt/Program Optimizer (`gepa-ai/gepa` + `dspy-gepa-optimizer`):** Mutate prompts and structured modules using reflective natural-language error traces from failed trajectories rather than blind random search.
- **Autoresearch Keep/Discard Loop (`hwchase17/autoresearch-agents`):**
  1. Read `program.harness.md` defining the target metric, mutable surface (`SKILL.md` / prompt / router config), and immutable eval suite.
  2. Propose ONE isolated mutation per iteration.
  3. Execute full benchmark + trajectory eval inside an isolated sandbox/worktree.
  4. **Strict ratchet rule:** Keep the mutation in git ONLY if primary score improves (`> baseline`) AND zero safety/latency/cost guardrails regress; otherwise `git reset`/discard immediately and log why it failed.
