# Chatbot Overlay — Omnichannel & Human Handoff (`omnichannel-handoff`)

> Appended to `core/AGENTS.md` for Web Widget, WhatsApp Cloud API, Slack, Microsoft Teams, Email, CRM tools, and live agent escalation.

## 1. Turnkey Omnichannel & Human Inbox Architecture
- **Live Human Inbox & Escalation:** Standardize on **Chatwoot** (`chatwoot/chatwoot`) for unified inbox, human-agent collision detection, conversation assignment, and webhook routing (or native Zendesk/Intercom/Salesforce inbox adapters where mandated).
- **WhatsApp Business Cloud API:** Use official Meta Cloud API or **Evolution API** (`evolution-foundation/evolution-api`), optionally orchestrated via Dify (`langgenius/dify`) or custom TS/Python workers.
- **24-Hour Customer Care Window & Throttling:**
  - Track `last_inbound_user_message_at` per WhatsApp contact. Inside `< 24h`, free-form replies are allowed; **outside `24h`, gate all outbound sends strictly to pre-approved Meta message templates**.
  - Protect outbound channels with Redis token-bucket rate limits so spikes never burn Meta/Slack/SMTP quotas.

## 2. Deterministic Risky-Action Policy (Modeled on `MidNight91119/ai-support-agent`)
Backend code (NEVER prompts alone) MUST enforce all four guards on CRM/commerce tools (Stripe, Shopify, HubSpot, Salesforce, Zendesk):
1. **Order / Account Owner Isolation:** Verify `record.customer_id == verified_session.customer_id` before reading or mutating any order, invoice, or ticket.
2. **One-Action-Per-Order Concurrency Lock:** Acquire a short-lived Redis/DB row lock (`lock:order:{order_id}`) before refunds, cancellations, or address updates to prevent duplicate concurrent mutations.
3. **Deterministic Auto-Approve vs. HITL Queue:** Enforce hard numeric refund/credit caps and time windows in code. Above threshold (or repeat refund / disputed account), transition the conversation to **`pending_human_approval`** instead of executing.
4. **External Payment Idempotency:** Pass deterministic **`Idempotency-Key`** headers on all Stripe / Shopify mutation API calls.
- Note EOL ban: NEVER use `@stripe/mcp` (use `https://mcp.stripe.com`) or `salesforcecli/mcp` (EOL Nov 2026 -> use `forcedotcom/sf-skills`).

## 3. Human Handoff Full-Context Escalation Contract
Trigger automatic escalation when:
- Retrieval/classification confidence drops below configured floor, OR
- Sentiment/frustration score crosses escalation threshold, OR
- Two consecutive tool validation/execution failures occur, OR
- The user explicitly asks for a human agent.

Every handoff payload posted as a **private internal agent note** MUST include:
1. Concise 3–5 bullet conversation summary & detected intent
2. Retrieved RAG chunk citations (with document versions/URLs)
3. Verified customer / tenant / order identifiers & risk flags
4. Exact tool calls attempted + results/pending HITL actions
