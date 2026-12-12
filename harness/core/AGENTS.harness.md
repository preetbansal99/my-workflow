# Agent Harness Engineering — Master Instructions

> Core invariant: **Agent = Model + Harness**. The model provides reasoning; the harness provides the cache-stable loop, tools, memory, sandboxing, hooks, UI/control plane, and deterministic verification gates.

## 1. 5-Phase Harness Build Loop
Execute every harness build or major upgrade through these five gated phases (never skip Phase 1 or Phase 4):

1. **Phase 1 — Intention & Stack Gate:**
   - Choose runtime stack (TypeScript / Rust / Python) and **Fork vs. Scratch** baseline (see `coding-engine/CODING_ENGINE_SPEC.md`).
   - Confirm deployment target (Local CLI/TUI, 24/7 Gateway Daemon, Web/Control Plane, or Hybrid) and write `PROJECT_BRAIN.md`. **HALT AND WAIT for user `go`.**
2. **Phase 2 — Core Loop & Cache-Stable Prefix Design:**
   - Design ONE cache-stable agent loop with 5–7 core primitives (`read`, `write`, `edit`, `bash`, `search`, `task/subagent`, `skill`).
   - Fix static system instructions + JSON tool schemas at the prompt prefix (zero timestamps/volatile state in prefix). Wire `steer()`, `followUp()`, and tree/branching session persistence.
3. **Phase 3 — Pluggable Overlays & Subagent Isolation:**
   - Enable only the overlays needed for the project (Coding Engine, 24/7 Personal Gateway, Memory & Dynamic Tool Finder, Domain Packs, Control Plane). Keep `SKILL.md` progressive (3-stage load) or route via Code Mode / BM25 MCP search to prevent 100+ tool context bloat.
4. **Phase 4 — Sandboxing, Secret Brokering & Deterministic Hooks:**
   - Enforce security and invariants mechanically (`PreToolUse`, `can_use_tool`, OS/microVM sandboxes, secret-brokering HTTP proxies), NEVER solely as prose instructions in `AGENTS.md`.
5. **Phase 5 — Trajectory Eval & Regression Gate:**
   - Configure `.harness/checkpoints.yml` and run sandbox benchmarks, trajectory graders, `SKILL.md` validation, and cache-hit/secret checks before shipping or iterating with `program.harness.md`.

## 2. Overlay Index (Load Only What This Task Needs)

| Overlay | Purpose | Spec to Read |
| --- | --- | --- |
| **Core Rules** | Single loop, prefix cache, structured compaction, hooks | `core/rules/{harness-loop,cache-and-compaction,deterministic-gates}.md` |
| **Coding Engine** | TS/Rust/Python fork matrix, worktrees, ledgers, TDD gates | `coding-engine/CODING_ENGINE_SPEC.md` |
| **Personal Gateway** | 24/7 multi-channel daemon, `HEARTBEAT.md`, cron, `HAND.toml` | `personal-gateway/PERSONAL_GATEWAY_SPEC.md` |
| **Memory & Tools** | Tiered memory, Code Mode, MCP BM25 discovery, ACP/A2A | `memory-tools/MEMORY_AND_TOOLS_SPEC.md` |
| **Domain Packs** | Isolated subagent routing for Marketing/SEO/Sales/Research/Browser | `domain-packs/DOMAIN_ROUTER_SPEC.md` |
| **Sandbox & UI** | MicroVMs, secret brokers, HITL hooks, durable runtimes, TUI/Web UI | `sandbox-ui/SANDBOX_AND_SECURITY_SPEC.md`, `UI_AND_CONTROL_PLANE_SPEC.md` |
| **Evals & Evolve** | Sandbox evals, trajectory checks, GEPA / `autoresearch` loop | `evals-self-improve/EVALS_AND_EVOLVE_SPEC.md` |

## 3. Non-Negotiable Operational Rules
- Do NOT mutate the system prompt prefix or add/remove tool schemas mid-loop; switch capabilities via mode flags or isolated subagents.
- Never trust unverified prose rules for secrets, permissions, or destructiveness—wire deterministic hooks and OS/VM sandboxes.
- Offload tool outputs `> 4KB` to disk with file pointers; compact proactively at `60–70%` context utilization.
