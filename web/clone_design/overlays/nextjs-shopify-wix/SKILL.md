---
name: clone-design-overlay-nextjs-shopify-wix
description: Platform overlay for Next.js (self.__next_f.push Flight stripping), Shopify (pure-HTTP /products.json + /meta.json, Hydrogen detection, mock.shop fixtures), Wix Thunderbolt (comp-* and :root --color_N normalization), and Cloudflare Turnstile 403 early-halt rules.
---

# Next.js, Shopify & Wix Extraction Overlay

Apply this overlay whenever extracting or cloning **Next.js**, **Shopify**, or **Wix Thunderbolt** sites, or when encountering **Cloudflare Turnstile / 403** gates.

## 1. Cloudflare Turnstile & `403` Early-Halt Rule (Mandatory)

Check HTTP status and response headers/DOM on the very first probe:

- **Block signals**:
  - HTTP `403` or `503` with `cf-mitigated: challenge`, `Server: cloudflare`, or `cf-ray` challenge response
  - DOM/script markers: `challenges.cloudflare.com/turnstile`, `.cf-turnstile`, `Just a moment...`, `Checking your browser`, `Enable JavaScript and cookies to continue`
- **Strict Early-Halt Policy**:
  1. **NEVER** run retry loops, exponential retry storms, header/User-Agent spoofing rotations, or automated CAPTCHA/Turnstile bypasses.
  2. Immediately halt automated HTTP fetches and headless browser navigation to that origin on the **first** Turnstile/`403` challenge response.
  3. Record `"status": "blocked_turnstile"` in `.clone_cache/` and pivot cleanly to user-supplied inputs (`--mode video` recordings, local saved HTML/HAR, or screenshots).

---

## 2. Next.js (`self.__next_f.push` Flight Stripping)

- **Detection**:
  - App Router: `script` tags calling `self.__next_f.push(...)`, `/_next/static/chunks/app/`
  - Pages Router: `<script id="__NEXT_DATA__" type="application/json">`
- **Hard Rule — Never Patch Mirrored HTML**:
  - **NEVER** copy, regex-patch, or ship mirrored Next.js HTML or `self.__next_f.push(...)` React Server Component (RSC) Flight payloads in the target repo.
  - Flight chunks embed upstream module IDs, server action hashes, internal file paths, and hydration trees that break immediately when edited or rehosted.
- **Extraction Workflow**:
  1. Read rendered DOM semantics and (read-only) parsed copy/media metadata from `__NEXT_DATA__` or Flight payload strings solely to populate `src/content/audit.json`.
  2. Strip all `/_next/` scripts, `self.__next_f.push` blocks, and `__NEXT_DATA__` blobs before token/layout synthesis.
  3. Author fresh, idiomatic components in `src/` driven by `src/content/brand.json` and `src/skins/brand.css`.

---

## 3. Shopify & Hydrogen

### A. Detection
- **Liquid / Online Store 2.0**: `window.Shopify`, `cdn.shopify.com`, `.shopify-section`, `shopify-payment-button`.
- **Hydrogen (Headless)**: `__remixContext`, `oxygen` edge headers, `@shopify/hydrogen` bundles, `/api/*/graphql.json` Storefront API calls, without classic `.shopify-section` wrappers.

### B. Pure-HTTP Catalog & Metadata Extraction
- Before launching a full headless crawl for product/collection pages, query Shopify's unauthenticated JSON endpoints over plain HTTP (respecting rate limits and halting immediately on `403`/`429`):
  - `GET /meta.json` — shop name, currency, country, published theme metadata
  - `GET /products.json?limit=250` (paginate `?limit=250&page=2` while non-empty) — titles, handles, variants, prices, images, tags
  - `GET /collections.json?limit=250` (when exposed) — collection taxonomy
- Store normalized catalog extracts in `.clone_cache/` and `src/content/audit.json`.

### C. Hydrogen & `mock.shop` Fixtures
- When **Hydrogen** is detected, treat the site as an SSR React/Remix app (extract rendered layout + loader JSON read-only; do not look for Liquid sections).
- **Never** embed live merchant Storefront access tokens or proxy checkout mutations to the upstream store.
- For interactive storefront demos or `brand` clones without a dedicated backend, seed product/collection/cart fixtures from **`https://mock.shop`** (Shopify's official unauthenticated Storefront API mock / cached static JSON fixtures in `src/content/`).

---

## 4. Wix Thunderbolt Normalization

- **Detection**: `meta[name="generator"][content*="Wix"]`, `X-Wix-Request-Id`, `wix-thunderbolt`, `#SITE_CONTAINER`, `[id^="comp-"]`, `.wixui-*`.

### A. `comp-*` & Thunderbolt Mesh Cleanup
- Wix Thunderbolt assigns generated IDs (`#comp-l8x9abcd`) and absolute pixel-positioned mesh grids (`data-mesh-id`, `--pinned-layer-in-container`).
- **NEVER** keep `comp-*` IDs, `wixui-*` classes, or fixed-pixel mesh wrappers in `src/`.
- Map each `comp-*` region to a semantic component (`site-header`, `hero-banner`, `pricing-cards`, `site-footer`) and replace mesh coordinates with responsive CSS Grid / Flexbox layouts.

### B. `:root --color_N` & `--font_N` Token Normalization
- Wix stores theme palettes on `:root` as numbered variables (`--color_0` through `--color_45`, often raw `R, G, B` triplets consumed via `rgb(var(--color_11))`) and typography as `--font_0` through `--font_9` (compound CSS `font` shorthand strings).
- Resolve every referenced `--color_N` and `--font_N` from computed styles into semantic CSS custom properties in `src/skins/audit.css` (`--bg-canvas`, `--surface-card`, `--text-primary`, `--accent-primary`, `--font-display`, `--font-body`) and re-theme cleanly in `src/skins/brand.css`.
