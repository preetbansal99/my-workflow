# Modular AI Agent Harness Engineering Workflow Kit

A 100% self-contained, zero-symlink kit for designing, scaffolding, hardening, and evaluating custom **AI Agent Harnesses** across Antigravity, Claude Code, Codex, OpenCode, Pi, Gemini CLI, and Cursor.

## Directory Layout

```text
harness/
├── README.md
├── PROJECT_BRAIN.harness.template.md
├── bootstrap-harness.sh              # Installs core/ + selected overlays into <target>/.agents/ (zero symlinks)
├── core/                             # Master <120-line AGENTS, loop/cache/hook rules, checkpoints, audit specs
├── coding-engine/                    # Fork vs. Scratch matrix, worktrees/beads, superpowers + TDD skills
├── personal-gateway/                 # Hermes/OpenClaw/ZeroClaw/OpenFang daemon, HEARTBEAT, cron, HAND.toml
├── memory-tools/                     # Tiered memory, 100+ tool Code Mode/BM25 routing, CE skills, find-skills
├── domain-packs/                     # Isolated subagent router for Marketing, SEO, Sales, Research & Browser
├── sandbox-ui/                       # MicroVMs, secret brokers, HITL hooks, Restate durability, TUI/AG-UI
└── evals-self-improve/               # Harbor/Promptfoo/Inspect evals, GEPA & autoresearch ratchet loop
```

## Quick Start

Bootstrap any target project with physical copies (zero symlinks; safe for standalone use):

```bash
# Minimal harness core + coding engine
./harness/bootstrap-harness.sh /path/to/my-harness --coding

# 24/7 personal gateway + memory/tool finder + sandbox/UI + evals
./harness/bootstrap-harness.sh /path/to/my-agent --gateway --memory --sandbox --evals

# Install ALL overlays
./harness/bootstrap-harness.sh /path/to/full-harness --all

# Preview without modifying target files
./harness/bootstrap-harness.sh /tmp/test-harness --all --dry-run
```

## What `bootstrap-harness.sh` Scaffolds
1. **`<target>/.agents/skills/`** — Physical copies of core harness skills + selected overlay `skills/`.
2. **`<target>/.agents/rules/` & `<target>/.agents/references/`** — Loop, prefix-cache, proactive compaction, deterministic gate rules, plus selected overlay `*_SPEC.md` architecture docs.
3. **`<target>/.agents/AGENTS.md` & `<target>/PROJECT_BRAIN.md`** — Copied cleanly from `AGENTS.harness.md` and `PROJECT_BRAIN.harness.template.md` (preserving existing `PROJECT_BRAIN.md` if present).
4. **`<target>/.harness/checkpoints.yml`** — Initialized from `core/checkpoints.template.yml` (plus overlay templates like `HEARTBEAT.md`, `CRON_JOBS.yaml`, `HAND.toml`, `mcp-servers.harness.template.json`, and `program.harness.md` when their matching overlays are enabled).

## Core Design Principles Encoded
- **Agent = Model + Harness:** Start with one cache-stable loop + 5–7 primitives; add modes via subagents or `SKILL.md` progressive loading without mutating prompt prefixes.
- **Mechanical Over Prose Security:** Never rely solely on prose `AGENTS.md` warnings—enforce sandboxes, secret brokers (`aquaman`, `gondolin`, `openshell`), `PreToolUse` / `can_use_tool` hooks, and `.harness/checkpoints.yml`.
- **Proactive Structured Compaction:** Offload outputs `> 4KB` and checkpoint `progress.txt`, JSON task state, and a "What NOT to Re-Read" list at `60–70%` context.
- **Trajectory-Gated Self-Improvement:** Use `program.harness.md` (`keep gains / discard regressions`) so skill and prompt updates only land when sandbox/trajectory evals measurably improve.
