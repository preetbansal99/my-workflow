---
name: 04-cursor-scroll-motion
description: Reverse-engineer, architect, and implement cursor interactions, scroll choreography, and state transitions using a 4-pass CDP probe, a strict native-CSS -> motion/react -> GSAP+Lenis stack split, and pointer/reduced-motion gated recipes.
---

# 04 — Cursor, Scroll & Motion Parity

Reproduce kinetic feel with exact timings, curves, and interaction drivers—while keeping the runtime minimal, accessible, and leak-free.

## 1. The 4-Pass Interaction Probe

Before writing any animation code, probe the target page via Playwright + Chrome DevTools Protocol (CDP) to record ground-truth behavior rather than guessing easing or triggers.

1. **Pass 1 — Listener Discovery (`DOMDebugger.getEventListeners`)**
   - Attach a CDP session (`context.newCDPSession(page)`).
   - Resolve interactive and kinetic nodes (`a`, `button`, `[role]`, `[data-cursor]`, `[data-reveal]`, cards, sticky/scroll wrappers) via `DOM.getDocument` / `DOM.querySelectorAll`.
   - Call `DOMDebugger.getEventListeners({ objectId })` to inventory actual bound listeners (`pointermove`, `mousemove`, `mouseenter`, `mouseleave`, `scroll`, `wheel`, `touchstart`, `keydown`) and their ancestor delegation targets.

2. **Pass 2 — Pseudo-State Capture (`CSS.forcePseudoState`)**
   - For every interactive selector, force `:hover`, `:focus-visible`, and `:active` individually via CDP `CSS.forcePseudoState({ nodeId, forcedPseudoClasses: [...] })`.
   - Record computed style deltas (`transform`, `opacity`, `color`, `backgroundColor`, `borderColor`, `boxShadow`, `clipPath`, `filter`, `textDecorationColor`) and transition metadata (`transitionDuration`, `transitionTimingFunction`, `transitionDelay`).

3. **Pass 3 — Pointer Sweep, `document.getAnimations()` & CSS Variable Drivers**
   - Sweep the pointer smoothly across target hitboxes using interpolated mouse movement:
     ```ts
     await page.mouse.move(box.x + box.width * 0.5, box.y + box.height * 0.5, { steps: 12 });
     ```
   - During the sweep, inspect active Web Animations and CSS transitions with `document.getAnimations()` (`playState`, `effect.getKeyframes()`, `effect.getTiming()` for `duration`, `easing`, `delay`, `fill`).
   - Sample CSS custom-property drivers via `getComputedStyle(el)` before/during/after sweep (e.g., `--mouse-x`, `--mouse-y`, `--mx`, `--my`, `--tilt-x`, `--tilt-y`, `--scroll-progress`).

4. **Pass 4 — Bidirectional Scroll Stepping & 25fps `ffmpeg` Contact Sheets**
   - Step scroll downward (`0 -> scrollHeight`) and back upward (`scrollHeight -> 0`) in fixed increments (e.g., `120px` or `0.1 * innerHeight`), logging threshold positions where elements pin, unpin, scrub, or reverse.
   - Record a Motion Mode video (`recordVideo`) during the scroll + hover run, then extract 25fps `ffmpeg` contact sheets to inspect stagger cadence, overshoot, and pin/unpin seams frame-by-frame:
     ```bash
     ffmpeg -i motion-capture.webm -vf "fps=25,scale=640:-1,tile=5x5" contact-sheet-%03d.png
     ```

---

## 2. Target Stack Split (Lowest-JS Layer Wins)

Use the lightest layer that faithfully reproduces the probed motion:

| Layer | When to Use | Rules & Primitives |
|---|---|---|
| **Native CSS** | Simple state transitions, mount entries, progress bars, scroll reveals, route/DOM morphs | `@starting-style` for entry transitions; `animation-timeline: scroll()` and `animation-timeline: view()` for scroll-linked motion; View Transitions API (`document.startViewTransition` / `@view-transition`) for layout/page morphs. Zero JS runtime overhead. |
| **`motion/react`** | Component-level springs, gesture physics, mount/unmount presence, shared-element morphs | Use `motion` from `motion/react` with `AnimatePresence` and `layoutId`. Wrap the application root in `<MotionConfig reducedMotion="user">`. Animate GPU-composited properties (`transform`, `opacity`, `clip-path`). |
| **GSAP + `lenis`** | Multi-element timelines, scroll pinning/scrubbing, layout FLIP, kinetic text splits, high-frequency pointer followers | Plugins: `ScrollTrigger`, `Flip`, `SplitText`, `gsap.quickTo`. Pair with `lenis` under a single RAF loop (below). |

### Single-RAF `lenis` + `GSAP` Wiring & Cleanup Contract

Never run competing `requestAnimationFrame` loops for `lenis` and `gsap`.

```tsx
import { useEffect, useRef } from 'react';
import gsap from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import { useGSAP } from '@gsap/react';
import Lenis from 'lenis';

gsap.registerPlugin(ScrollTrigger, useGSAP);

export function useSmoothMotionRoot() {
  const rootRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const isTouch = window.matchMedia('(hover: none) and (pointer: coarse)').matches;
    const prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (isTouch || prefersReduced) return; // Native scroll on touch & reduced motion

    const lenis = new Lenis({
      smoothWheel: true,
      syncTouch: false,
    });

    lenis.on('scroll', ScrollTrigger.update);

    const tick = (time: number) => {
      lenis.raf(time * 1000);
    };
    gsap.ticker.add(tick);
    gsap.ticker.lagSmoothing(0);

    return () => {
      gsap.ticker.remove(tick);
      lenis.destroy();
    };
  }, []);

  useGSAP(
    () => {
      // Scoped ScrollTrigger / SplitText / Flip / quickTo timelines here
    },
    { scope: rootRef }
  );

  return rootRef;
}
```

Mandatory rules:
- **Nested scroll containers** (modals, drawers, command palettes, scrollable code blocks): add `data-lenis-prevent` so wheel events do not hijack or lock inner scrolling.
- **Cleanup**: always wrap component-level GSAP code in `useGSAP(() => { ... }, { scope })` so React 19 StrictMode mounts/unmounts revert `ScrollTrigger` instances and inline styles cleanly.
- **Native scroll on touch**: never hijack touch scrolling; keep `syncTouch: false` and gate `Lenis` instantiation behind fine-pointer checks.

---

## 3. Cursor & Pointer Recipes

Every custom cursor, magnetic pull, 3D tilt, and radial spotlight **MUST** be gated behind both capability and preference checks:

```css
@media (hover: hover) and (pointer: fine) and (prefers-reduced-motion: no-preference) {
  /* Enable pointer-driven effects only on fine-pointer non-reduced devices */
}
```

In JS, guard listeners with:
```ts
const allowPointerFX =
  window.matchMedia('(hover: hover) and (pointer: fine)').matches &&
  !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
```

### Recipe A — Magnetic Buttons (`quickTo`)
- Compute offset from button center clamped to max pull radius (e.g., `0.25–0.35` of delta), driving `gsap.quickTo(btn, 'x', { duration: 0.35, ease: 'power3.out' })` and `y`.
- Optionally shift inner label at `0.5x` of outer pull for depth; snap back to `(0, 0)` on `pointerleave` with an elastic/out curve.

### Recipe B — `mix-blend-mode: difference` Cursor Follower
- Render a fixed, `pointer-events: none`, `aria-hidden="true"` element at `z-50` with `mix-blend-mode: difference` and light foreground (`#ffffff` / `oklch(1 0 0)`).
- Position strictly via `transform: translate3d(x, y, 0)` (`gsap.quickTo` on `x`/`y`, never `top`/`left`).
- Read `[data-cursor="expand" | "label" | "hidden"]` via delegated `pointerover`/`pointerout` to morph scale without re-binding per-node listeners.

### Recipe C — 3D Perspective Tilt
- Apply `perspective(900px)` on the outer wrapper or transform string; map normalized pointer coordinates `[-0.5, 0.5]` to bounded `rotateX` / `rotateY` (`±6deg` max) via `quickTo`.
- Reset `rotateX: 0, rotateY: 0` on `pointerleave` and avoid `will-change: transform` permanently on dozens of off-screen cards.

### Recipe D — `--mouse-x` / `--mouse-y` Radial Spotlights
- Update `--mouse-x` and `--mouse-y` in pixels relative to the card bounding rect (batched in `requestAnimationFrame` or `pointermove` with `getBoundingClientRect()` cached on enter).
- Render the highlight strictly in CSS:
  ```css
  .spotlight-card::after {
    background: radial-gradient(
      360px circle at var(--mouse-x, -999px) var(--mouse-y, -999px),
      oklch(from var(--color-accent) l c h / 0.16),
      transparent 70%
    );
  }
  ```
