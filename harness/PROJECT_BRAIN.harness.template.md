# PROJECT_BRAIN — Custom AI Agent Harness State

> Single factual index for this harness project. Keep concrete decisions, stack choices, verified commands, and protected boundaries updated here.

## 1. Identity & Chosen Baseline
- **Harness Name:** `[HARNESS_NAME]`
- **Primary Runtime Stack:** `[TypeScript (pi / opencode) | Rust (codex-rs / goose) | Python (OpenHands / PydanticAI)]`
- **Fork vs. Scratch Choice:** `[Fork of <repo> | Clean custom loop]`
- **Active Overlays:** `[coding-engine | personal-gateway | memory-tools | domain-packs | sandbox-ui | evals-self-improve]`

## 2. Commands & Verification Gates
- **Install / Build Command:** `[BUILD_CMD]`
- **Test / Lint / Typecheck Commands:** `[TEST_CMD]`, `[LINT_CMD]`, `[TYPECHECK_CMD]`
- **Eval Benchmark Command:** `[EVAL_CMD]`
- **Checkpoint Manifest:** `.harness/checkpoints.yml`

## 3. Architecture Decisions & Bounds
- **Core Loop Primitives:** `read`, `write`, `edit`, `bash`, `search`, `task`, `skill` (plus `steer()` / `followUp()` / tree sessions)
- **Compaction Strategy:** Trigger at `60–70%` context -> `.harness/progress.txt`, structured JSON task state, and `WHAT_NOT_TO_REREAD.md`
- **Sandbox & Secret Boundary:** `[apple/container | microsandbox | gondolin | e2b | openshell | pydantic/monty]` + zero raw secrets in context (`aquaman` / `createHttpHooks`)
- **Memory & Tool Discovery:** `[memfs | qmd | basic-memory | graphiti | mem0 | cognee]` + `[fastmcp BM25 | Code Mode | progressive SKILL.md]`

## 4. Protected Paths & Safety Constraints
- **Hooks & Security Gates (Never Bypass):** `[PreToolUse / can_use_tool scripts, .harness/checkpoints.yml]`
- **External Channels & Budgets (if Personal Gateway):** `[allowlisted sender IDs, quiet hours, daily cost cap]`
