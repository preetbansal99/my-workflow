---
name: video-motion-forensics
description: Phase 1 two-pass coarse-to-fine video motion forensics. Normalizes VFR to CFR via ffprobe + PTS, extracts <=40 coarse frames for [pre-state, action, post-state] segmentation, fits per-property cubic-bezier and spring curves on 0.5s-3.0s active windows at source FPS, and samples OKLab/hex palettes from PNG keyframes only.
---

# Phase 1 — Video Motion Forensics

Extract reproducible timing, easing, spring physics, and choreography specs from either a user-supplied `--video` (Mode A) or `.clone_cache/<run_id>/reference/walkthrough.webm` (Mode B), combining **framelens**, **motion2code**, **open-design**, and **Video2Code** coarse-to-fine patterns.

## Step 0: Probe & VFR-to-CFR Normalization
Always inspect the source stream before extracting a single frame:
```bash
ffprobe -v error -select_streams v:0 \
  -show_entries stream=r_frame_rate,avg_frame_rate,nb_frames,duration,pix_fmt,width,height \
  -of json <video_path>
```
- **Normalize VFR -> CFR via PTS**: Variable-frame-rate recordings (e.g., WebM screen captures) skew curve fits unless normalized via presentation timestamps (`-vf "fps=<source_fps>,setpts=PTS-STARTPTS"` or `-vsync cfr`).
- **Source FPS Cap**: **Never oversample above source FPS.** Record the exact integer/rational `source_fps` and pass `--fps <source_fps>` explicitly into every Pass 2 extraction and curve-fitting script.

## Pass 1: Coarse Segmentation (`<= 40` Frames, `<= 768px`)
1. Extract at most `40` evenly spaced (or scene-cut-assisted) keyframes scaled to `768px` max edge (`-vf "scale='min(768,iw)':-2"`), OR run Gemini video analysis at `1 FPS` with `LOW` media resolution.
2. When Mode B `events.jsonl` is available, align timestamps against `scroll`, `hover`, `pointermove`, `click`, and `toggle` markers.
3. Output structured JSON segments using `[pre-state, action, post-state]` triples:
   ```json
   [
     {
       "id": "hero-headline-enter",
       "window": { "startSec": 0.4, "endSec": 1.6 },
       "trigger": "scroll | hover | click | load",
       "preState": { "opacity": 0, "translateY": 24 },
       "action": "staggered reveal of headline lines",
       "postState": { "opacity": 1, "translateY": 0 }
     }
   ]
   ```

## Pass 2: Fine Per-Property Curve Fitting (`0.5s–3.0s` Active Windows)
For each active motion window (`0.5s–3.0s` duration):
1. Clip the exact window from the **CFR-normalized** stream at exact `--fps <source_fps>` into lossless PNG frames inside `.clone_cache/<run_id>/frames/<segment_id>/`.
2. Track target element bounding boxes / visual deltas frame-by-frame and fit **both** models separately for each animated channel (`translateX`, `translateY`, `scaleX`, `scaleY`, `opacity`) and **separately for `open` vs `close`** transitions:
   - `cubic-bezier(x1, y1, x2, y2)` + `durationMs` + `delayMs`
   - `spring(mass, stiffness, damping)` + `initialVelocity`
3. Enforce the GPU-composited guardrail: emit animations using ONLY `transform`, `opacity`, and `autoAlpha` (plus `@media (prefers-reduced-motion: reduce)` fallbacks).

## Confidence & Provenance Tagging
Tag every extracted motion value in `.clone_cache/<run_id>/motion_spec.json` with one of:
- `measured`: directly observed frame timestamp, duration, or pixel delta.
- `derived`: fitted curve parameter — **must include `fitErrorPct`** (RMSE normalized by property range).
- `inferred`: estimated parameter when evidence is weak.
- **Mandatory Quality Flags**: Flag any segment with **`fitErrorPct > 3%`** or **`<= 5` active frames** as `low_confidence: true` (`inferred`) for manual inspection or DOM-computed override.

## Color Palette Sampling Rule
- **PNG Keyframes Only**: Sample OKLab / hex accent and gradient colors exclusively from extracted **PNG** keyframes (full 4:4:4 RGB), **never** from raw `4:2:0` chroma-subsampled MP4/WebM streams.
- Prefer Phase 2 CSSOM / raw `.css` tokens (`core/03-dom-token-extractor/`) over video-sampled colors whenever a live DOM is available.
