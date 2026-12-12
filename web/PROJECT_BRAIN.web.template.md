# PROJECT_BRAIN — Full-Stack Website State

> Durable single-source record for this website. Update after schema, API, and design milestones.

## 1. Stack, Hosting & Integrations
- **Framework & Runtime:** `[Next.js App Router | Astro 5 + Islands | Payload CMS]`
- **Hosting / Edge:** `[Vercel | Cloudflare Workers (@opennextjs/cloudflare >= 1.17.1)]`
- **Database & RLS:** PostgreSQL `[17+ / Neon / Supabase]` (`ENABLE + FORCE ROW LEVEL SECURITY`, `SET LOCAL app.current_tenant_id`)
- **Auth, Payments & Email:** `[Better Auth + Organization | Stripe (2026-11-18.endive) | Resend (SPF/DKIM/DMARC)]`
- **Anti-Abuse, Analytics & Consent:** `[Cloudflare Turnstile + @upstash/ratelimit + Arcjet]`, `[Plausible/Umami + c15t]`

## 2. Architecture Decisions & Protected Boundaries
- Middleware bypass defense (`CVE-2025-29927`): Session + tenant membership verified inside every Server Action, Route Handler, and DAL call.
- Security headers (`@nosecone/next` strict nonce CSP, HSTS preload), outbound URL fetches guarded via `vercel-labs/guarded-fetch`.
- Shared multi-client wiring (`ios/android/desktop/chatbot`): `[N/A | wired via backend/scripts/wire-backend.sh --client web]`

## 3. Verification & Quality Commands
- **Unit / Integration / RLS Tests:** `[TEST_CMD]`
- **Visual & A11y QA (`1440px` / `390px` + `axe-core` + `impeccable detect`):** `[PLAYWRIGHT_CMD]`
- **Security & Lint (`squawk`, `semgrep`, `npm audit` / `osv-scanner`):** `[SEC_CMD]`
- **Web Vitals Targets:** `LCP < 2.0s`, `INP < 200ms`, `CLS < 0.05`
