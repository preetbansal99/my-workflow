---
name: 06-clean-room-rebrand
description: Separate invariant structural and motion blueprints from swappable OKLCH brand skins and slot-budgeted content contracts, enforcing strict asset, font, contrast, and CI leak hygiene.
---

# 06 — Clean-Room Rebrand & IP Hygiene

Decouple **layout & motion engineering** from **target brand identity** so parity can be verified pixel-for-pixel under an `audit` skin and shipped cleanly under the target `brand` skin with zero leaked IP, domains, or broken contrast.

## 1. The 4-Layer Blueprint-vs-Brand-Skin Architecture

| Layer | Purpose | Canonical Location & Rules |
|---|---|---|
| **1. Invariant Structural Blueprint** | Section cadence, responsive grids, spacing scale, landmarks, and component DOM hierarchy | `src/sections/*`, `src/components/*`. Zero hardcoded brand strings, hex colors, or remote asset URLs inside layout components. |
| **2. Invariant Motion Blueprint** | Durations, easing curves, springs, stagger delays, and scroll-trigger thresholds | `src/blueprint/motion.ts`. Export typed constants consumed identically by both `audit` and `brand` skins. |
| **3. Swappable Brand Skin** | Perceptual **OKLCH** tokens mapped into Tailwind v4 `@theme inline` | `<html data-skin="audit">` vs `<html data-skin="brand">`. Define `--bg`, `--fg`, `--muted`, `--accent`, `--border`, `--font-display`, `--font-sans` per skin; bridge once via `@theme inline`. |
| **4. Typed Content Contracts** | Copy, CTA labels, navigation links, metadata, and media descriptors | `src/content/audit.json` and `src/content/brand.json` validated against a shared schema enforcing **±15% character and line-count slot budgets**. |

### Layer 3 Example (`@theme inline` + OKLCH Skin Tokens)

```css
@theme inline {
  --color-background: var(--skin-bg);
  --color-foreground: var(--skin-fg);
  --color-accent: var(--skin-accent);
  --font-display: var(--skin-font-display);
  --font-sans: var(--skin-font-sans);
}

:root[data-skin="audit"] {
  --skin-bg: oklch(0.98 0.004 260);
  --skin-fg: oklch(0.16 0.012 260);
  --skin-accent: oklch(0.56 0.21 255);
}

:root[data-skin="brand"] {
  --skin-bg: oklch(0.985 0.006 85);
  --skin-fg: oklch(0.18 0.015 35);
  --skin-accent: oklch(0.52 0.19 28);
}
```

### Layer 4 Slot-Budget Validation (`±15%`)
For every text slot in `audit.json` (`len = auditText.length`, `lines = expectedLines`), enforce in build/test:
- `brandText.length >= Math.floor(len * 0.85)` and `brandText.length <= Math.ceil(len * 1.15)` (with explicit exception only if a short label has `<= 12` chars, still bounded to avoid wrapping).
- Estimated line count must stay within `±15%` (or exact single-line lock for nav items, badges, and button labels).

---

## 2. Asset, Typography & Accessibility Hygiene

1. **Zero Target CDN Hotlinking**: Never reference target domains, CDNs (`cdn.sanity.io`, `images.ctfassets.net`, target S3/R2/Cloudflare buckets), or remote font stylesheets belonging to the reference site. All runtime assets must live locally in `src/assets/` or `public/media/` (or freshly generated/licensed brand assets).
2. **Self-Hosted Variable Fonts**: Install `@fontsource-variable/*` (or local self-hosted WOFF2) and pair fallback system fonts with calibrated metric descriptors (`size-adjust`, `ascent-override`, `descent-override`, `line-gap-override`) so font swap produces near-zero CLS.
3. **Clean Iconography**: Use **`lucide-react`** or **`@phosphor-icons/react`** (plus custom brand marks authored cleanly). Never copy proprietary `<svg>` icon sprites or target logo paths.
4. **Explicit Media Aspect Ratios**: Set explicit `aspect-ratio` (or `width` + `height` attributes) on every `<img>`, `<video>`, and media wrapper to lock layout geometry before decode.
5. **Automated WCAG AA Contrast Gate**: Run an automated OKLCH-to-sRGB relative luminance check across all `data-skin="brand"` foreground/background and UI pairs before release:
   - Normal text: **`>= 4.5:1`**
   - Large text (`>= 24px` or `>= 18.66px` bold), icons, borders, and interactive focus/control states: **`>= 3.0:1`**

---

## 3. Mandatory CI Leak & Wiring `grep` Gate

Run against the production build (`dist/` + `public/`) with `data-skin="brand"` active; fail CI on **any** match:

```bash
# Replace TARGET_BRAND / TARGET_DOMAIN / TARGET_CDN with values from audit metadata
LEAK_PATTERN='TARGET_BRAND|TARGET_DOMAIN|TARGET_CDN|target-favicon|og:url.*TARGET_DOMAIN'
if grep -rnE -i "$LEAK_PATTERN" dist/ public/; then
  echo "ERROR: Target brand, domain, CDN, favicon, or OG tag leaked into build output." >&2
  exit 1
fi

# Verify no unwired <form> elements exist in built HTML/JS bundles
if grep -rnE '<form(?![^>]*(onSubmit|action=))' src/ dist/; then
  echo "ERROR: Unwired <form> detected." >&2
  exit 1
fi
```

Check `<head>` explicitly:
- Brand `<title>`, `<meta name="description">`, `<link rel="icon">`, `<meta property="og:*">`, and `<meta name="twitter:*">` must all point exclusively to the rebranded identity and local/clean OG image.
