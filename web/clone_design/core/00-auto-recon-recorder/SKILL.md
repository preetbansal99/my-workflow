---
name: auto-recon-recorder
description: Phase 0 URL-only autonomous recon recorder. Checks robots.txt and sitemap.xml, halts cleanly on 403 Turnstile / 401 / 429, and records a 1440x900 Playwright + CDP walkthrough video, event log, routes inventory, and HAR archive.
---

# Phase 0 — URL-Only Auto-Recon Recorder

Trigger automatically in **Mode B** when `--url` is provided without `--video`. Produces the exact same reference artifacts (`walkthrough.webm`, `events.jsonl`, `routes.json`, `network.har`) that Phase 1 and Phase 2 consume.

## Command
```bash
node core/00-auto-recon-recorder/scripts/auto_recon_record.mjs \
  --url https://example.com \
  --run-id my-run \
  --max-routes 10 \
  --out .clone_cache
```

## Execution Steps
1. **Pre-Flight Discovery & Blocker Check**:
   - Fetch `robots.txt` and `/sitemap.xml` with strict timeouts.
   - If HTTP `401`, `403` (including Cloudflare Turnstile markers `cf-turnstile` / `challenges.cloudflare.com`), or `429` is encountered, **halt immediately without retries**, write a `blocker` record to `.clone_cache/<run_id>/manifest.json`, and exit cleanly.
2. **Browser & Capture Context**:
   - Launch Chromium at `1440x900` with `serviceWorkers: 'block'`, `recordVideo` (`1440x900`), and `recordHar` -> `.clone_cache/<run_id>/reference/network.har`.
3. **Choreographed Walkthrough (Logged to `events.jsonl`)**:
   - **(a) Full Warmup Scroll**: Scroll top-to-bottom to trigger lazy assets/observers, then return to `y=0`.
   - **(b) Bidirectional Stepped Scroll**: Step down and back up while recording `ScrollTrigger.getAll()` and `document.getAnimations()` snapshots.
   - **(c) CDP Listener Discovery + Pointer Sweeps**: Use `DOMDebugger.getEventListeners` via CDP to locate `pointermove`/`mousemove`/`mouseenter`/`mouseover`-bound elements and run `page.mouse.move(..., { steps: 15 })` sweeps.
   - **(d) Safe Click & Toggle Sweeps**: Exercise `[role="tab"]`, `[aria-expanded]`, `details > summary`, `[aria-haspopup="dialog"]`, `[data-state]`, and theme switches while strictly skipping `/logout`, `signout`, destructive actions, and external URLs.
4. **Outputs**:
   - `.clone_cache/<run_id>/reference/walkthrough.webm`
   - `.clone_cache/<run_id>/reference/events.jsonl`
   - `.clone_cache/<run_id>/reference/routes.json`
   - `.clone_cache/<run_id>/reference/network.har`
   - `.clone_cache/<run_id>/manifest.json`

## Handoff
Pass `walkthrough.webm` + `events.jsonl` to **Phase 1** (`core/01-video-motion-forensics/SKILL.md`), and pass `routes.json` + `network.har` to **Phase 2** (`core/02-route-endpoint-parity/SKILL.md` & `core/03-dom-token-extractor/SKILL.md`).
