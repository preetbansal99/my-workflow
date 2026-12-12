# Coding Engine Specification (Fork vs. Scratch & Parallel Isolation)

> Use this spec when configuring the Coding Engine overlay of a custom AI Agent Harness.

## 1. Fork vs. Scratch Decision Matrix

Choose an existing battle-tested foundation before building custom agent plumbing from zero:

| Runtime | Reference Baseline | When to Fork / Embed | Key Primitives Included |
| --- | --- | --- | --- |
| **TypeScript (Minimal)** | **`earendil-works/pi`** | Want the cleanest minimal loop (`steer`, `followUp`, tree JSONL sessions, zero bloat) | Single loop, 4–5 tools, branching DAG sessions, SDK embedding |
| **TypeScript (Full App)** | **`anomalyco/opencode`** | Need full TUI + desktop server, client/server split, `TaskTool` + `SkillTool` | Client-server RPC, TUI/web, multi-provider auth, MCP + `SkillTool` |
| **Rust (High Isolation)** | **`openai/codex`** (`codex-rs`) | Want native speed, JSON-RPC `app-server`, exact `apply_patch`, OS sandbox | Seatbelt/Landlock/seccomp sandbox, `codex-rs` JSON-RPC protocol |
| **Rust (MCP + Recipes)** | **`block/goose`** | Want MCP-first extensions and reusable YAML Recipes (`sub_recipes`) | MCP extension host, declarative YAML recipe orchestration |
| **Python (Sandboxed)** | **`OpenHands/software-agent-sdk`** + **`Aider-AI/aider`** | Need local/remote sandbox parity + AST repo understanding | `LocalConversation`/`RemoteConversation` + `repomap.py` (tree-sitter + PageRank) |

## 2. Core Coding Tool Contract
- **Minimum Coding Primitives:** `read` (line-ranged), `write`, `edit` (or `apply_patch`), `bash` (sandboxed), `grep`/`find`, `subagent`, `skill`.
- **Repo Mapping:** For large codebases (`> 500` files), index symbol definitions + call-graph PageRank (`Aider-AI/aider` `repomap.py` pattern or AST graph) outside context and inject a compact `< 2k` token map before searching blindly.
- **TDD & Review Discipline:** Enforce `brainstorming` → `writing-plans` → `using-git-worktrees` → `test-driven-development` → `verification-before-completion` → `finishing-a-development-branch` (`obra/superpowers` workflow).

## 3. Parallel Multi-Agent Coding & Git-Backed Ledgers
- **Git Worktree Isolation:** Never let two editing subagents write to the same working tree simultaneously. Give each implementer an isolated `git worktree` (pattern: **`ComposioHQ/agent-orchestrator`**, `using-git-worktrees`).
- **Git-Backed Task Ledgers:** Coordinate swarms of coding workers cleanly with **`gastownhall/gastown` + `beads`** (git-tracked atomic task DAGs, conflict-free work claims, and deterministic handoff state on disk rather than fragile in-memory chat logs).
- **Mandatory Merge Verification:** A branch/worktree is ineligible for merge until unit tests, typechecks, lint, and `verification-before-completion` pass after the final edit.
