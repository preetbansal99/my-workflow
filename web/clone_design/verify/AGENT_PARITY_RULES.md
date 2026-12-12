# Agent Parity Rules (Immutable Verification Contract)

This `verify/` directory is the **immutable parity oracle**. Coding agents must **never** modify any file inside `verify/` (`parity.matrix.spec.ts`, `visual_diff.mjs`, `motion_parity.py`, or `AGENT_PARITY_RULES.md`).

## 1. Immutable Harness Contract
- **No harness edits**: Do not alter viewport matrices (`375 / 768 / 1440`), `pixelmatch` options (`includeAA: false`), pass thresholds (`>= 95%` pixel match per band & overall; `ssim >= 0.90`; `lpips <= 0.12`), or error assertions.
- **No `reducedMotion: 'reduce'` in pixel-diff QA**: Layout Mode screenshots must use `animations: 'disabled'`, `caret: 'hide'`, `scale: 'css'` with `reducedMotion: 'no-preference'` after full scroll-trigger settlement.
- **Fix the app, not the check**: Any failure reported by `parity.matrix.spec.ts`, `visual_diff.mjs`, or `motion_parity.py` must be resolved exclusively in application source (`src/`) or brand/audit skin assets.

## 2. Iteration Cap (Max 3 Fix Attempts per Section)
- Triage failures by `yRange` band from `visual_diff.mjs` JSON output.
- Allow **at most 3 targeted fix iterations per failing section/band**.
- If a section still scores `< 95%` after 3 iterations, **STOP** editing that section, attach the `visual_diff.mjs` JSON output + diff PNG, and escalate to the user.

## 3. Anti-Oscillation Revert Rule
After **every** fix attempt, re-run `parity.matrix.spec.ts` and `visual_diff.mjs` across **all three viewports (`375px`, `768px`, `1440px`)**.

**Immediately revert** the attempted change (`git checkout -- <files>`) if **either** condition occurs:
1. **Stalled gain**: The target failing band improves by **`< 0.5%`** (e.g., `91.20% -> 91.55%`), OR
2. **Cross-band / cross-viewport regression**: Any previously passing band drops below `95%`, or any other viewport (`375`, `768`, `1440`) decreases in match percentage.

Never stack speculative CSS tweaks on top of a reverted or non-converging change.

## 4. Mandatory Pass Criteria Before Rebrand Sign-Off
1. `verify/parity.matrix.spec.ts` passes all routes × `{375, 768, 1440}`: HTTP `200`, `0` console/page/network errors, `0` horizontal overflow, all sections settled (`opacity > 0`).
2. `verify/visual_diff.mjs` passes **all 10 bands `>= 95%`** and **overall `>= 95%`** across all viewports.
3. `verify/motion_parity.py` passes **`ssim >= 0.90`** and **`lpips <= 0.12`** (Mode A user video or Mode B auto-recorded reference).
