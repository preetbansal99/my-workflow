# Chatbot Production Guardrails (Always-On)

> Non-negotiable engineering rules for every enterprise company chatbot built with this workflow kit.

## 1. LLM as Router — Deterministic Code for Business Logic
- **NEVER rely on system prompts to enforce business math or authorization.**
- Enforce all refund caps, discount/pricing calculations, timezone/SLA math, lead scoring rules, order ownership checks, and tenant authorization strictly inside typed backend handlers/services.
- The LLM proposes intent + structured parameters; backend code validates schemas, queries authorized state, checks policy limits, and executes or triggers HITL approval.

## 2. Pre-Chunking PII Redaction
- **ALWAYS run Microsoft Presidio (`microsoft/presidio`) BEFORE document chunking and BEFORE sending user transcripts to external LLMs.**
- Why: Redacting after chunking splits names, emails, SSNs, or account numbers across chunk edges and leaks fragments into embeddings and vector indexes.
- Tokenize/mask sensitive PII consistently during ingestion and before gateway egress unless a compliant private deployment explicitly authorizes raw processing.

## 3. Hybrid RAG + Freshness Metadata + Verified Citations
- **Hybrid Retrieval + Reranking:** Always combine **BM25 + dense vector search (Reciprocal Rank Fusion / RRF)** followed by a cross-encoder reranker (`AnswerDotAI/rerankers`, BGE, or hosted reranker). Never rely solely on naive cosine vector similarity for enterprise docs (exact SKUs, error codes, legal clauses require lexical BM25).
- **Freshness & Effective-Date Filtering:** Attach `effective_date`, `version`, and `is_active` metadata to every ingested chunk. Filter queries against `is_active = true` and current effective dates so superseded fee schedules, old pricing PDFs, or deprecated SOPs can NEVER outrank current policies.
- **Verified Inline Citations:** Instruct and enforce inline citations linked strictly to retrieved chunk IDs/URLs. Run span-level hallucination verification (e.g., `KRLabsOrg/LettuceDetect`) on high-stakes responses.

## 4. Progressive `SKILL.md` Injection & Prefix Caching
- **On-Demand Skill Loading:** Keep the base system prompt minimal and load domain/SOP `SKILL.md` snippets **only on trigger/intent match** (reduces support token volume by 60–80%).
- **KV / Prefix Cache Preservation:** Keep static instructions and JSON tool definitions strictly at the **start (prefix)** of every request; place dynamic user context, retrieved RAG chunks, and progressive skill snippets **after** the cacheable prefix.
- **No Dynamic Per-Prompt Model Hopping:** Do NOT switch models mid-conversation or route every turn dynamically across different LLMs, as model hopping invalidates provider prefix caches. Use fixed per-workflow model selection + reasoning-effort tuning instead.

## 5. Multi-Tenant Isolation (Shared Postgres + RLS + Vector Filtering)
- Store multi-tenant application tables in a shared PostgreSQL database with `tenant_id` on every table.
- Enable **`ENABLE ROW LEVEL SECURITY`** AND **`FORCE ROW LEVEL SECURITY`** on every tenant-scoped table, enforced per request transaction via middleware:
  ```sql
  SET LOCAL app.current_tenant_id = '<verified-tenant-uuid>';
  ```
- Validate RLS policies automatically in CI using **`pgrls/pgrls`** (never ship unverified tenant policies).
- Always apply mandatory backend `tenant_id` filters on shared vector indexes (`pgvector` / `Qdrant`), never trusting client-supplied `tenant_id` values.

## 6. Two-Layer Rate Limiting, AI Gateway & Metering
- Route **100% of external LLM calls** through a self-hosted AI gateway:
  - **Preferred:** **`maximhq/bifrost`** (`< 200µs` Go proxy overhead)
  - **Alternatives:** `Portkey-AI/gateway` or `BerriAI/litellm >= 1.83.7`
- **Enforce Two Rate-Limit Layers:**
  - **Layer 1 (Edge/Tenant):** Strict per-tenant and per-IP/session token + request buckets in Redis.
  - **Layer 2 (Provider Upstream):** Shared upstream provider quota circuit breakers, fallbacks, and backoff.
- **Metering:** Emit immutable token/cost/channel usage events via **`openmeterio/openmeter`** or **`RishavTiwari25/tollgate`**.

## 7. Hard Ban on Archived & EOL Dependencies (as of Dec 2026)
NEVER scaffold new projects or dependencies with these archived/deprecated packages:
- **`Chainlit/chainlit`** (archived Oct 2026) -> Use `assistant-ui`, `CopilotKit`, or `vercel/streamdown`
- **`protectai/llm-guard`** (archived Jul 2026) -> Use `NVIDIA-NeMo/Guardrails`, `microsoft/presidio`, and `LlamaFirewall` / `Prompt Guard 2`
- **`vercel/ai-elements`** (deprecated Nov 2026 into `shadcn/ui`) -> Use `shadcn/ui` AI primitives or `assistant-ui`
- **`@stripe/mcp`** (legacy package) -> Use hosted **`https://mcp.stripe.com`**
- **`salesforcecli/mcp`** (EOL Nov 2026) -> Use **`forcedotcom/sf-skills`**
- **`obra/superpowers-skills`** (archived) -> Use curated skills in this kit
