# Agency Client Handoff Checklist & Support Boundary

Complete and sign off every item below before flipping `AGENT_ENABLED=true` in production.

---

## 1. Client Asset Ownership (Zero Agency Lock-In)

- [ ] **Meta Business Portfolio & WABA:** Owned directly by the client's verified Meta Business account; agency added as Partner/System User only.
- [ ] **India WABA Billing (if applicable):** INR billing/tax profile migrated before **Dec 31, 2026** to prevent Jan 1, 2027 delivery halt.
- [ ] **Domain & Email Auth:** Client owns domain registrar + DNS; SPF, DKIM, and DMARC verified for Resend/transactional email.
- [ ] **Google Cloud OAuth:** Consent screen published in **Production** mode (NOT Testing mode—prevents 7-day token expiry) under client's Google project.
- [ ] **Payments & Calendar:** Client owns Stripe (`stripe/ai`) / Razorpay / Cal.com / QuickBooks / Xero accounts; webhook secrets stored securely.
- [ ] **System User & Token Monitor:** Permanent Meta System User token verified via `debug_token` monitor (6h schedule) alerting on Error 190.

## 2. Safety, Kill-Switch & Data Integrity Checks

- [ ] **Dual Kill-Switch Tested:**
  - [ ] Per-thread Chatwoot `needs-human` label + `pending -> open` pauses AI reply within 1 turn.
  - [ ] Global `agent_enabled=false` switch stops all automated replies immediately.
- [ ] **4-Tier Tool Guardrails Verified:** Refunds, discounts, DB exports, deletes, and price edits are either Tier 3 approval-gated or Tier 4 omitted from tool registry.
- [ ] **Volatile Data Rule Verified:** Prices, hours, and stock come from live deterministic tools (SQL/NocoDB/Sheet/API), never static embeddings.
- [ ] **Owner Table Guardrails:** NocoDB/Baserow/Sheet headers locked; empty-row sync guard verified (`rows.length === 0` aborts sync).
- [ ] **Promptfoo CI Eval Passed:** `core/templates/promptfooconfig.yaml` (`repeat: 3`) passes FAQ accuracy, booking schema, off-topic refusal, and discount/refund attack tests.
- [ ] **Cost Caps Active:** OpenRouter daily key cap (`limit_reset: "daily"`) / Bifrost budget + per-run (`$0.15`) and daily (`$2.00`) circuit breakers + Redis rate limits (`15/hr`, `40/day`) verified.
- [ ] **Backups & External Monitoring:** Separate-node Uptime Kuma v2 monitor active; off-box S3 `pg_dump` backup + test restore completed.

## 3. Commercial Boundary: 30-Day Warranty vs. Monthly Retainer

| Dimension | 30-Day Post-Launch Warranty (Included) | Monthly Retainer (Ongoing Paid Plan) |
|---|---|---|
| **Duration** | 30 calendar days from production go-live | Month-to-month or annual SLA after day 30 |
| **Covered Work** | Defects in agreed launch scope: webhook/dedupe bugs, tool schema errors, broken routing, regression fixes | New channels/overlays, menu/catalog rebuilds, new CRM/ERP integrations, prompt/eval expansion |
| **LLM & Channel Costs** | Paid directly on client's OpenRouter/Meta/Retell/Stripe accounts | Paid directly by client (or metered pass-through with agreed cap) |
| **Monitoring & Evals** | Launch stabilization & initial daily digest check | Continuous Uptime Kuma response, `debug_token` alerts, monthly Promptfoo red-team & Vapi/billing audits |
| **Content / Price Updates** | Owner updates via NocoDB/Baserow/Sheet (or Docling/Drive sync) | Agency-managed knowledge base updates & Tier 3 workflow tuning |
| **Support SLA** | Next business day bug fix | Defined SLA (e.g., 4h critical outage / 24h standard) + monthly performance digest |
