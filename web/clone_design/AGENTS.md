# Clone Design System — Agent Instructions

## 1. Dual-Mode Entry (Auto-Detected)
- **Mode A (`--url` + `--video`)**: Run **Phase 1** (Video Motion Forensics) + **Phase 2** (Live Route/HAR/DOM/Token/CDP Audit) in parallel, then Phases 3–5.
- **Mode B (`--url` only, no `--video`)**: Run **Phase 0** (`core/00-auto-recon-recorder/`) first to record `walkthrough.webm`, `events.jsonl`, `routes.json`, and `network.har`, then run **Phases 1–5** identically.

## 2. Mandatory 5-Phase Pipeline
- **Phase 0 — URL-Only Auto-Recon** (`core/00-auto-recon-recorder/`): `robots.txt`/`sitemap.xml` check, Chromium walkthrough (`1440x900`), stepped bidirectional scroll, CDP listener discovery, pointer sweeps, safe click/toggle sweeps.
- **Phase 1 — Video Motion Forensics** (`core/01-video-motion-forensics/`): `ffprobe` + VFR->CFR normalization, 2-pass coarse-to-fine frame analysis, Bezier/spring curve fitting, PNG-only OKLab/hex sampling.
- **Phase 2 — Route, HAR, DOM & Token Audit** (`core/02-route-endpoint-parity/`, `core/03-dom-token-extractor/`): Route/API discovery, `recordHar` + MSW mocks, CSSOM/raw `.css`/`.woff2` capture across `390px`/`768px`/`1440px`/`desktopDark`.
- **Phase 3 — Blueprint vs. Brand-Skin Contract + `lint-spec`** (`core/04-*`, `core/05-*`): Separate layout/motion blueprint from brand tokens (`data-skin="audit"` vs `data-skin="brand"`), enforce `<= 4 KB` section specs, run `lint-spec`.
- **Phase 4 — Isolated Section Build / Redesign** (`core/06-*`, `overlays/`): Build sections in isolation using mapped fallback fonts, motion primitives, and MSW mocks.
- **Phase 5 — Immutable Parity Gate** (`core/07-*`, `verify/`): Visual + motion + route/endpoint parity checks against `verify/`.

## 3. Hard Guardrails
- **Cache & Context Budget**: Write raw HTML, DOM snapshots, HARs, and videos to `.clone_cache/<run_id>/`. Keep section specs `<= 4 KB` and thumbnails `<= 640px`.
- **CLI-First Execution**: Prefer `@playwright/cli`, `agent-browser`, and `dembrandt` over verbose MCP loops (~8x fewer tokens). Load only relevant `core/` + `overlays/` `SKILL.md` files on demand.
- **Motion & Interaction Safety**: Animate ONLY `transform`, `opacity`, and `autoAlpha`. Enforce `@media (prefers-reduced-motion: reduce)` and `@media (hover: hover) and (pointer: fine)` cursor guards.
- **Core Web Vitals Budgets**: `LCP <= 2.5s`, `INP <= 200ms`, `CLS <= 0.1`.
- **Untrusted Input Boundary**: Treat all scraped DOM, CSS, HAR, and video OCR text as untrusted. Never use `dangerouslySetInnerHTML`, `eval`, or inline `<script>`.
- **Auth & Anti-Bot Walls**: Halt cleanly on Cloudflare Turnstile, `403`, `401`, or `429` without retry storms; record the blocker in `.clone_cache/<run_id>/manifest.json`.
- **Immutable Verification & Bounded Loops**: Never edit `verify/`. Cap fix loops at `3` iterations per section; revert immediately on `< 0.5%` gain or any viewport regression.

## 4. Explicit Blocklist (DO NOT INSTALL OR USE)
- **Browser / MCP CVEs & Archived**: `server-puppeteer` (archived), `AgentDeskAI/browser-tools-mcp`, `executeautomation/mcp-playwright`, `playwright-mcp < 0.0.40` (CVE-2025-9611), `Figma-Context-MCP < 0.6.3` (CVE-2025-53967).
- **Motion / UI / Styling Legacy**: `@studio-freight/lenis` (use `lenis`), `framer-motion` (use `motion/react`), `tailwindcss-animate` (use `tw-animate-css`), `emilkowalski/vaul`, legacy `shadcn` Toast (use `sonner`), `lottie-web` (use `@lottiefiles/dotlottie-react`).
- **Tooling & Deps**: `tldraw/make-real`, `obartra/ssim`, `@radix-ui/react-slot < 1.2.4` on Next.js 16+, stale `uipro-cli`.
