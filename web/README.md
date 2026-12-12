# Production Website Engineering Workflow Kit

A **100% self-contained, zero-symlink kit** for building **high-converting, anti-AI-slop, Apple-grade full-stack business websites** with defense-in-depth web/backend security, Core Web Vitals optimization, and automated SecOps + Visual QA pipelines.

## Directory Layout

```text
web/
├── AGENTS.md                         # 6-phase execution protocol + 4-slot UI skill budget
├── README.md
├── DESIGN.template.md                # Optical typography, 8pt rhythm, restrained palette & motion contract
├── PROJECT_BRAIN.web.template.md     # Stack, security posture, RLS & Web Vitals record
├── .agents/
│   ├── rules/
│   │   ├── 01-anti-ai-slop-and-apple-craft.md
│   │   ├── 02-unhackable-web-and-backend.md
│   │   └── 03-performance-seo-and-launch.md
│   ├── skills/                       # 79 curated physical skill packs (Craft, Motion, OWASP, Auth, DB, SEO)
│   └── mcp.template.json             # chrome-devtools, agent-browser, a11y-mcp, motion, postgres-mcp, sentry
└── ci/
    └── web-secops-and-quality.yml    # Harden-runner, zizmor, secrets/OSV/Socket/Semgrep, squawk, Playwright+axe, LHCI, ZAP
```

## Quick Start

Copy into any new or existing website repo physically (zero symlinks):

```bash
cp -R /Users/preetbansal/Downloads/my-workflow/web/.agents /path/to/website/.agents
cp /Users/preetbansal/Downloads/my-workflow/web/AGENTS.md /path/to/website/AGENTS.md
cp /Users/preetbansal/Downloads/my-workflow/web/DESIGN.template.md /path/to/website/DESIGN.md
cp /Users/preetbansal/Downloads/my-workflow/web/PROJECT_BRAIN.web.template.md /path/to/website/PROJECT_BRAIN.md
mkdir -p /path/to/website/.github/workflows
cp /Users/preetbansal/Downloads/my-workflow/web/ci/web-secops-and-quality.yml /path/to/website/.github/workflows/
```

If the website shares an API or PostgreSQL cluster with mobile/desktop/bot clients, also run:

```bash
/Users/preetbansal/Downloads/my-workflow/backend/scripts/wire-backend.sh --target /path/to/website --client web
```

## Key Safeguards Built In
- **Single Coherent Craft System:** Strict 4-slot skill budget (`apple-design`/`impeccable` + `baseline-ui`/`unslop` + `emil-design-eng`/`gsap` + framework skill) prevents conflicting style rules.
- **2026 Web CVE & Backend Hardening:** Enforces `CVE-2025-29927` DAL auth re-checks (never middleware-only), `@opennextjs/cloudflare >= 1.17.1` (`CVE-2026-3125`), `@nosecone/next` nonce CSP, Turnstile + `@upstash/ratelimit`, `ENABLE + FORCE ROW LEVEL SECURITY`, `vercel-labs/guarded-fetch` SSRF prevention, and Stripe `2026-11-18.endive` webhook safety.
- **Mandatory Live QA & SecOps CI:** Desktop (`1440px`) + Mobile (`390px`) Playwright screenshots, `axe-core` WCAG 2.2 AA, `impeccable detect`, Lighthouse CI, Semgrep, Squawk SQL lint, Socket/OSV supply-chain scans, and OWASP ZAP baseline checks.
