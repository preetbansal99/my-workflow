# Chatbot Overlay — Python Enterprise (`python-enterprise`)

> Appended to `core/AGENTS.md` for Python backend enterprise chatbots, document-ACL RAG, compliance pipelines, and durable agents.

## 1. Default Python Runtime & Security Minimums
- **Orchestration Choices:**
  - **LangGraph (`langchain-ai/langgraph`)**: MUST pin **`langgraph-checkpoint-postgres >= 3.1.3`** (fixes CVE-2026-115883 checkpoint namespace isolation). Use `interrupt()` for deterministic HITL approvals and state time-travel replay for debugging/audits.
  - **PydanticAI (`pydantic/pydantic-ai`)**: Typed dependency injection + strict Pydantic output schemas, paired with **Temporal** or **DBOS (`dbos-inc/dbos-transact-py`)** for durable step recovery.
- **Deterministic Tool Idempotency:** Enforce `UNIQUE(run_id, idempotency_key)` backed by a deterministic `current_idempotency_key()` pattern (modeled on `avatar-runtime/avatar-engine` or `dbos-transact-py`) for every mutating tool call.

## 2. Document-Level RAG ACLs & Vector Filtering
- Model fine-grained document permissions (user/group/folder shares, workspace roles) in **OpenFGA** (`openfga/sample-stores`) or **SpiceDB** (`authzed/authzed-marketplace` `openfga-to-spicedb`).
- **Pre-Filter First + Recall Guard:**
  - Always pre-filter vector queries by `tenant_id` (enforced via Postgres RLS + vector metadata filter) AND authorized `document_id` / `acl_principals`.
  - **Watch HNSW Recall Cliffs & `$in` Limits:** When a user has access to thousands of documents or highly selective filters (`<5%` selectivity), avoid naive post-filtering or oversized `$in` arrays—use iterative/hybrid scan (`pgvector` `hnsw.iterative_scan = strict_order`, Qdrant `payload` ACL tenant indexing, or inverted ACL bitmaps + RRF BM25).

## 3. Guardrails, PII Scrubbing & Grounding
- **Ingestion & Egress PII:** Run **`microsoft/presidio`** BEFORE document chunking and BEFORE sending external LLM prompts.
- **Safety Guardrails:** Combine **`NVIDIA-NeMo/Guardrails`** (topical/rail policies) + **`meta-llama/PurpleLlama`** (**LlamaFirewall** / **Prompt Guard 2**) for injection detection. NEVER use archived `protectai/llm-guard` (EOL Jul 2026).
- **Span-Level Hallucination Verification:** Validate cited answers against retrieved chunks via **`KRLabsOrg/LettuceDetect`** before returning high-stakes policy/legal/financial claims.
