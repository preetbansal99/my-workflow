---
name: clone-design-overlay-framer-webflow
description: Platform overlay for extracting and rebuilding Framer (.framer-*, whileInView) and Webflow (Classic IX2 data-w-id JSON and GSAP IX3 useIX3Interactions / devlink-ix3.js) sites cleanly into semantic code.
---

# Framer & Webflow Extraction Overlay

Apply this overlay whenever the source site is built on **Framer** or **Webflow** (Classic IX2 or GSAP IX3).

## 1. Platform Detection

Run non-destructive DOM/script inspection before extracting tokens or motion:

- **Framer markers**: `meta[name="generator"][content*="Framer"]`, `[data-framer-hydrate-v2]`, `script[src*="framerusercontent.com"]`, `div[class*="framer-"]`, `ssr-variant` nodes.
- **Webflow markers**: `html[data-wf-site]`, `html[data-wf-page]`, `script[src*="webflow"]`, `.w-*` utility classes (`w-nav`, `w-container`, `w-layout-grid`, `w-dyn-list`).

---

## 2. Framer Extraction Rules

### A. Obfuscated `.framer-*` Class Normalization
- Framer compiles layout nodes into hashed utility classes such as `.framer-1a2b3c4` and `.framer-v-xyz`.
- **NEVER** preserve `.framer-*` hashes in `src/` components, `src/skins/*.css`, or `src/blueprint/motion.ts`.
- Resolve every section/component to a semantic identifier using DOM landmarks, `data-framer-name`, `aria-label`, heading text, or visual section index (e.g., `hero`, `feature-grid`, `testimonial-marquee`).
- Handle Framer's responsive variant nodes (`.ssr-variant`, `hidden-*` breakpoint wrappers) by extracting desktop (`1440px`) and mobile (`390px`) computed layouts separately instead of merging hidden duplicate DOM trees.

### B. `whileInView` & Scroll-Reveal Warmup Extraction
- Framer Motion `whileInView` and scroll-triggered layers frequently initialize at `opacity: 0` or offset `transform` until intersecting the viewport. Capturing immediately at `scrollY = 0` records invisible/collapsed sections.
- **Mandatory Warmup Scroll Pass**:
  1. Scroll smoothly from `y = 0` to `document.documentElement.scrollHeight` in viewport-fraction steps (e.g., `0.5 * innerHeight`), waiting `requestAnimationFrame` + intersection settle time (`~150–300ms`) at each band.
  2. Sample `opacity`, `transform`, and `getBoundingClientRect()` **before** and **after** each band enters view so `whileInView` initial/target states are captured accurately.
  3. Scroll back to `(0, 0)` (or re-verify top-to-bottom) before taking full-page / per-section verification screenshots.
- Record extracted reveal parameters (`initial`, `whileInView`, `viewport.once`, `transition.duration`, `transition.ease`, stagger delay) into `src/blueprint/motion.ts`.
- Distinguish continuous scroll-linked transforms (`useScroll` + `useTransform` on sticky/parallax wrappers) from one-shot `whileInView` reveals by sampling at `0%`, `25%`, `50%`, `75%`, and `100%` of the target section's scroll range.

---

## 3. Webflow Extraction Rules

### A. Classic IX2 vs. GSAP IX3 Detection
Always classify the interaction engine before extracting animations:

| Engine | Detection Signals | Primary Extraction Source |
|---|---|---|
| **Classic IX2** | `data-w-id="<uuid>"` attributes, `Webflow.require('ix2')`, embedded IX2 JSON (`events`, `actionLists`, `triggers`, `site.interactions`) in inline `<script>` or `webflow.*.js` | Embedded IX2 JSON + `data-w-id` DOM mapping |
| **GSAP IX3** | `useIX3Interactions`, `devlink-ix3.js`, `window.__wf_ix3`, `gsap` / `ScrollTrigger` registered alongside `data-wf-site` without Classic IX2 `actionLists` | `useIX3Interactions` / `devlink-ix3.js` config + live `gsap.globalTimeline` / `ScrollTrigger.getAll()` |

### B. Classic IX2 (`data-w-id` Embedded JSON) Extraction
1. Locate the IX2 JSON payload (inline JSON or `ix2.init(...)` block) and parse `events`, `actionLists`, and `targets`.
2. Map each `data-w-id` UUID to its semantic component selector in the extracted DOM.
3. Extract:
   - **Initial states** (`initialState: true` action groups: initial `opacity`, `x/y/z`, `scale`, `rotate`, `display`).
   - **Trigger types** (`PAGE_LOAD`, `SCROLL_INTO_VIEW`, `WHILE_SCROLLING`, `MOUSE_CLICK`, `MOUSE_HOVER`, `NAVBAR_OPEN`).
   - **Keyframes & timing**: action durations (ms), delays, stagger offsets, and easing curves (mapped to CSS/Motion `[x1, y1, x2, y2]` cubic-bezier arrays).
4. Write normalized entries to `src/blueprint/motion.ts` and drop Webflow's `data-w-id` runtime dependency.

### C. GSAP IX3 (`useIX3Interactions` / `devlink-ix3.js`) Extraction
1. Do **not** assume Classic IX2 `actionLists` exist when IX3 markers (`useIX3Interactions`, `devlink-ix3.js`, `gsap.registerPlugin(ScrollTrigger)`) are present.
2. Inspect `devlink-ix3.js` / `useIX3Interactions` interaction definitions and live `ScrollTrigger.getAll()` instances:
   - `trigger` element, `start` / `end` viewport offsets, `scrub` (boolean or smoothing seconds), `pin`, `toggleActions`.
   - `gsap.globalTimeline.getChildren(true, true, false)` tween targets, `vars` (`duration`, `ease`, `stagger`, `from`/`to` properties).
3. Translate IX3 timelines cleanly into `src/blueprint/motion.ts` (using GSAP `ScrollTrigger` or Framer Motion `useScroll`/`whileInView` per project stack) without importing Webflow-proprietary `devlink-ix3.js` shims.

### D. Webflow Layout & CMS Cleanup
- Replace `.w-container`, `.w-row`, `.w-col-*`, `.w-layout-grid`, and `.w-dyn-list` wrappers with clean semantic HTML + Tailwind/CSS Grid.
- Never load `webflow.js` or `d3e54v103j8qbb.cloudfront.net` CDN scripts in the rebuilt target app.
