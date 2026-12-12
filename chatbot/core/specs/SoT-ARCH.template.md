# SoT-ARCH — Enterprise Chatbot Architecture Source of Truth

> Keep architectural decisions concise and authoritative here instead of bloating `AGENTS.md`.

## 1. Product Scope, Tenants & Runtime Topology
- **Primary Stack:** `ts-saas` (AI SDK v6/v7 / Mastra / assistant-ui / AG-UI) | `python-enterprise` (LangGraph >= 3.1.3 / PydanticAI)
- **Channels Enabled:** Web App / Embeddable Widget | WhatsApp Cloud API | Slack | Microsoft Teams | Email | Voice / SIP
- **Latency Budgets:** `< 3s` end-to-end streaming first-token (text); `< 800ms` median voice-to-voice (phone bots)

## 2. LLM Gateway, Routing & Caching Topology
- **Self-Hosted Gateway:** `maximhq/bifrost` (preferred `<200µs` Go overhead) | `Portkey-AI/gateway` | `BerriAI/litellm >= 1.83.7`
- **Model Pinning & Cache Discipline:** Fixed per-workflow model selection + reasoning-effort tuning; static system prompt + tool schemas placed strictly at prefix for KV/prefix cache hit rate
- **Rate Limiting & Metering:**
  - **Layer 1:** Per-tenant token/RPM buckets (Redis)
  - **Layer 2:** Shared upstream provider quota circuit breakers
  - **Metering:** `openmeterio/openmeter` or `RishavTiwari25/tollgate`

## 3. Multi-Tenant Postgres & Vector Store Isolation
- **Primary DB:** Shared PostgreSQL (`pgvector` + `ParadeDB` BM25) with `tenant_id` on every table
- **Isolation Enforcement:** `ENABLE ROW LEVEL SECURITY` + `FORCE ROW LEVEL SECURITY` + `SET LOCAL app.current_tenant_id = ...` middleware, linted in CI with `pgrls/pgrls`
- **Document-Level ACLs:** Pre-filter by `tenant_id` and ACL principals (`OpenFGA` / `SpiceDB` where document sharing is fine-grained), guarding against HNSW filtered-ANN recall cliffs

## 4. Observability & Durable Execution
- **Tracing:** OpenTelemetry GenAI semantic conventions -> Langfuse / Arize Phoenix
- **Durability / Checkpointing:** Restate / Inngest (TypeScript) or `langgraph-checkpoint-postgres >= 3.1.3` / DBOS / Temporal (Python)
