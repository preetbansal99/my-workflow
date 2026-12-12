# Memory, Dynamic Tool Discovery & Protocol Specification

> Design multi-tier agent memory and scale beyond 100+ tools without drowning the context window or breaking KV prompt prefix caches.

## 1. Tiered Memory Matrix

Choose the lowest-complexity memory tier that satisfies your recall requirements:

| Tier | Reference Pattern | Best For | Key Mechanism |
| --- | --- | --- | --- |
| **Git / Markdown `/memfs`** | **`letta-ai/letta-code`** | Coding harnesses & auditable human-editable prefs | Structured Markdown files under `/memfs/` tracked with git diffs |
| **Wikilink Knowledge Vault** | **`basicmachines-co/basic-memory`** | Cross-session notes & Obsidian/Markdown knowledge graphs | Semantic Markdown + `[[wikilink]]` relational traversal via MCP |
| **Local Hybrid Search** | **`tobi/qmd`** | Offline/local codebase & doc search (`<50ms`) | Local BM25 + dense vector embeddings + RRF reranking |
| **Single-Pass Fact Extraction** | **`mem0ai/mem0`** | Per-user preferences & lightweight CRM memory | Async background fact extraction/dedup (`add/update/delete`) |
| **Temporal Knowledge Graph** | **`getzep/graphiti`** | Time-varying org facts, entities & invalidated policies | Bi-temporal edges tracking when facts became true or superseded |
| **Zero-API-Key Local Graph** | **`topoteretes/cognee`** | Privacy-strict local graph-RAG pipelines | Local graph + vector construction without cloud graph dependencies |

## 2. Solving 100+ Tool Bloat (Keep the Prefix Fixed)

Dumping 100 MCP tool schemas into the prompt wastes 30k–80k tokens and degrades tool selection accuracy. Use one or more of these three patterns:

1. **MCP Tool Search Routers (Dynamic Discovery):**
   - **`PrefectHQ/fastmcp` (`BM25SearchTransform()`):** Expose only 2 meta-tools (`search_tools`, `call_tool`) so BM25 resolves the exact subset needed per turn.
   - **`samanhappy/mcphub` / `Brusdeylins/mcp-funnel`:** Aggregate multiple downstream MCP servers behind one filtered router.
2. **Code Mode (Programmatic Tool Calling):**
   - **`cloudflare/agents` (`@cloudflare/codemode`), `NecmiKural/mcp-code-mode`, `pydantic/monty`:** Expose a sandboxed code runner + typed tool SDK instead of individual JSON schemas; the model composes multi-step loops, joins, and filtering inside a single script execution.
3. **3-Stage Progressive `SKILL.md` Loading:**
   - Standard **`agentskills/agentskills`** / **`vercel-labs/skills`** pattern: Stage 1 keeps only `(name, description)` in index (~100 tokens total); Stage 2 loads the single matched `SKILL.md`; Stage 3 reads `references/` or runs bundled `scripts/` strictly on demand.

## 3. Agent Interoperability Protocols
- **IDE ↔ Agent (`ACP`):** **`agentclientprotocol/agent-client-protocol`** for standardized editor/IDE streaming, diff previews, and permission prompts.
- **Agent ↔ Agent (`A2A`):** **`a2aproject/A2A`** Agent Cards & task streams for delegating across separate remote agent services.

## 4. Procedural Skill Crystallization Loop
Turn repeated successful multi-step trajectories into reusable skills automatically (paired with `harness-evolve`, `sudokrang/aceforge`, and `zilliztech/memsearch`):
- Detect recurring multi-tool sequences with high success -> synthesize candidate `SKILL.md` -> validate in `sandbox-ui` / `skill-eval` CI gate -> promote only when trajectory metrics improve without regression.
