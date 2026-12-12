# Rule 01: Anti-AI-Slop Discipline & Apple-Grade Design Craft

> Restrained, crisp visual execution driven by one coherent taste system rather than competing UI heuristics.

## 1. Strict Skill Selection Budget
**NEVER load 4+ overlapping broad design/taste skills into context at once.** For every website or feature UI task, select **at most one skill from each slot**:
1. **1 Taste Direction:** `apple-design` **OR** `impeccable`
2. **1 Hard Guardrail:** `baseline-ui` **OR** `unslop`
3. **1 Motion Skill:** `emil-design-eng` **OR** `gsap-*` (`gsap-core`/`gsap-react`/`gsap-scrolltrigger`)
4. **1 Stack / UI Primitive Skill:** `vercel-react-best-practices` / `astro-best-practices` / `shadcn`

## 2. Lock `DESIGN.md` Before Writing Any UI Code
Never generate components, landing pages, or CSS until `DESIGN.md` is authored and approved:
- **Optical Typography Scale:** Intentional display-to-body contrast ratio, crisp line-height/tracking adjustments per optical size, maximum readable measure (`60ch–72ch`), self-hosted subsetted WOFF2 fonts (`font-display: swap`).
- **8pt Spacing Rhythm:** Align spacing, radii, and section cadence strictly to an 8px grid (`4, 8, 16, 24, 32, 48, 64, 96, 128px`) with generous negative space.
- **Color & Surface Restraint:** Neutral surface/ink base + **single intentional brand accent** (dark & light mode parity verified for WCAG 2.2 AA `>= 4.5:1` / `>= 3:1` contrast).
- **Hard Anti-Slop Bans:**
  - ZERO generic purple/indigo/cyan AI gradients or gratuitous neon glows.
  - ZERO 3-column bento/icon-card grids stuffed with Lucide icons on every landing section.
  - ZERO eyebrow badges stacked over every heading.
  - ZERO invented metrics, fake customer quotes, placeholder avatars, or dead non-submitting forms.
- **Hardware-Accelerated Physics Motion Only:** Animate exclusively `transform` and `opacity` (never `top`/`left`/`width`/`height`/`box-shadow` layout thrashing), use grounded spring/cubic curves, and honor `@media (prefers-reduced-motion: reduce)` unconditionally.

## 3. Mandatory Live Visual & Accessibility QA Loop
Before marking any UI task done, verify the **rendered build** (never judge from JSX source alone):
1. Capture full-page and above-the-fold screenshots at **Desktop (`1440px`)** and **Mobile (`390px`)** via Playwright / Chrome DevTools MCP / `agent-browser`.
2. Run **`axe-core`** WCAG 2.2 AA audit (zero critical/serious violations), verify visible `:focus-visible` keyboard navigation, confirm zero horizontal scroll overflow (`scrollWidth <= innerWidth`), confirm webfont loading, and check contrast pairs.
3. Run **`npx impeccable detect`** (and fix any flagged visual-slop, hierarchy, or spacing issues before shipping).
