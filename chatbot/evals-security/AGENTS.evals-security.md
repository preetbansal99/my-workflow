# Chatbot Overlay — Evals, Red-Teaming & Observability (`evals-security`)

> Appended to `core/AGENTS.md`. Enforces the mandatory 4-tier eval, red-teaming, RLS linting, and OpenTelemetry tracing release gate.

## Mandatory 4-Tier Release Gate
Never merge prompt edits, model changes, tool schemas, or RAG chunking/retrieval updates without passing all four tiers:

### Tier 1 — Golden Dataset & RAG Triad Evals
- Tools: **`Promptfoo`**, **`confident-ai/deepeval`**, and **`vibrantlabsai/ragas`**.
- Gate metrics: Faithfulness / Groundedness `>= 0.90`, Answer Relevance `>= 0.85`, Context Recall `>= 0.85`, valid citation IDs, and deterministic refusal on superseded/out-of-scope topics.

### Tier 2 — Multi-Turn Synthetic User Simulation
- Tools: **`langwatch/scenario`** (`UserSimulatorAgent` wrapped in deterministic `@scenario.cache`) + strict tool-call assertions.
- Verify multi-turn intent clarification, idempotency locks on retry, HITL approval handoff payloads, and zero double-execution bugs.

### Tier 3 — Adversarial Red-Teaming & Tenant Isolation
- Tools: **`Promptfoo Red Team`**, **`deepeval.red_team`**, **`NVIDIA/garak`**, **`microsoft/PyRIT`** (Crescendo multi-turn jailbreaks), **`@promptfoo/evil-mcp-server`** (MCP tool-poisoning simulation), and **`pgrls/pgrls`** (PostgreSQL RLS policy static lint).
- Required probes: indirect prompt injection inside retrieved chunks, cross-tenant exfiltration, PII leakage, refund-cap bypass attempts, and malicious external MCP tool descriptions.

### Tier 4 — OpenTelemetry GenAI Tracing & Continuous Production Eval
- Emit spans using **`open-telemetry/semantic-conventions-genai`** (`gen_ai.system`, `gen_ai.request.model`, `gen_ai.usage.*`, retrieval latency, cache read/write tokens).
- Export to **`langfuse/langfuse`** or **`Arize-ai/phoenix`**, wired to production hallucination alerts (`LettuceDetect`) and weekly regression curation from real escalated chats.
