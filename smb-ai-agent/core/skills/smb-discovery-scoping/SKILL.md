---
name: smb-discovery-scoping
description: Scope SMB AI agent architectures by separating conversational LLM turns from deterministic backend actions, selecting Single-SMB vs. Agency stacks, and choosing the right knowledge tier.
---

# SMB Discovery & Scoping

Use this skill before writing code or choosing infrastructure for any SMB AI agent build. Pair with `core/prompts/owner-onboarding-interview.md` to gather inputs from the business owner.

## 1. Split Conversation from Deterministic Actions

Never ask an LLM to compute, invent, or remember authoritative business state. Keep a strict boundary:

| Responsibility | Owner | Examples |
| --- | --- | --- |
| **Conversational turn** | LLM | Intent classification, clarifying questions, tone, formatting tool results, off-topic refusal, escalation triggers |
| **Deterministic backend** | Typed code / SQL / API | Booking slot locks, pricing & tax lookup, inventory checks, payment link generation, CRM/order ID creation |

**Rule:** Fast-changing data (prices, business hours, stock, promo codes, calendar availability) MUST come from deterministic tool calls against live SQL, Google Sheets/NocoDB, or vendor APIs—never from embeddings or static prompt text alone.

## 2. Stack Decision Matrix

Choose the simplest stack that fits the deployment model:

| Dimension | Single-SMB Lean Stack | Agency Multi-Client Stack |
| --- | --- | --- |
| **Best for** | 1–15 isolated client deployments | 15+ clients, white-label SaaS, or shared multi-tenant ops |
| **Agent runtime** | `vercel/ai` + Inngest/Trigger.dev, `mastra-ai/mastra`, or `pydantic/pydantic-ai` | `activepieces/activepieces` (MIT, resale-safe), `triggerdotdev/trigger.dev`, `windmill-labs/windmill` |
| **Tenancy** | Single-tenant Coolify/Hetzner stack per client (`core/templates/docker-compose.coolify.yml`) | Multi-tenant Postgres RLS (`core/templates/rls-tenant-migration.sql`) + per-tenant gateway keys |
| **Avoid** | Over-engineered orchestration frameworks | Multi-tenant white-label resale of n8n or Dify (license restrictions); archived/EOL frameworks (see `AGENTS.md`) |

## 3. Knowledge Tier Selector

Do not default to RAG. Pick the lowest tier that handles the business's knowledge volume and edit cadence:

| Tier | Corpus Size / Edit Pattern | Implementation |
| --- | --- | --- |
| **Tier 1: Prompt-Cached Handbook** | `< 30k` tokens, infrequent edits | **Skip RAG.** Place the structured FAQ/handbook inside a static prompt-cached system prefix (`smb-cost-circuit-breaker`). |
| **Tier 2: Hybrid Search** | `30k – 500k` tokens, structured catalog or docs | **Supabase `pgvector` v1.0 + `tsvector` RRF** (with `status = 'active'` pre-filter and chunk citations) or **Turso** (`vector8()` + Tantivy). See `overlays/zero-ops-rag/OVERLAY.md`. |
| **Tier 3: Automated Delta Sync** | Frequent owner edits across Drive, Notion, Shopify, or web pages | **Docling** (parsing) + **Firecrawl** (web) + **CocoIndex** (incremental delta sync triggered by Drive `changes.watch`, Notion webhooks, or Shopify `products/update`). |

## 4. Scoping Checklist

Before moving to implementation:
1. Confirm every user request maps to either a pure conversational response or a deterministic backend tool.
2. Select Single-SMB Lean vs. Agency Multi-Client stack and record tenant isolation boundaries.
3. Assign Knowledge Tier (1, 2, or 3) and confirm volatile fields (prices, hours, stock) stay in live queries.
4. Select only required overlays from `overlays/` (WhatsApp/Chatwoot, Voice, CRM/Booking/Payments, Zero-Ops RAG, Agency Multi-Client).
5. Classify every proposed tool into the 4-tier autonomy model (`smb-4tier-guardrails`) before exposing it to the LLM.
