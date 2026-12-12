# SMB AI Agent Blueprint

Production reference kit for building cost-capped, code-guarded, client-owned AI agents for small & medium businesses (single-SMB builds and multi-client agencies).

> Read [`AGENTS.md`](AGENTS.md) first—it defines the non-negotiable engineering contract and the deprecated/high-risk blocklist enforced across all templates and overlays.

---

## Quickstart: Single-SMB vs. Agency Setups

### Option A: Single-SMB Lean Setup (1–15 isolated clients)
Best when deploying a dedicated stack per business on Coolify/Hetzner or serverless.

- **Runtime:** `vercel/ai` + Inngest/Trigger.dev, `mastra-ai/mastra`, or `pydantic/pydantic-ai`
- **Infra:** Single-tenant Coolify stack (`core/templates/docker-compose.coolify.yml`) + Redis + separate-node Uptime Kuma
- **Knowledge:** Start with Tier 1 prompt-cached handbook (`<30k` tokens, zero RAG) or Tier 2 Supabase `pgvector` v1.0 + `tsvector` RRF
- **Bootstrap:**
  ```bash
  ./scripts/bootstrap-smb-agent.sh \
    --target /path/to/client-repo \
    --overlays whatsapp-chatwoot,crm-booking-payments
  ```

### Option B: Agency Multi-Client Setup (15+ clients or white-label resale)
Best when operating a standardized vertical product across many tenants.

- **Orchestration:** `activepieces/activepieces` (MIT license—safe for white-label/resale; never n8n or Dify), `triggerdotdev/trigger.dev`, or `windmill-labs/windmill`
- **Tenancy:** Multi-tenant Postgres Row-Level Security (`core/templates/rls-tenant-migration.sql`) + per-tenant OpenRouter/Maxim Bifrost keys
- **Owner Ops:** Client-owned Meta Business Portfolio & WABA, Chatwoot `needs-human` + global `agent_enabled` kill switches, NocoDB/Baserow/Sheets with locked headers & empty-row guard
- **Bootstrap:**
  ```bash
  ./scripts/bootstrap-smb-agent.sh \
    --target /path/to/agency-repo \
    --overlays whatsapp-chatwoot,crm-booking-payments,zero-ops-rag,agency-multi-client
  ```

---

## Overlay Selection Guide

Select only the overlays your deployment needs; `core/` is always included.

| Overlay | Path | Use When | Key Included Guardrails |
| --- | --- | --- | --- |
| **WhatsApp & Chatwoot** | `overlays/whatsapp-chatwoot/OVERLAY.md` | Messaging on WhatsApp Cloud API, Chatwoot, or inbound email | Meta Jan 15, 2026 scoped-AI rules, permanent System User `debug_token` monitor, Chatwoot `needs-human` pause, RFC 3834 email loop protection, A2P 10DLC / TRAI DLT |
| **Voice Receptionist** | `overlays/voice-receptionist/OVERLAY.md` | Inbound/outbound phone calls | Managed (`<10k` min/mo: Retell/Vapi) vs. self-hosted (`>=10k` min/mo: LiveKit/Pipecat), semantic turn detection, warm conference transfer, FCC TCPA & India TRAI AI-voice rules |
| **CRM, Booking & Payments** | `overlays/crm-booking-payments/OVERLAY.md` | Calendar slots, CRM leads, or checkout links | Cal.com Postgres/Redis mutex, `stripe/ai` & Razorpay `READ_ONLY` verbatim `short_url`, HMAC webhook confirmation, E.164/email dedupe, QuickBooks/Xero |
| **Zero-Ops RAG** | `overlays/zero-ops-rag/OVERLAY.md` | Knowledge exceeds `<30k` tokens or owners edit docs often | Tier 1 prompt cache vs. Tier 2 Supabase `pgvector` v1.0 + `tsvector` RRF (`hybrid-rag-supabase.sql`) / Turso vs. Tier 3 Docling + Firecrawl + CocoIndex delta sync |
| **Agency Multi-Client** | `overlays/agency-multi-client/OVERLAY.md` | Operating multiple SMB clients under an agency | 1–15 isolated Coolify vs. 15+ Postgres RLS split, owner dashboards, daily owner digest, `handoff-checklist.md` (30-day warranty vs. retainer) |

---

## Unit-Economics Summary

Text-only SMB agents target **sub-$50/mo** LLM spend using **85% fast-tier / 15% frontier routing** and **80%+ prompt caching** via static system prompt prefixes.

| Traffic Profile | Monthly Cost Estimate | Cost Drivers & Controls |
| --- | --- | --- |
| **500 text convos / mo** | **$13 – $23 / mo** | Cached fast-tier (~$6.79 / 1k convos vs. $72 uncached) |
| **2,000 text convos / mo** | **$41 – $78 / mo** | Cloudflare AI Gateway + OpenRouter `limit_reset: "daily"`, `maxSteps: 5`, `max_tokens: 400–600` |
| **+10% Voice add-on** | **+$72 – $112 / mo** | Telephony + STT/TTS + LLM (`$0.09–$0.19/min` managed). Never bundle into text-only pricing without a voice budget |
| **Runaway Protection** | **$0.15 / run · $2.00 / day** | Per-`wa_id` Redis limits (`15/hr`, `40/day`), `3s` debounce, `8-day` `wamid` dedupe, fuzzy `(tool_name, target_entity_id)` loop breaker |

---

## `scripts/bootstrap-smb-agent.sh` Usage Examples

The bootstrap script physically copies (`cp -RL`, zero symlinks) `AGENTS.md`, `core/`, and your chosen overlays into a target project directory and generates a tailored `.env.example`.

```bash
# 1. Interactive mode (prompts for target directory and overlays when run in a TTY)
./scripts/bootstrap-smb-agent.sh

# 2. Single-SMB WhatsApp + Booking/Payments agent
./scripts/bootstrap-smb-agent.sh \
  --target ../acme-dental-agent \
  --overlays whatsapp-chatwoot,crm-booking-payments

# 3. Full agency multi-client stack with hybrid RAG
./scripts/bootstrap-smb-agent.sh \
  --target ../agency-platform \
  --overlays whatsapp-chatwoot,crm-booking-payments,zero-ops-rag,agency-multi-client

# 4. Voice receptionist + CRM/Booking only
./scripts/bootstrap-smb-agent.sh \
  --target ../clinic-voice-agent \
  --overlays voice-receptionist,crm-booking-payments
```

After bootstrapping, run the onboarding interview (`core/prompts/owner-onboarding-interview.md`), configure the generated `.env.example`, and gate your CI pipeline with `core/templates/promptfooconfig.yaml`.
