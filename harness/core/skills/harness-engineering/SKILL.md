---
name: harness-engineering
description: "Design, audit, and scaffold an AI Agent Harness around the invariant Agent = Model + Harness: cache-stable loop, deterministic hooks, sandboxing, MCP/skill hygiene, and verification checkpoints."
---

# Harness Engineering Core Skill

> Authored standalone fallback for the core harness design workflow (paired with `netresearch/agent-harness-skill`, `honzabilek4/agent-skills` `harness-scaffold`, and `muratcankoylan` `ce-harness-engineering`).

## Core Checklist
1. **Define the Invariant Boundary:** Separate what the LLM decides (planning, code/text synthesis, routing) from what deterministic code guarantees (`PreToolUse` hooks, sandboxes, secret proxies, tests/linters).
2. **Design the Prefix for KV Caching:** Fix system prompt, tool schemas (`type`, sorted properties), and static repo facts at the prefix; ban volatile timestamps/UUIDs from prefixes.
3. **Choose Minimal Core Tools + Progressive Discovery:** Start with 5–7 primitives (`read`, `write`, `edit`, `bash`, `search`, `task`, `skill`). For 15+ external MCP integrations, front-load BM25 tool search or Code Mode execution rather than dumping 100 schemas into context.
4. **Instrument Structured Compaction:** Save `progress.txt`, JSON task state, and a "What NOT to Re-Read" list to disk before 70% context utilization; offload outputs `> 4KB`.
5. **Verify Mechanically:** Wire `.harness/checkpoints.yml` (unit tests, secret scanner, cache stability, `SKILL.md` frontmatter validator, trajectory evals) as blocking exit/CI gates.
