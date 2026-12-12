# Overlay: WhatsApp Cloud API, Chatwoot & Email Handoff

Production guide for omnichannel SMB messaging on **official Meta WhatsApp Cloud API**, **Chatwoot v4.19+**, and **Resend** inbound email with strict policy, loop-protection, and token-monitoring controls.

---

## 1. Official WhatsApp Cloud API Only

- **Mandatory:** Connect exclusively via the official **Meta WhatsApp Cloud API** (`graph.facebook.com`).
- **Blocked:** Never deploy unofficial WhatsApp Web wrappers (`Baileys`, `Evolution API`, `WAHA`) on revenue-critical SMB numbers. Meta actively bans unofficial clients, causing silent customer outage and loss of the business phone number.
- **Webhook Processing:** Use the async `200 OK` pattern in `core/templates/whatsapp-webhook-dedupe.ts`:
  - Verify `X-Hub-Signature-256` against `WHATSAPP_APP_SECRET` before enqueueing.
  - Deduplicate inbound messages using Redis key `msg:<wamid>` with an **8-day TTL (`691200` seconds)** (`SET msg:<wamid> 1 EX 691200 NX`).
  - Deduplicate delivery status callbacks on `(id, status)`.
  - Debounce rapid-fire customer messages over a **3-second window** before invoking the LLM.
  - Enforce per-`wa_id` Redis rate limits (**15 messages/hour**, **40 messages/day**) before calling any model.

---

## 2. Meta Policy, Billing & Portfolio Limits (2026)

### Meta Scoped-AI Policy (Effective Jan 15, 2026)
Meta prohibits general-purpose AI assistants on the WhatsApp Business Platform. Every SMB bot MUST remain strictly **business-scoped**:
1. **Strict Off-Topic Refusal:** Refuse unrelated requests (coding help, general trivia, creative writing, medical/legal advice) in 1–2 sentences and redirect to the business's services. Validate this in CI with `core/templates/promptfooconfig.yaml`.
2. **Human Escalation Path:** Always provide a deterministic trigger (e.g., asking for a human, anger/complaint, or Tier 3 actions) that adds the `needs-human` label and pauses automation.
3. **Non-Training LLM Terms:** Route inference only through providers/endpoints with **Zero Data Retention (ZDR) / non-training** contractual terms enabled (e.g., Anthropic/OpenAI enterprise API via Cloudflare AI Gateway or OpenRouter ZDR-enforced routing).

### Per-Delivered-Message Billing & Portfolio Limits (Effective Oct 1, 2026)
- **Per-Delivered-Message Pricing:** Meta bills per **delivered** template/utility/marketing/service message rather than 24-hour conversation buckets. Keep responses concise, debounce multi-message bursts into one reply, and avoid unnecessary split bubbles.
- **Portfolio-Level Messaging Limits:** Messaging tiers (e.g., 250 / 2k / 10k / 100k+ daily unique recipients) apply at the **Meta Business Portfolio** level across *all* phone numbers in that portfolio—not per individual phone number.
- **Client Ownership & India INR Deadline:** The client MUST own their Meta Business Portfolio, WABA, phone number, and billing card. For India-based WABAs, ensure INR billing/tax migration is completed before **December 31, 2026** (unmigrated accounts face **delivery halt starting January 1, 2027**).

---

## 3. Permanent System User Token & `debug_token` Monitor

Never use a temporary 24-hour Graph API Explorer token or a personal admin OAuth token—these silently expire and break production delivery with **Error 190** (`OAuthException`, code `190`).

1. **Create a Permanent System User Token:**
   - In Meta Business Settings → **Users → System Users**, create an **Admin** or dedicated integration System User.
   - Assign the WABA and App assets to that System User with `whatsapp_business_messaging` and `whatsapp_business_management`.
   - Generate a never-expiring token and store it in your secrets manager as `WHATSAPP_CLOUD_API_TOKEN`.
2. **Automated `debug_token` Health Monitor:**
   - Run a scheduled check every **6 hours** calling:
     ```bash
     curl -sS "https://graph.facebook.com/v21.0/debug_token?input_token=${WHATSAPP_CLOUD_API_TOKEN}&access_token=${META_APP_ID}|${META_APP_SECRET}"
     ```
   - Assert `"is_valid": true`, `"expires_at": 0` (or `> now + 7d`), and required scopes present.
   - Alert immediately on any `error.code === 190` (or `data.is_valid === false`) in webhook responses or health checks so token revocation never fails silently.

---

## 4. Chatwoot v4.19+ Human Handoff State Machine

Use **Chatwoot v4.19+** as the unified inbox and human-handoff control plane:

| Chatwoot State / Label | AI Bot Behavior | Transition Trigger |
|---|---|---|
| `status: pending` (no `needs-human`) | **Active** — AI handles inbound turns | Default state for new bot-handled conversations |
| `status: open` | **Paused** — Human agent owns thread | Agent assigns/replies, or bot hands off |
| Label `needs-human` present | **Hard Paused** — Bot never replies | Escalation tool, angry sentiment, or Tier 3 approval gate |
| `agent_enabled === false` (global) | **Global Panic Stop** — All AI paused | External emergency kill switch toggled by owner/agency |

**Rules:**
- On escalation, apply label `needs-human`, add an internal private note summarizing customer intent + entity IDs, and flip conversation status from `pending` → `open`.
- Bot webhook handler MUST check **both** `conversation.status === "pending"` **and** `!labels.includes("needs-human")` **and** global `agent_enabled === true` before calling any LLM.
- Resuming AI requires a human agent to remove `needs-human` and set status back to `pending`.

---

## 5. Email Loop Protection (RFC 3834) & Resend 2-Step Fetch

### RFC 3834 Auto-Responder Loop Protection
Before generating or sending any automated email reply, inspect inbound headers and **abort immediately** (log and skip, no reply) if **any** of these match:
- `Auto-Submitted` header is present and its lowercased value is **not** `"no"` (e.g., `auto-replied`, `auto-generated`, `auto-notified`).
- `Precedence` header matches `bulk`, `junk`, or `list` (case-insensitive).
- `Return-Path` is empty (`<>`) or missing (indicates bounce / DSN / mailer-daemon).
- `X-Auto-Response-Suppress` includes `All`, `AutoReply`, `DR`, or `NDR`, or `List-Id` / `List-Unsubscribe` is present on automated mailings.
- Sender matches `noreply@`, `no-reply@`, `mailer-daemon@`, or the business's own outbound address.

### Resend 2-Step `email.received` Fetch
Resend inbound webhook payloads (`type: "email.received"`) contain metadata and summary fields—**not** the full email body or attachments.
1. **Step 1 (Webhook Ingest):** Verify the Resend/Svix webhook signature, return `200 OK` fast, extract `data.email_id`, and run initial sender/header loop checks.
2. **Step 2 (Detail Fetch):** Fetch the full inbound message via Resend's Receiving API before passing text to the agent:
   ```ts
   const { data: email, error } = await resend.emails.receiving.get(event.data.email_id);
   // Inspect email.headers against RFC 3834 rules, then read email.text / email.html
   ```

---

## 6. SMS Compliance Tags: US A2P 10DLC & India TRAI DLT

If the SMB uses SMS fallback (e.g., missed-call SMS, OTPs, or appointment reminders outside the WhatsApp window), tag every outbound SMS payload with strict jurisdiction metadata:

- **United States (A2P 10DLC):**
  - Register Brand + Campaign via The Campaign Registry (TCR) through your carrier/CPaaS before sending production traffic.
  - Pass typed message tags: `message_type: "transactional" | "promotional"` and `campaign_id: process.env.SMS_A2P_CAMPAIGN_ID`.
  - Honor `STOP`, `STOPALL`, `UNSUBSCRIBE`, `CANCEL`, `END`, `QUIT`, and `HELP` immediately at the carrier/DB layer.
- **India (TRAI DLT):**
  - Register Principal Entity (`pe_id`), Header/Sender ID (6-char alpha), and exact approved Content Template (`template_id`) on the DLT portal (Vilpower/Jio/Airtel/BSNL).
  - Pass typed DLT parameters on every SMS API request:
    - `dlt_pe_id` (`TRAI_DLT_PE_ID`)
    - `dlt_template_id` (`TRAI_DLT_TEMPLATE_ID`)
    - `dlt_category`: `"service_implicit" | "service_explicit" | "transactional" | "promotional"`
  - Never modify static wording outside `{#var#}` placeholders; carrier gateways drop mismatched templates.

---

## 7. Required Environment Variables

```env
WHATSAPP_CLOUD_API_TOKEN=
WHATSAPP_PHONE_NUMBER_ID=
WHATSAPP_WABA_ID=
WHATSAPP_APP_SECRET=
WHATSAPP_VERIFY_TOKEN=
META_APP_ID=
META_APP_SECRET=
CHATWOOT_BASE_URL=
CHATWOOT_API_TOKEN=
CHATWOOT_ACCOUNT_ID=
RESEND_API_KEY=
RESEND_WEBHOOK_SECRET=
SMS_A2P_CAMPAIGN_ID=
TRAI_DLT_PE_ID=
TRAI_DLT_TEMPLATE_ID=
```
