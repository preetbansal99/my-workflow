# Modular Enterprise Company Chatbot Workflow Kit

A 100% self-contained, zero-symlink engineering workflow kit for building production **enterprise customer support, sales, omnichannel, and voice chatbots** with multi-tenant PostgreSQL RLS isolation, hybrid RAG, pre-chunking PII scrubbing, deterministic backend guardrails, durable HITL approvals, and automated eval/red-team CI gates.

## Directory Layout

```text
chatbot/
├── README.md
├── MANIFEST.md
├── bootstrap-chatbot-project.sh        # Installs core/ + chosen overlay(s) into any project's .agents/
├── core/                             # Loop Mode, RAG/ingestion/RLS/Bifrost/cache rules, compliance, infra
├── ts-saas/                          # Overlay 1: AI SDK v6/v7, Mastra, assistant-ui, CopilotKit, AG-UI, Restate
├── python-enterprise/                # Overlay 2: LangGraph >= 3.1.3, PydanticAI, Docling, NeMo, Presidio, OpenFGA
├── omnichannel-handoff/              # Overlay 3: Web Widget, WhatsApp Cloud, Slack, Teams, Email, Chatwoot, CRM
├── voice/                            # Overlay 4: LiveKit Agents + SIP, Pipecat, Deepgram, Twilio (<800ms budget)
└── evals-security/                   # Overlay 5: Promptfoo, DeepEval, Scenario, Garak/PyRIT, Langfuse/Phoenix CI
```

## Quick Start

```bash
# TypeScript SaaS chatbot + embeddable widget + evals
./chatbot/bootstrap-chatbot-project.sh --target /path/to/bot --stack ts-saas --evals

# Full enterprise omnichannel + voice + evals stack (TypeScript)
./chatbot/bootstrap-chatbot-project.sh --target /path/to/bot --stack ts-saas --all

# Python Enterprise RAG + OpenFGA/SpiceDB + Presidio + NeMo Guardrails
./chatbot/bootstrap-chatbot-project.sh --target /path/to/bot --stack python-enterprise --omnichannel --evals

# Dry-run preview
./chatbot/bootstrap-chatbot-project.sh --target /tmp/test-company-bot --stack ts-saas --all --dry-run
```

## Built-In Production & Compliance Standards
- **LLM as Router Only:** Business math, refund thresholds, order ownership, timezone/SLA calculations, and tenant isolation are enforced strictly in backend code.
- **Pre-Chunking PII Redaction:** Microsoft Presidio runs before document chunking and before external LLM egress.
- **Hybrid RAG + Freshness + Citations:** BM25 (`ParadeDB`) + dense embeddings (RRF) + reranker (`AnswerDotAI/rerankers`) with `effective_date` / `version` / `is_active` metadata and inline citation checks (`LettuceDetect`).
- **Prefix Cache & Token Efficiency:** On-demand progressive `SKILL.md` policy injection after a fixed prompt + tool schema prefix, banning mid-conversation model hopping.
- **Multi-Tenant Postgres RLS:** Single DB with `tenant_id`, `ENABLE` + `FORCE ROW LEVEL SECURITY`, `SET LOCAL app.current_tenant_id`, CI linted via `pgrls`, plus GDPR `deletion_outbox` + nightly vector reconciliation.
- **EOL & Archive Bans (Dec 2026):** Explicitly forbids `Chainlit/chainlit`, `protectai/llm-guard`, `vercel/ai-elements`, `@stripe/mcp` (use `https://mcp.stripe.com`), `salesforcecli/mcp`, and `obra/superpowers-skills`.
