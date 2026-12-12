---
name: smb-client-handoff
description: Execute clean SMB client handoffs covering Meta/WABA/domain/billing ownership, dual kill switches, owner-safe spreadsheet/NocoDB editing, daily digests, and 30-day warranty vs. retainer boundaries.
---

# SMB Client Handoff & Operations

A client handoff fails when the agency holds critical credentials, owners break JSON/prompts, or nobody can stop a misbehaving bot in under 5 seconds. Standardize every launch with `overlays/agency-multi-client/handoff-checklist.md`.

## 1. Client Ownership Checklist (Non-Negotiable)

The client—not the agency—MUST directly own and hold admin billing control over:
- **Meta Business Portfolio** (verified business entity)
- **WhatsApp Business Account (WABA)** & phone number (agency added as partner/system user with least privilege)
- **Domain & DNS** (plus sending domain SPF/DKIM/DMARC for email)
- **Billing payment methods** (Meta WhatsApp, OpenRouter/LLM provider, hosting/domain)

> **India Billing Alert:** For Indian WABAs on INR billing, complete Meta's billing/migration deadline by **December 31, 2026**—automated message delivery halts on **January 1, 2027** if unresolved.

## 2. Dual Kill-Switch Architecture

Every live deployment must expose two independent, instant stop controls:

| Switch | Scope | Mechanism | When Used |
| --- | --- | --- | --- |
| **Per-Thread Pause** | Single customer conversation | Chatwoot `needs-human` label (or conversation `open` state) checked before every bot reply | Angry customer, edge-case negotiation, Tier 3 escalation, or staff takeover |
| **Global Panic Switch** | Entire tenant agent | External `agent_enabled` flag (Redis / DB / Coolify env toggle, never hardcoded in prompt) checked at webhook ingress | Outage, pricing error, policy incident, or client request to pause all AI |

## 3. Owner-Safe Content Editing

**Never let SMB owners edit raw system prompts, YAML, or JSON files.**
- Expose editable business data (hours, services, prices, FAQs, holiday closures) in **NocoDB**, **Baserow**, or a **Google Sheet** with **locked column headers**.
- **Empty-Row Guard (Mandatory):** Every sync/read pipeline must guard against blank or truncated sheets (e.g., `$json.length === 0` or `rows.length === 0` -> abort update, preserve last-known-good snapshot, and alert admin). Never overwrite live tables with an empty sync.

## 4. Daily Owner Digest & Support Boundary

Send a scheduled daily digest (email or WhatsApp summary to the owner) containing:
- New leads captured (deduplicated)
- Confirmed vs. tentative bookings
- Human escalations (`needs-human` count & links)
- Daily LLM + messaging spend vs. budget cap

### Warranty vs. Retainer Boundary (State Explicitly in Writing)
- **30-Day Launch Warranty:** Covers bug fixes, broken webhooks, schema mismatches, and regressions against the signed launch spec.
- **Monthly Retainer (Out of Warranty Scope):** New workflows/channels, prompt/tone tuning, new integrations, ongoing monitoring/spend ops, and third-party API/policy updates (e.g., Meta/carrier changes).
