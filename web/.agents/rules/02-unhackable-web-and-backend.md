# Rule 02: Unhackable Web & Full-Stack Backend Security

> Defense-in-depth security across HTTP edge, middleware, server actions, database RLS, webhooks, and outbound fetches.

## 1. HTTP Headers, Forms & Edge Hardening
- **Strict Security Headers:** Enforce `@nosecone/next` (or framework middleware) with nonce-based **`Content-Security-Policy`**, **HSTS (`max-age=63072000; includeSubDomains; preload`)**, **`X-Content-Type-Options: nosniff`**, **`Referrer-Policy: strict-origin-when-cross-origin`**, and locked-down **`Permissions-Policy`**.
- **Anti-Abuse on All Forms & Auth Endpoints:** Pair **Cloudflare Turnstile** (`turnstile-spin`) + silent honeypot field + distributed **`@upstash/ratelimit`** (backed by Upstash/Valkey Redis) on login, signup, password reset, contact forms, and API mutations.
- **Framework CVE Guardrails (2026 Baseline):**
  - **`CVE-2025-29927` Middleware Bypass Defense:** **NEVER rely on Next.js `middleware.ts` alone for authentication or authorization.** Re-verify session + tenant membership directly inside every **Server Action**, **Route Handler**, and **Data Access Layer (DAL)** query.
  - **Cloudflare OpenNext Pin:** Whenever deploying Next.js on Cloudflare Workers, explicitly pin **`@opennextjs/cloudflare >= 1.17.1`** (`CVE-2026-3125` protection).

## 2. Database RLS, Input Validation, SSRF & Payments
- **PostgreSQL Row-Level Security (Strict Both Flags):**
  ```sql
  ALTER TABLE <table_name> ENABLE ROW LEVEL SECURITY;
  ALTER TABLE <table_name> FORCE ROW LEVEL SECURITY;
  ```
  *(Gotcha: Drizzle ORM's `.enableRLS()` emits `ENABLE` only and omits `FORCE ROW LEVEL SECURITY` — always add `FORCE ROW LEVEL SECURITY` in a custom raw SQL migration!)*
  Run app queries under a non-owner, non-`BYPASSRLS` role using transactional **`SET LOCAL app.current_tenant_id = '<uuid>'`**.
- **Boundary Schema Validation:** Validate 100% of API, form, webhook, and Server Action payloads strictly via **Zod v4** or **Valibot** before touching DB or external APIs.
- **SSRF Protection:** Wrap any server-side outbound HTTP fetch triggered by user URLs (webhooks, link unfurlers, avatars, RSS) in **`vercel-labs/guarded-fetch`** (blocking private RFC 1918, loopback, link-local, `169.254.169.254`, and DNS-rebinding bypasses).
- **Stripe & Billing:** Pin **Stripe API `2026-11-18.endive`** (or current pinned SDK), verify webhook HMAC signatures from raw unparsed request bodies, and pass deterministic `Idempotency-Key` headers on all mutations.
- **Auth, Email & Privacy Analytics:** Use **`Better Auth`** (strict Origin/CSRF/cookie settings), configure **Resend** with verified **SPF + DKIM + DMARC**, and deploy privacy-first analytics (**Plausible** / **Umami**) plus **`c15t`** cookie/consent management wherever GDPR/ePrivacy applies.

## 3. Shared Multi-Client Backend Wiring
If this website shares its API or database with iOS, Android, Desktop, Chatbot, or Agent harnesses, run:
```bash
/Users/preetbansal/Downloads/my-workflow/backend/scripts/wire-backend.sh --target . --client web
```
to install the complete 10-layer PostgreSQL RLS, OpenAPI/ConnectRPC contract (`@hey-api/openapi-ts`), and observability suite.
