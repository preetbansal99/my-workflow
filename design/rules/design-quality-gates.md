---
trigger: always_on
description: Mandatory Design & Anti-Slop quality floor — accessibility, contrast, token discipline, zero fake metrics, and live browser redline checks.
---

# Design Quality Gates & Anti-Slop Floor (Always-On)

## 1. Hard Floor (Never Ship If Broken)
- **WCAG Contrast:** Text and essential UI icons meet at least **4.5:1** contrast (3:1 for large text >= 18pt / 14pt bold) in both light and dark modes.
- **Visible Keyboard Focus:** Every interactive element (`button`, `a`, `input`, custom controls) has an unmistakable `:focus-visible` indicator and logical `Tab` order.
- **Reduced Motion:** Respect `@media (prefers-reduced-motion: reduce)` — disable non-essential parallax, loops, and sweeping animations.
- **Responsive Parity:** Clean layout across mobile (`375px`), tablet (`768px`), and desktop (`1280px+`) with zero horizontal overflow or clipped controls.
- **Zero Fake Content:** Never invent metrics, user counts, fake testimonials, placeholder awards, or dead forms that pretend to submit without real wiring.

## 2. Anti-Slop Guardrails
- **Ban Default AI Clichés:** No default purple/indigo AI gradients, no gratuitous neon glows, and no emoji-stuffed labels or headings.
- **Break Repetitive Templates:** Never stamp an uppercase tracked "eyebrow" pill above every single heading, highlight one word in a different color on every hero, or force a cookie-cutter newsletter footer onto pages whose job isn't email signup.
- **Token Discipline:** Unify spacing, radii, typography, and colors through semantic CSS custom properties / theme tokens — never leave mismatched multi-author component styles on the same screen.

## 3. Mandatory Browser Verification
Before marking any UI work complete:
1. Inspect the rendered UI in a **real browser** (or desktop WebView / Playwright capture — never from code reading alone).
2. Run an **Unslop redline pass** (`design/skills/unslop/`) across desktop and mobile viewports and fix layout, contrast, token, or alignment issues before handoff.
