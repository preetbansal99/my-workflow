# Enterprise Company Chatbot Workflow — Core AGENTS Instructions

> **Single-Source-of-Truth Rule:** Keep ONE authoritative `AGENTS.md` (`.agents/AGENTS.md` or root `AGENTS.md`). If a tool expects `CLAUDE.md`, create a minimal `CLAUDE.md` containing `@.agents/AGENTS.md` (or `@AGENTS.md`) instead of duplicating instructions.

## 1. Mandatory Loop Mode Pipeline (Phases 1–5)
Every non-trivial feature, prompt/RAG pipeline change, or integration follows `.agents/rules/loop-mode.md`, `.agents/rules/ponytail.md` (`full` mode), `.agents/rules/graphify.md`, `.agents/rules/chatbot-production-guardrails.md`, and `.agents/rules/chatbot-compliance-checklist.md`:

1. **Phase 1 — Spec & Architecture Intention Gate:** Run `brain-reader` on `PROJECT_BRAIN.md` + `docs/specs/*.md`, produce the Task Briefing and vertical-slice plan, and **HALT AND WAIT for explicit user approval (`go`)** before touching code.
2. **Phase 2 — Ingestion, RLS Schema & UI Review:** Finalize `docs/specs/KNOWLEDGE-INGESTION-SPEC.md` (Presidio pre-chunking redaction, hybrid BM25+dense RRF, effective-date metadata), `docs/specs/TOOLS-AND-HITL-POLICY.md` (deterministic backend limits + idempotency), and chat UI/voice UX specs, then **HALT for approval** before implementation.
3. **Phase 3 — Vertical-Slice Build:** Implement end-to-end slices (schema + RLS policies + gateway routing + ingestion/tools + UI/channel adapters + unit tests). Verify infrastructure cleanly via `docker-compose.infra.yml`.
4. **Phase 4 — Eval, Red-Team & RLS Audit:** Run `security-auditor`, `qa-expert`, `pgrls` RLS static lint, `promptfoo` / `DeepEval` RAG Triad golden evals, `Scenario` multi-turn checks, and adversarial red-teaming before declaring ready.
5. **Phase 5 — Deploy & Git Gate:** Confirm CI workflow checks, clean `git status` + diff summary, and **HALT for explicit user confirmation** before committing.

## 2. Split Source-of-Truth Docs (Keep `AGENTS.md` Lean)
Store durable architecture and policy state under `docs/specs/` (templates in `.agents/specs/`) plus `PROJECT_BRAIN.md`:
- `PROJECT_BRAIN.md` — Active stack, environment commands, protected tables/routes.
- `docs/specs/SoT-ARCH.md` — Gateway, Postgres RLS, vector store, OTel/Langfuse, durable runtime.
- `docs/specs/KNOWLEDGE-INGESTION-SPEC.md` — Docling/Firecrawl, CocoIndex sync, Presidio order, hybrid RAG, delete outbox.
- `docs/specs/TOOLS-AND-HITL-POLICY.md` — Deterministic business math, idempotency keys, HITL approval thresholds, handoff contract.
- `docs/specs/EVALS-AND-SAFETY-GATE.md` — Promptfoo/DeepEval/Scenario/Garak/PyRIT thresholds.

## 3. Non-Negotiable Performance Budgets
- **Text Chat Streaming:** `< 3s` end-to-end streaming first-token latency (TTFT + gateway + RAG retrieval + rerank). Warm KV/prefix cache hit rates strictly monitored via `prompt-cache` checks.
- **Voice / Phone Bots:** `< 800ms` median voice-to-voice turnaround (~200ms network, ~400ms turn detection + STT, ~500ms LLM TTFT, ~200ms TTS).

## 4. Core Skills & Agent Routing
- **Ingestion & Knowledge:** `docling`, `firecrawl-crawl`, `cocoindex`, `hybrid-search-bm25-dense`, `citations-retrieval`, `rag-design`, `qdrant-advisor`, `qdrant-search-quality`, `qdrant-multitenancy`.
- **Gateway, Cache & Multi-Tenant DB:** `bifrost-gateway`, `litellm`, `prompt-cache`, `postgres-skills`, `saas-multi-tenant`.
- **Safety & Audit:** `security-auditor` / `qa-expert` / `test-automator` / `debugger` agents + `llm-security`, `guardrails-safety-filter-builder`, `compliance-audit`.
