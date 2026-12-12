---
name: 05-component-state-parity
description: Implement interactive UI components, routing, URL state, forms, and Tailwind v4 + React 19 patterns with full functional parity and zero dead stubs.
---

# 05 — Component & State Parity

Match every interactive component's behavior, state transitions, URL persistence, keyboard navigation, and validation—with modern React 19 and Tailwind CSS v4 primitives.

## 1. Target Stack Selection

Choose the simplest target architecture that matches the probed site's runtime needs:

| Profile | Target Stack | When to Choose |
|---|---|---|
| **Default** | **Vite + React 19 + React Router v7 + Tailwind CSS v4** | Standard SPAs, interactive marketing + product showcases, client-side routes, fast HMR parity loops. |
| **Static Editorial** | **Astro + React islands** | Content-heavy editorial sites where most sections are static HTML/CSS and only isolated widgets need React hydration. |
| **Full-Stack SSR** | **Next.js App Router** | **ONLY** if server-side rendering (SSR), server-enforced authentication/session gates, or backend API route handlers are genuinely required. |

---

## 2. Standard Primitives & State Libraries

- **UI Primitives**: Use **`shadcn/ui` Base UI** (`@base-ui/react`, `base-vega` style) for dialogs, popovers, selects, accordions, tabs, tooltips, and menus. Never hand-roll `<div role="button">` or ad-hoc focus traps when Base UI provides accessible state management.
- **Carousels**: Use **Embla Carousel** (`embla-carousel-react`). Enforce non-visible slide focus isolation:
  - Set `aria-hidden={!isVisible}` on off-screen slides.
  - Set `tabIndex={isVisible ? 0 : -1}` (or `inert`) on all interactive descendants inside off-screen slides so keyboard users never tab into hidden cards.
- **Toasts / Notifications**: Use **`sonner`** (`<Toaster />` + `toast()`). **Never** install or use legacy `shadcn/ui` Toast (`@radix-ui/react-toast`).
- **URL Query State**: Use **`nuqs`** (`useQueryState`, `useQueryStates`) for filters, search inputs, active tabs, sort orders, and pagination so shareable URLs and browser Back/Forward maintain exact state parity.
- **Forms & Validation**:
  - Standard forms: native React 19 **`FormData`** + **Zod** schema parsing (`schema.safeParse(Object.fromEntries(formData))`) with field-level inline errors.
  - Complex dynamic / multi-step forms: **React Hook Form + Zod** (`@hookform/resolvers/zod`).

---

## 3. Tailwind CSS v4 + React 19 Baseline

### CSS Entry & Base Layer
Start the main stylesheet with Tailwind v4 imports—no legacy `tailwind.config.js` required:

```css
@import "tailwindcss";
@import "tw-animate-css";

@layer base {
  /* Tailwind v4 Preflight resets button cursor to default; restore pointer affordance */
  button:not(:disabled),
  [role="button"]:not([aria-disabled="true"]) {
    cursor: pointer;
  }
}
```

### React 19 Prop & Type Rules
- **`ref` as a standard prop**: Accept `ref?: React.Ref<HTMLButtonElement>` directly in component props. **Never** wrap new components in `React.forwardRef`.
- **Pin React 19 type packages**: Lock `@types/react` and `@types/react-dom` to **identical `19.x` versions** in `package.json` (`devDependencies` + `overrides`/`resolutions`) so transitive dependencies cannot introduce conflicting React 18/19 `ReactNode` or `RefObject` types.

### Above-the-Fold Hero Entrances (No JS `opacity: 0` Freeze)
- Drive above-the-fold hero entrances with **pure CSS `@keyframes`** (`animation-fill-mode: both`, subtle `translateY` + `opacity`) so SSR/first-paint renders immediately without waiting for JS hydration or `IntersectionObserver` triggers.
- Never initialize above-the-fold hero headings or primary CTAs at `opacity: 0` controlled solely by JS.

---

## 4. Zero-Stubs Gate (Mandatory Before Verification)

Every rendered link, button, tab, accordion, drawer, carousel control, and form must be genuinely wired. Reject and fix before running parity QA:
- Zero `href="#"` or `href="javascript:void(0)"` anchors.
- Zero empty/no-op handlers (`onClick={() => {}}`, `// TODO`, `console.log('clicked')` placeholders).
- Zero internal `<Link>` or `<a href="/...">` routes that resolve to 404 or blank fallback views.
- Zero unwired `<form>` elements (every form must validate input, show feedback via inline errors + `sonner` toast, and execute a real or cleanly mocked deterministic submission handler).
