# DESIGN — Aesthetic Direction, Tokens & Anti-Slop Contract

> Lock this file and get user approval BEFORE writing any UI components or CSS.

## 1. Selected Craft Stack (Strict 4-Slot Budget)
- **Taste Direction (pick 1):** `[apple-design | impeccable]`
- **Hard Guardrail (pick 1):** `[baseline-ui | unslop]`
- **Motion System (pick 1):** `[emil-design-eng | gsap-*]`
- **UI Primitives / Framework (pick 1):** `[vercel-react-best-practices | astro-best-practices | shadcn]`

## 2. Optical Typography & 8pt Spacing Rhythm
- **Display Font:** `[Self-hosted WOFF2 sans/serif, tight tracking -0.025em, balanced text-wrap]`
- **Body Font:** `[Self-hosted WOFF2 sans, measure 60ch–72ch, line-height 1.55]`
- **Mono Font (tabular figures for prices/stats):** `[font-variant-numeric: tabular-nums]`
- **8pt Rhythm Scale:** `4px, 8px, 16px, 24px, 32px, 48px, 64px, 96px, 128px`

## 3. Restrained Color Palette (Neutral Base + Single Brand Accent)
| Token | Light Mode | Dark Mode | WCAG 2.2 AA Contrast Note |
| --- | --- | --- | --- |
| `--surface-primary` | `#FFFFFF` / `#FBFBFD` | `#0A0A0C` | Primary page canvas |
| `--surface-elevated` | `#F5F5F7` | `#141417` | Subtle elevation border `1px` |
| `--ink-primary` | `#111113` | `#F5F5F7` | `>= 12:1` reading contrast |
| `--ink-muted` | `#52525B` | `#A1A1AA` | `>= 4.5:1` body/caption contrast |
| `--accent` | `[#0066CC / custom hex]` | `[lighter step]` | Single intentional brand CTA & focus ring |

## 4. Physics Motion & Anti-Slop Guarantees
- Animate **exclusively** `transform` and `opacity` (zero layout-property transitions); implement `@media (prefers-reduced-motion: reduce)` fallbacks.
- **Anti-Slop Checklist:** Zero generic purple/indigo/cyan AI gradients, zero repetitive card-grid icon soup, zero eyebrow-over-every-heading cliché, zero invented testimonials/metrics, zero dead forms.

## 5. Responsive & Screen State Inventory
- **Desktop (`1440px`) & Mobile (`390px`) Layouts:** Document key viewport adaptations cleanly.
- **Async UI States:** Explicit Loading, Empty, Error (with retry), Form Validation, and Branded `404` designs.
