# Overlay: CRM, Booking, Payments & Accounting

Deterministic integration patterns for **Cal.com**, **Stripe**, **Razorpay**, **CRM deduplication**, **Google OAuth**, **QuickBooks**, and **Xero**—preventing double-bookings, duplicate leads, hallucinated payment links, and silent OAuth expiry.

---

## 1. Cal.com TOCTOU Lock-Safe Booking

Between the moment the LLM checks available slots and the moment the customer confirms *"Yes, book 2 PM"*, another customer on WhatsApp, Voice, or Web may claim that exact slot (**Time-of-Check to Time-of-Use / TOCTOU race**).

**Mandatory Mutex Pattern (Redis or Postgres):**
1. **Acquire Distributed Lock** keyed by `(eventTypeId, slotStartIso)` *before* final slot verification and booking creation:
   - **Redis:**
     ```ts
     const lockKey = `booking:lock:${eventTypeId}:${slotStartIso}`;
     const acquired = await redis.set(lockKey, requestId, "PX", 15000, "NX");
     if (!acquired) return { ok: false, reason: "slot_locked_retry" };
     ```
   - **Postgres (inside transaction):**
     ```sql
     SELECT pg_advisory_xact_lock(hashtext($1 || ':' || $2));
     ```
2. **Re-Verify Slot Availability** via Cal.com Slots API while holding the lock.
3. **Create Booking Deterministically** via `POST /v2/bookings` with an **idempotency key** (`<tenant_id>:<contact_id>:<slotStartIso>`) so retries never create duplicate appointments.
4. **Release Redis Lock in `finally`** (using atomic Lua compare-and-delete on `requestId`).
5. **Graceful Conflict Fallback:** If the slot was taken, return the next 2–3 open slots deterministically and let the LLM present those alternatives.

---

## 2. Stripe & Razorpay: Verbatim `short_url` & Webhook Confirmation

### Approved SDKs / MCP Servers Only
- **Stripe:** Use the official **`stripe/ai`** toolkit. **NEVER** use deprecated `@stripe/agent-toolkit` or `@stripe/mcp`.
- **Razorpay:** Use **`razorpay-mcp-server`** in **`READ_ONLY` mode** for payment/order lookups, and pass a mandatory **`X-Payout-Idempotency`** header on any payout or fund-transfer mutation (plus Tier 3 human approval for refunds/payouts).

### Payment Link & Confirmation Rules
1. **Verbatim `short_url` Only:** The tool creates the Checkout Session / Payment Link with server-fetched pricing (never LLM-supplied prices) and returns `short_url`. Your outbound message builder MUST inject `short_url` **verbatim**—never allow the LLM to paraphrase, shorten, retype, or alter amounts/currencies.
2. **Never Trust Conversational Payment Claims:** Saying *"I paid"* or visiting a redirect URL does **NOT** mark an order or booking as paid.
3. **HMAC Webhook Confirmation Only:**
   - **Stripe:** Verify `Stripe-Signature` using `stripe.webhooks.constructEvent(rawBody, sig, process.env.STRIPE_WEBHOOK_SECRET)` before updating DB/Cal.com status.
   - **Razorpay:** Verify `X-Razorpay-Signature` via `HMAC-SHA256(rawBody, process.env.RAZORPAY_WEBHOOK_SECRET)` using constant-time `crypto.timingSafeEqual`.
   - **Idempotent Event Dedupe:** Store `provider_event_id` in Postgres/Redis (`SET pay:evt:<id> 1 EX 604800 NX`) so webhook retries never send duplicate receipts or trigger duplicate fulfillment.

---

## 3. CRM E.164 Normalization & Cascade Lookup (Zero Duplicate Leads)

Before creating any CRM contact or lead, normalize identifiers and run a deterministic **cascade lookup**:

1. **Normalize Inputs (Code-Enforced, Not Prompt-Enforced):**
   - **Phone:** Parse with `libphonenumber-js` (TS) or `phonenumbers` (Python) using the SMB's `DEFAULT_PHONE_COUNTRY_CODE` (e.g., `US`, `IN`) and format to strict **E.164** (`+14155550199`, `+919876543210`). Reject invalid numbers at the Zod/Pydantic boundary.
   - **Email:** Trim whitespace and lowercase (`email.trim().toLowerCase()`).
2. **Cascade Lookup Order (Stop at First Hit):**
   1. Exact match on normalized E.164 `phone`.
   2. Exact match on normalized lowercase `email`.
   3. Channel external ID (`wa_id`, `chatwoot_contact_id`).
3. **Upsert / Idempotent Create:** Only call `createContact` if all 3 lookups miss, and attach an idempotency key derived from the normalized E.164 phone or email so concurrent messages from the same customer cannot spawn duplicate records.

---

## 4. Google OAuth Production-Mode Verification

Google Cloud OAuth Consent Screens left in **"Testing"** mode silently expire refresh tokens every **7 days**, breaking Google Calendar, Sheets, and Drive integrations every week.

- **Mandatory:** Publish the Google Cloud OAuth app to **Production** mode before client handoff.
- **Scope Verification:** Complete Google's app verification for any sensitive/restricted scopes (`calendar`, `drive`, `spreadsheets`)—or use a **Google Workspace Service Account** (with explicit sheet/calendar sharing or Domain-Wide Delegation) for internal single-workspace SMB sheets/calendars so human OAuth token rotation is avoided altogether.
- **Expiry Alerting:** Monitor token refresh responses (`invalid_grant`) and alert immediately rather than failing silently.

---

## 5. QuickBooks & Xero MCP Controls

### QuickBooks Online
- **Read-Only Default:** Run QuickBooks MCP/tooling with **`QUICKBOOKS_DISABLE_WRITE=true`** by default for inquiry, invoice-status, and reconciliation workflows. Any write operation (creating invoices, credit memos, refunds) MUST go through Tier 3 human approval (`withHuman` / `interrupt()`).
- **Writable Token Store (Critical):** Intuit OAuth2 issues **rotating refresh tokens** on every access-token refresh—the previous refresh token is invalidated immediately. **NEVER** store QuickBooks refresh tokens in static read-only `.env` files. Persist `{ access_token, refresh_token, expires_at, realm_id }` in an **encrypted writable store** (Postgres table or Redis/Vault with atomic row lock during refresh) so concurrent workers never race and lose the new refresh token.

### Xero MCP
- Scope every request to the verified `XERO_TENANT_ID` (from `/connections`) and persist rotating OAuth2 refresh tokens in the same encrypted writable token store with transaction/row locking.
- Restrict autonomous agent tools to read-only lookups (`get_invoices`, `get_contacts`, `get_payments`); gate invoice creation, voids, or credit notes behind Tier 3 approval.

---

## 6. Required Environment Variables

```env
CALCOM_API_KEY=
CALCOM_EVENT_TYPE_ID=
CALCOM_WEBHOOK_SECRET=
STRIPE_SECRET_KEY=
STRIPE_WEBHOOK_SECRET=
RAZORPAY_KEY_ID=
RAZORPAY_KEY_SECRET=
RAZORPAY_WEBHOOK_SECRET=
CRM_PROVIDER=hubspot
CRM_API_KEY=
DEFAULT_PHONE_COUNTRY_CODE=US
GOOGLE_OAUTH_CLIENT_ID=
GOOGLE_OAUTH_CLIENT_SECRET=
QUICKBOOKS_CLIENT_ID=
QUICKBOOKS_CLIENT_SECRET=
QUICKBOOKS_DISABLE_WRITE=true
XERO_CLIENT_ID=
XERO_CLIENT_SECRET=
XERO_TENANT_ID=
```
