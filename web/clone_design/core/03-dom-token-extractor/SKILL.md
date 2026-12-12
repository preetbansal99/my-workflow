---
name: dom-token-extractor
description: Phase 2 CSSOM, raw CSS/WOFF2, and multi-viewport design-token extractor. Combines dembrandt / design-extract patterns with Playwright CSSOM + network capture across 390px, 768px, 1440px, and desktopDark (800ms settle + toggle fallback), outputting Tailwind v4 @theme / @theme inline tokens and fallback font metric overrides.
---

# Phase 2 — DOM, CSSOM & Design Token Extractor

Extract authoritative typography, color, spacing, elevation, glassmorphism, pseudo-element, and fluid-scale tokens from the live DOM without dumping raw HTML into LLM context.

## CLI Execution
Prefer CLI extraction (`dembrandt` / `design-extract` or the bundled Playwright extractor) over verbose MCP DOM loops (~8x fewer tokens):
```bash
node core/03-dom-token-extractor/scripts/extract_design_system.mjs \
  --url https://example.com \
  --run-id my-run \
  --out .clone_cache
```
(Optional complementary CLI pass: `npx dembrandt <url> --json > .clone_cache/<run_id>/dom/dembrandt.json`.)

## Extraction Architecture
1. **Raw `.css` & `.woff2` Network Interception**:
   - Intercept every `.css` stylesheet and `.woff2` font response via Playwright before CSSOM resolution collapses expressions.
   - Preserve exact `clamp(...)` fluid typography/spacing expressions, `@font-face` declarations, `@media` breakpoint rules, and `:root` / `[data-theme]` custom properties.
   - Record all `.woff2` font URLs, weights, styles, and byte sizes in `fonts_manifest.json`.
2. **Multi-Viewport & Dark-Mode Matrix**:
   - Capture computed styles across **`390px`** (`390x844`), **`768px`** (`768x1024`), **`1440px`** (`1440x900`), and **`desktopDark`** (`1440x900`, `colorScheme: 'dark'`).
   - **800ms Dark-Mode Settle + Toggle Fallback**: Wait `800ms` after applying `prefers-color-scheme: dark` so CSS transitions settle. If root background luminance remains light, locate and click safe theme switches (`[data-theme-toggle]`, `[aria-label*="theme" i]`, `[aria-label*="dark" i]`) and wait another `800ms`.
3. **Multi-Region Weighting & Pseudo-Elements**:
   - Weight sampled elements across semantic regions (`hero` 1.5x, `header`/`section` 1.2x, `body`/`card` 1.0x, `button` 0.9x, `footer` 0.8x) so tiny badges never skew primary surface/text tokens.
   - Sample `backdrop-filter` (`-webkit-backdrop-filter`) and `::before` / `::after` pseudo-elements (gradient borders, glass overlays, dividers, custom markers).
4. **Tailwind v4 `@theme` + `@theme inline` Output**:
   - Emit `.clone_cache/<run_id>/dom/theme.css` using Tailwind v4 `@theme` for concrete palette/radius/shadow primitives and `@theme inline` for semantic aliases referencing CSS custom properties (`--color-bg`, `--color-fg`, `--font-sans`, `--font-mono`).
5. **Open-License Font Fallbacks (`font_fallbacks.json`)**:
   - Map proprietary fonts via `core/03-dom-token-extractor/font_fallbacks.json` (`Sohne`/`Neue Haas Grotesk` -> `Inter`/`Geist`, `Circular` -> `Plus Jakarta Sans`/`DM Sans`, `PP Editorial New` -> `Instrument Serif`, `GT America` -> `IBM Plex Sans`, mono -> `JetBrains Mono`/`Geist Mono`) and apply `@font-face` metric overrides (`size-adjust`, `ascent-override`, `descent-override`, `line-gap-override`) to hold `CLS <= 0.1`.

## Outputs (`.clone_cache/<run_id>/dom/`)
- `design_tokens.json` — Weighted multi-viewport tokens, `backdrop-filter`, `::before`/`::after`, and `desktopDark` deltas
- `raw_css_manifest.json` + `raw_css/` — Preserved `clamp()`, `@font-face`, `@media`, and `:root` vars
- `fonts_manifest.json` — Captured `.woff2` assets & fallback mapping recommendations
- `theme.css` — Tailwind v4 `@theme` + `@theme inline` scaffold
