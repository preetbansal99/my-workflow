# Rule 03: Core Web Vitals, Technical SEO / GEO & Production Launch Gates

> Speed, crawlability, AI-search readiness, and zero-defect production verification before DNS cutover.

## 1. Core Web Vitals Budgets (Mandatory Targets)
- **LCP (Largest Contentful Paint):** `< 2.0s` (preload hero image/font carefully, inline critical CSS, SSR/edge stream dynamic content without blocking hero paint)
- **INP (Interaction to Next Paint):** `< 200ms` (minimize client JS bundle, defer non-critical third-party scripts, avoid heavy main-thread hydration loops)
- **CLS (Cumulative Layout Shift):** `< 0.05` (explicit width/height or CSS `aspect-ratio` on all images/media/embeds; size skeleton placeholders identically to final layouts)

## 2. Media & Typography Optimization
- Serve responsive **`AVIF` / `WebP`** assets via framework `<Image>` pipelines (`sizes` attribute accurately declared; never ship unresized 4MB hero PNGs).
- Self-host **subsetted WOFF2 webfonts** (`@fontsource` or `next/font`) with metric-matched fallback stacks to eliminate FOIT/CLS.

## 3. Technical SEO, Structured Data & GEO Readiness
- Emit complete canonical tags, OpenGraph / Twitter cards (verified against real dynamic/static preview images), `robots.txt`, and XML `sitemap.xml`.
- Include valid **JSON-LD Schema.org** markup (`Organization`, `WebSite`, `Product`, `SoftwareApplication`, `FAQPage`, `Article`) validated cleanly with zero broken properties.
- Ship clean **`/llms.txt`** (plus structured Markdown/docs endpoints where relevant) for **Generative Engine Optimization (GEO)** across AI answer engines.

## 4. Resilience & Pre-Launch Gate
- Implement branded `404` and graceful error boundaries (`error.tsx` / `global-error.tsx`) — never expose raw framework stack traces.
- Verify **0 broken internal/external links**, clean Lighthouse CI scores (`Performance >= 95`, `Accessibility = 100`, `Best Practices = 100`, `SEO = 100`), and clean **OWASP ZAP** baseline DAST pass against the staging/preview URL before launch.
