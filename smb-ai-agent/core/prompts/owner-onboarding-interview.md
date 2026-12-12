# Owner Onboarding Interview — Structured SMB Intake

Complete this interview with the business owner **before** scaffolding code, creating prompts, or provisioning channels. Record the final answers in the structured summary at the bottom.

---

## Section 1 — Business Identity & Scope (Meta Jan 15, 2026 Compliance)

1. **Legal Business Name & DBA**: What exact name should the AI assistant introduce itself under?
2. **Primary Vertical & Core Services**: What 3–10 services or products does the business actually sell?
3. **Strict Out-of-Scope Boundaries**: What topics must the agent **always refuse** and hand off to a human (e.g., medical/clinical advice, legal/tax advice, custom enterprise quotes, complaints)?
4. **Brand Tone & Language(s)**: Formal, warm/friendly, concise? Which languages/dialects (e.g., English, Hinglish, Spanish) should be supported?
5. **AI Disclosure Preference**: Confirm the initial greeting discloses that the user is chatting/speaking with an automated assistant for the business (mandatory for TRAI India voice & recommended for trust).

---

## Section 2 — Business Hours & Live Source of Truth

> **Rule**: Never hardcode fast-changing prices, hours, or stock into static prompts or vector embeddings. Identify the live system the agent will query at runtime.

1. **Standard Operating Hours & Timezone**:
   - IANA Timezone (e.g., `America/New_York`, `Asia/Kolkata`, `Europe/London`):
   - Regular weekly hours (Mon–Sun):
   - Break / lunch closures:
2. **Holiday & Exception Calendar**: Where are ad-hoc closures updated (Google Calendar, Cal.com, Google Sheet, NocoDB)?
3. **Services & Pricing Source of Truth**:
   - Where do current prices, durations, and availability live today? (e.g., Postgres/Supabase, NocoDB/Baserow, Google Sheet with locked headers, Shopify, Square/Cal.com)
   - Who has edit access to that table/sheet?
4. **Knowledge Base Documents (for FAQs/Policies only)**:
   - Which static docs (PDFs, website URLs, Notion pages, intake forms) define general policies (parking, prep instructions, warranty, cancellation window)?
   - Estimated total size (`<30k tokens` -> Tier 1 cached handbook; `30k–500k` -> Tier 2 hybrid RAG; frequent edits -> Tier 3 delta sync).

---

## Section 3 — Booking, Payments & Guardrail Boundaries

1. **Booking / Lead Capture Flow**:
   - Booking system (Cal.com, Google Calendar, custom DB, CRM-only callback):
   - Required customer fields (e.g., full name, E.164 phone, email, service, preferred slot):
   - Minimum lead time & buffer minutes between appointments:
   - Tentative vs. confirmed rule (e.g., requires deposit first, or auto-confirms open slot via mutex lock?):
2. **Payments (if enabled)**:
   - Processor (`Stripe` via `stripe/ai`, `Razorpay` via `razorpay-mcp-server`, or none):
   - Deposit or full-payment amounts (fetched live from pricing source, never computed by LLM):
   - Refund & cancellation policy (exact cutoff hours & fees):
3. **4-Tier Approval Confirmation (Sign-Off Required)**:
   - Confirm **Tier 3 (Human Approval Required)** actions: refunds, any discount/fee waiver, paid cancellations, bulk messages, angry/VIP escalations.
   - Confirm **Tier 4 (Never Allowed for AI)**: changing catalog prices, exporting customer lists, deleting records, changing account permissions.

---

## Section 4 — Escalation Contacts, Kill Switches & Daily Digest

1. **Primary Escalation Contact (Human-in-the-Loop)**:
   - Name, role, WhatsApp/SMS/Slack/Email for urgent `needs-human` notifications:
   - Target response SLA during business hours (e.g., `<15 min`) and after-hours handling:
2. **Owner Dashboard Preference**:
   - Where will staff view conversations and toggle `needs-human`? (Chatwoot v4.19+, NocoDB/Baserow, Directus, etc.)
3. **Global Panic Switch Owner**:
   - Who has access to flip the global `agent_enabled = false` kill switch?
4. **Daily Owner Digest**:
   - Delivery channel (WhatsApp / Email / Slack) and preferred time (e.g., `20:00` local time):
   - Metrics included: new leads, bookings confirmed, pending Tier 3 approvals, `needs-human` escalations, and daily AI spend USD.

---

## Section 5 — Channel, Domain & Billing Ownership (Non-Negotiable)

> **Rule**: The agency/developer must NEVER hold the client's WhatsApp number, Meta Business Portfolio, domain, or payment keys under the agency's own corporate ownership.

1. **Meta Business Portfolio & WABA**:
   - Confirmed client owns Meta Business Portfolio ID & WhatsApp Business Account (WABA)? (`Yes / Needs Setup`)
   - Dedicated phone number for WhatsApp Cloud API (cannot be active on personal WhatsApp App simultaneously):
   - Meta Business Verification status & direct Meta billing card attached by client?
   - **India Billing Check**: If client is billed in INR, confirm billing entity / GST / payment method migration is compliant ahead of the **Dec 31, 2026** deadline (delivery halts Jan 1, 2027 if unresolved).
2. **Regulatory Messaging Registration (if applicable)**:
   - **US SMS**: A2P 10DLC Brand & Campaign registration status:
   - **India SMS / Voice**: TRAI DLT Entity ID, Header/Sender ID, approved templates, and `140`/`1600`/`1601` voice series compliance:
3. **Domain & Email Authentication**:
   - Client-owned domain for booking links, webhooks, and email (`SPF`, `DKIM`, `DMARC` verified; Resend domain verified if email enabled):
4. **AI / Infra Billing & Spend Caps**:
   - Client-owned or dedicated per-tenant OpenRouter / LLM API key with `limit_reset: "daily"`?
   - Agreed daily AI spend cap (default `$2.00/day` text-only) and monthly budget alert threshold:

---

## Section 6 — Structured Intake Output Block

Fill and save this JSON block to feed directly into `smb-agent-architect.md` and `bootstrap-smb-agent.sh`:

```json
{
  "business_name": "",
  "vertical": "",
  "timezone": "",
  "languages": ["en"],
  "selected_overlays": [],
  "knowledge_tier": "tier1_cached_handbook",
  "pricing_hours_source_of_truth": {
    "system": "nocodb | google_sheets | postgres | cal_com | shopify",
    "reference_id": ""
  },
  "escalation": {
    "primary_contact_name": "",
    "channel": "chatwoot | slack | whatsapp | email",
    "destination": "",
    "daily_digest_time_local": "20:00"
  },
  "ownership_verified": {
    "meta_business_portfolio_owned_by_client": false,
    "waba_owned_by_client": false,
    "domain_owned_by_client": false,
    "billing_owned_by_client": false
  },
  "budget_caps": {
    "per_run_max_usd": 0.15,
    "daily_max_usd": 2.0
  }
}
```
