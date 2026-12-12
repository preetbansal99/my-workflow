---
name: 07-parity-verification-loop
description: Run the immutable ../../verify/ two-mode parity loop (Layout Mode frozen pixelmatch 10-band triage + Motion Mode FFmpeg SSIM & PyTorch LPIPS comparison) under strict anti-oscillation and iteration-cap rules.
---

# 07 — Parity Verification Loop

Verify visual layout and motion choreography objectively against the reference capture using the **immutable** harness at `../../verify/` (i.e., `verify/` at repository root).

> **Immutable Harness Contract**: Read `../../verify/AGENT_PARITY_RULES.md` before executing. Coding agents **must never** edit, weaken, bypass, or alter thresholds inside `verify/`. Fix the implementation—never the test suite.

## 1. Two-Mode Capture Protocol

Never conflate static layout capture with live motion capture.

| Mode | Purpose | Playwright Settings | Prohibited |
|---|---|---|---|
| **Layout Mode** (Pixel-Diff QA) | Deterministic full-page geometry, typography, spacing, and settled scroll-reveal pixel comparison | `page.screenshot({ fullPage: true, animations: 'disabled', caret: 'hide', scale: 'css' })` after stepping scroll to trigger & settle reveals | **NEVER** use `reducedMotion: 'reduce'` (or `emulateMedia({ reducedMotion: 'reduce' })`) during pixel-diff QA—it hides broken scroll triggers and alters reduced-motion branches |
| **Motion Mode** (Temporal QA) | Live hover sweeps, cursor followers, scroll scrub/pin curves, and kinetic transitions | `animations: 'allow'` + Playwright `recordVideo` (`size` locked to viewport) | Do **not** freeze CSS animations or skip scroll interpolation |

---

## 2. Step-by-Step Verification Loop

### Step 1 — Matrix Spec & Frozen Screenshots (`verify/parity.matrix.spec.ts`)
Run across all three required viewports (`375px`, `768px`, `1440px`) under `data-skin="audit"`:

```bash
BASE_URL=http://localhost:4173 SCREENSHOT_DIR=.parity/cand npx playwright test verify/parity.matrix.spec.ts
```

Asserts per viewport × route:
- Main document returns **HTTP 200**.
- **0** `console.error`, **0** uncaught `pageerror`, **0** failed requests / `>= 400` responses.
- **0px** horizontal overflow (`document.documentElement.scrollWidth <= window.innerWidth`).
- Full scroll sweep completes and all content/animated sections settle (`getComputedStyle(el).opacity > 0`).
- Emits frozen full-page PNGs (`animations: 'disabled'`, `caret: 'hide'`, `scale: 'css'`).

### Step 2 — 10-Band Vertical Triage (`verify/visual_diff.mjs`)
Compare each candidate PNG against the target reference PNG:

```bash
node verify/visual_diff.mjs .parity/ref/desktop-1440.png .parity/cand/desktop-1440.png --out .parity/diff/desktop-1440.png
```

- Uses `pixelmatch` with `includeAA: false`.
- Splits full-page height into **10 horizontal bands** (`0..9`), outputting JSON with exact failing `yRange: [yStart, yEnd]` coordinates.
- Pass criteria: **`>= 95%` pixel match per band AND `>= 95%` overall**.

### Step 3 — Targeted Remediation (Max 3 Iterations + Anti-Oscillation)
1. Inspect only the failing `yRange` bands and their diff PNG regions.
2. Patch the corresponding section/component in `src/`.
3. Re-run Steps 1–2 across **all** viewports (`375`, `768`, `1440`).
4. Enforce `../../verify/AGENT_PARITY_RULES.md`:
   - **Max 3 fix iterations per section/band**.
   - **Anti-oscillation revert**: If a change yields `< 0.5%` gain on the target band OR regresses any other band or viewport, **immediately revert** that edit before trying a different hypothesis.

### Step 4 — Motion Parity (`verify/motion_parity.py`)
Capture live Motion Mode video (`CAPTURE_MOTION_VIDEO=1` or reference video) and compare:
- **Mode A (User Reference Video)**: Compare candidate video against user-supplied reference video (`--mode user-ref`).
- **Mode B (Auto-Recorded Reference Video)**: Compare candidate video against auto-recorded Playwright capture of the reference URL (`--mode auto-ref`).

```bash
python3 verify/motion_parity.py --mode auto-ref --ref .parity/ref/motion-1440.webm --cand .parity/cand/motion-1440.webm
```

Pass criteria:
- FFmpeg **`ssim >= 0.90`**
- PyTorch **`lpips <= 0.12`**

### Step 5 — Switch to Brand Skin & Run Clean-Room Gates
Once `data-skin="audit"` passes Layout + Motion parity, switch `<html data-skin="brand">` and run the `06-clean-room-rebrand` WCAG AA contrast check, zero-stubs gate, and CI `grep` leak gate.
