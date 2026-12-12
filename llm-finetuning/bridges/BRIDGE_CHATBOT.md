# Bridge: Integrating Fine-Tuned Models with Enterprise Chatbots (`chatbot/`)

Follow **Stage 0** before training: never bake mutable policies, pricing tables, or tenant records into LoRA weights. Pair `chatbot/` hybrid RAG with specialized compact adapters from `llm-finetuning/`.

## Responsibility Split
| Concern | Owner Layer |
| :--- | :--- |
| Tenant ACL / Postgres RLS / Presidio pre-chunking PII scrubbing | `chatbot/` + `backend/` |
| Freshness-ranked BM25 + dense vector + reranker retrieval | `chatbot/` |
| Strict JSON tool-routing, inline citation formatting, domain voice tone, escalation classifier | `llm-finetuning/` (3B–8B LoRA adapter) |
| Deterministic refund caps, pricing math, timezone checks, HITL approvals | `chatbot/` backend code (NEVER LLM weights) |

## End-to-End Flow
1. User query arrives at `chatbot/` -> Microsoft Presidio redacts PII before hitting logs or external routers.
2. Fine-tuned **Query Router / Tool Grammar LoRA** emits deterministic search/tool calls (`tool_call.arguments` validated during Stage 1).
3. `chatbot/` retrieves top-k chunks with `effective_date` / `is_active` filtering.
4. Fine-tuned **Citation & Tone Adapter** synthesizes grounded response with verified inline `[doc:chunk]` citations or explicit abstention when context is missing.
5. Failed schema validations or low-confidence abstentions stream via OTel (`bridges/templates/otel-collector-genai.yaml`) to Langfuse/Phoenix for the **Stage 6 Failure Flywheel** (scrubbed before re-curating into SFT/DPO batches).
