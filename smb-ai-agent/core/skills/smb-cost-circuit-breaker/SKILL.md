---
name: smb-cost-circuit-breaker
description: Enforce sub-$50/mo text-only SMB AI unit economics using 85/15 model routing, prompt caching, gateway daily caps, step/token limits, Redis rate limits, and USD/loop circuit breakers.
---

# SMB Cost Control & Circuit Breakers

Most SMB retainers break on unguarded LLM loops, uncached system prompts, or unexpected voice traffic. Enforce unit economics in gateway and runtime code before go-live.

Reference gateway config: `core/templates/cloudflare-gateway-budget.json`.

## 1. Unit Economics Targets

| Volume (Text-Only) | Target Monthly LLM Spend | Notes |
| --- | --- | --- |
| **500 convos / mo** | **$13 – $23 / mo** | Fits comfortably inside sub-$50/mo SMB text-only target |
| **2,000 convos / mo** | **$41 – $78 / mo** | Requires prompt caching + 85/15 routing to stay predictable |
| **Voice Warning (+10% voice)** | **+$72 – $112 / mo** | **WARN owner/PM:** Adding just 10% voice volume adds $72–$112/mo (STT/TTS/telephony). Never bundle voice into a text-only cost cap; use `overlays/voice-receptionist/OVERLAY.md`. |

## 2. Routing & Prompt Caching

- **85% Fast-Tier / 15% Frontier Routing:** Route routine triage, FAQ, and slot collection to fast/mini models (85%); escalate only ambiguous or multi-step reasoning turns to frontier models (15%).
- **80%+ Prompt Cache Hit Rate:** Cached text pipelines average **~$6.79 / 1k convos** vs. **~$72 / 1k convos** uncached (~10x reduction).
- **Static System Prompt Prefix (Mandatory):** Keep static instructions, role rules, and Tier 1 handbook at the very top of the system prompt. **NEVER put dynamic timestamps, `Date.now()`, per-user IDs, or volatile state at the top of the system prompt**—put dynamic context in the final user/context turn so provider KV caching stays warm.

## 3. Mandatory Runtime & Gateway Controls

Every production SMB agent MUST implement all 6 controls:

1. **AI Gateway + Daily Key Caps:** Route calls through **Cloudflare AI Gateway** + **OpenRouter** per-tenant keys configured with `limit_reset: "daily"` (handle HTTP `402`/`403` budget-exhausted errors with a clean human-handoff fallback), or self-hosted **Maxim Bifrost**.
2. **Step & Output Token Caps:** Set `maxSteps: 5` (hard limit on agent tool-call turns per run) and `max_tokens: 400–600` per completion.
3. **Ingress Rate Limits & Debounce:** On WhatsApp/chat webhooks (`core/templates/whatsapp-webhook-dedupe.ts`), enforce per-`wa_id` Redis rate limits of **15 messages/hour** and **40 messages/day**, plus a **3-second message debounce** to batch rapid-fire user texts into one LLM turn.
4. **Per-Run & Daily USD Circuit Breakers:** Abort the agent loop if estimated/metered spend exceeds **$0.15 per run** or **$2.00 per day** (single-SMB default; tune per tenant tier), triggering fallback to `needs-human` / owner alert.
5. **Fuzzy Loop Detection:** Track `(tool_name, target_entity_id)` across steps within a run. If the same pair (or normalized payload) is invoked repeatedly (e.g., `>= 2` retries without state progress), halt immediately and return a safe fallback rather than burning remaining steps.
6. **Message Deduplication:** Deduplicate inbound webhook IDs (`msg:<wamid>` with 8-day / `691200s` Redis TTL) so provider retries never double-bill LLM turns or duplicate bookings.
