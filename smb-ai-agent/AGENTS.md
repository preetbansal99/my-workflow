# SMB AI Agent — Engineering Contract (`AGENTS.md`)

Read `core/skills/` before generating code. All rules below are mandatory.

## Core Contract

1. **Split Chat from Deterministic Tools:** LLMs handle conversation, intent, and tone only. Booking locks, pricing/tax/stock lookups, payment links, and ID creation MUST run in deterministic typed tools/workflows.
2. **Never Embed Volatile State:** Never store fast-changing prices, business hours, or inventory only in vector embeddings. Query live SQL, NocoDB/Sheets, or vendor APIs via tool calls.
3. **Enforce 4-Tier Autonomy in Code:** System prompts are advisory (`Moffatt v. Air Canada`). Validate Tier 2 writes with Zod/Pydantic + E.164/email dedupe + idempotency keys; gate Tier 3 (refunds, discounts, paid cancels, bulk sends, angry escalations) via `withHuman` or LangGraph `interrupt()`; **omit Tier 4 tools completely** (pricing edits, DB exports, deletes, IAM).
4. **Static System Prompt Prefixes:** Never place dynamic timestamps, `Date.now()`, or per-request IDs at the top of system prompts—keep static instructions & Tier 1 handbook first to preserve 80%+ prompt caching.
5. **Mandatory Step, Token & Spend Caps:** Enforce `maxSteps: 5`, `max_tokens: 400–600`, per-`wa_id` Redis rate limits (`15/hr`, `40/day`) + `3s` debounce, `$0.15/run` and `$2.00/day` USD circuit breakers, gateway daily key caps, and fuzzy loop detection on `(tool_name, target_entity_id)`.
6. **Kill Switches & Ownership:** Clients own Meta Business Portfolio, WABA, domain, and billing. Every deploy requires Chatwoot `needs-human` pause + external `agent_enabled` panic switch + empty-row sync guard (`$json.length === 0`).

## Hard Deprecated / High-Risk Blocklist

Do NOT install, import, scaffold, or recommend any blocked package or service below.

### Blocked Archived / EOL
- `microsoft/autogen` → use `microsoft/agent-framework`
- `openai/swarm` → use `openai/openai-agents-python`
- `openai/skills` → use `openai/plugins`
- `Flowise` → blocked (EOL/unmaintained pattern)
- LangChain `AgentExecutor` / `create_react_agent` → use `create_agent`
- `crewAI-examples`, `BabyAGI` → blocked

### Blocked Deprecated / Shut-Down
- `@stripe/agent-toolkit` / `@stripe/mcp` → use `stripe/ai`
- Local `elevenlabs/elevenlabs-mcp` → use hosted MCP
- `agent_os` → use `agent-governance-toolkit-core`
- Guardrails AI hosted remote API → blocked (use local Zod/Pydantic + Presidio + Promptfoo)
- HumanLayer Cloud → blocked (use `withHuman` or LangGraph `interrupt()`)
- Helicone (new builds) → blocked (use Cloudflare AI Gateway + OpenRouter or Maxim Bifrost)

### License & Security Blocks
- **No multi-tenant resale of `n8n` or `Dify`** → use `activepieces/activepieces` (MIT)
- **No unofficial WhatsApp (`Baileys`, `Evolution API`, `WAHA`)** on revenue-critical SMB numbers → use Official WhatsApp Cloud API
- **LiteLLM constraint:** if used, pin exact Docker image digests (`@sha256:...`) and require Redis

## Repo Layout

- `core/skills/` — Scoping, 4-tier guardrails, cost circuit breakers, client handoff + curated SMB skills
- `core/prompts/` — Architect, red-team eval, and owner onboarding prompts
- `core/templates/` — Promptfoo CI, autonomy policy, gateway budget, WhatsApp dedupe, RLS SQL, Coolify compose
- `overlays/` — Opt-in stacks (`whatsapp-chatwoot`, `voice-receptionist`, `crm-booking-payments`, `zero-ops-rag`, `agency-multi-client`)
- `scripts/bootstrap-smb-agent.sh` — Copies `AGENTS.md`, `core/`, and selected overlays into a target repo with zero symlinks
