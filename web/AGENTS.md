# Website Engineering Workflow — 6-Phase Execution Protocol

> Build unhackable, high-converting, anti-AI-slop, Apple-grade websites backed by PostgreSQL RLS, strict boundary validation, and live visual/security verification.

## 1. Mandatory 6-Phase Execution Loop

Follow `.agents/rules/01-anti-ai-slop-and-apple-craft.md`, `02-unhackable-web-and-backend.md`, and `03-performance-seo-and-launch.md` on every task:

1. **Phase 1 — Lock `DESIGN.md` & Threat Model:**
   - Choose your 4-slot UI craft budget (1 taste + 1 guardrail + 1 motion + 1 stack skill — never load overlapping taste skills together).
   - Author `DESIGN.md` (typography scale, 8pt rhythm, restrained palette, reduced motion) and map auth/RLS/payment/form threat boundaries in `PROJECT_BRAIN.md`. **HALT for user `go`** before writing code.
2. **Phase 2 — Schema + `FORCE RLS` + API Contract:**
   - Write SQL migrations with `ENABLE + FORCE ROW LEVEL SECURITY` (add explicit `FORCE` SQL beyond Drizzle `.enableRLS()`), non-`BYPASSRLS` role, `SET LOCAL app.current_tenant_id`, Zod v4 / Valibot input contracts, Better Auth / Stripe webhooks, Turnstile + `@upstash/ratelimit`. (Run `backend/scripts/wire-backend.sh --target . --client web` if shared with mobile/desktop/bot clients.)
3. **Phase 3 — Core UI + Hardware-Accelerated Motion:**
   - Build semantic accessible components, self-hosted WOFF2 typography, AVIF/WebP images, hardware-accelerated `transform`/`opacity` animations (`prefers-reduced-motion` safe), zero AI-slop clichés, and real functional forms/states.
4. **Phase 4 — Live Visual & WCAG 2.2 AA QA Loop:**
   - Start preview/dev build and inspect rendered screenshots at **`1440px` (desktop)** and **`390px` (mobile)** via Playwright / `chrome-devtools` MCP / `agent-browser`. Run **`axe-core`**, check overflow, font loading, contrast, and **`npx impeccable detect`**; fix all defects immediately.
5. **Phase 5 — Security (`Semgrep` / DAST) & Core Web Vitals Audit:**
   - Verify `CVE-2025-29927` DAL auth checks (not middleware-only), nonce CSP (`@nosecone/next`), SSRF (`guarded-fetch`), SQL migration lint (`squawk`), Semgrep SAST, and Core Web Vitals (`LCP < 2.0s`, `INP < 200ms`, `CLS < 0.05`).
6. **Phase 6 — Launch Checklist & Git Gate:**
   - Confirm SEO/Schema.org JSON-LD, `/llms.txt`, `sitemap.xml`, `404`/error boundaries, zero broken links, Lighthouse CI, and OWASP ZAP baseline cleanly, update `PROJECT_BRAIN.md`, and **HALT before committing**.

## 2. Targeted Skill Selection Guide
Load **only 3–4 relevant skills** per phase rather than reading every `.agents/skills/*` directory at once:
- *SDLC:* `writing-plans`, `test-driven-development`, `karpathy-guidelines`, `verification-before-completion`
- *Design & Motion:* (`apple-design` OR `impeccable`) + (`baseline-ui` OR `unslop`) + (`emil-design-eng` OR `gsap-*`) + `better-typography`
- *Security & Backend:* `nextjs-security`, `owasp-security`, `api-security-review`, `better-auth-best-practices`, `stripe-best-practices`, `postgres-best-practices`, `arcjet`, `turnstile-spin`
- *Launch & Quality:* `core-web-vitals`, `web-quality-audit`, `seo`, `seo-schema`, `seo-geo`, `resend`, `c15t`, `dast-nuclei`
