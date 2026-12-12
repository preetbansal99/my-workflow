---
name: prime-verifiers
description: Prime Intellect verifiers & RLVR environment workflow (AGENTS.md wrapper for building/testing deterministic RL environments).
---

# Prime Intellect Verifiers (`verifiers` / `prime-rl`)

See [AGENTS.md](./AGENTS.md) in this folder for upstream repo conventions (`uv run ruff check --fix .`, `uv run pytest tests/unit`, `uv run ty check verifiers`).

## When to Use
- Building deterministic, multi-turn RLVR environments (code execution, SQL sandboxes, tool-calling suites, agentic loops) with verifiable graders.
- Testing rollouts and reward functions locally BEFORE launching Dr. GRPO / DAPO / `verl` / `prime-rl` training.

## Core Checklist
1. Separate prompt generation, environment step execution (sandboxed, zero network when untrusted), and deterministic reward parser.
2. Verify format + correctness reward distributions on baseline model rollouts (`eval` mode) before RL updates so `std(reward) > 0` across difficulty tiers.
3. Log truncation rates (`</think>` / `max_tokens` hits) separately from correctness failures to avoid length collapse or silent truncation.
