---
trigger: model_decision
description: Conditional graph lookup via graphify-out/ ONLY for 50k-500k LOC multi-hop cross-module traces when explicitly needed or >500k LOC monorepos; skip for <50k LOC.
---

## graphify (Conditional Lookup)

Do NOT run `graphify` automatically on every codebase question. Choose lookup depth by repo size:

- **`<50k` LOC:** Default to `PROJECT_BRAIN.md` (Feature & Coupling Index) + `rg` + native LSP. Do NOT run `graphify` automatically.
- **`50k–500k` LOC:** Prefer native LSP / `ast-grep` outline first; use `graphify` only for multi-hop cross-module architecture traces when explicitly needed.
- **`>500k` LOC / monorepos:** Enable nested `AGENTS.md` + graph/repo-map indexing.

When `graphify` IS used and `graphify-out/graph.json` exists:
- Run `graphify query "<question>"` (CLI) or `query_graph` (MCP) first; use `graphify path "<A>" "<B>"` / `shortest_path` for relationships and `graphify explain "<concept>"` / `get_node` for focused concepts. These return a scoped subgraph, usually smaller than `GRAPH_REPORT.md` or raw grep output.
- If `graphify-out/wiki/index.md` exists, navigate it instead of reading raw files.
- Read `graphify-out/GRAPH_REPORT.md` only for broad architecture review or when `query`/`path`/`explain` do not surface enough context.
- After modifying code files in a session using `graphify`, run `graphify update .` to keep the graph current (AST-only, no API cost).
