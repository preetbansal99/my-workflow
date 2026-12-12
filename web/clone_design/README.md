# Clone Design System

Dual-mode forensic web design, motion, and route-parity pipeline for reconstructing or cleanly redesigning reference web experiences under strict token, performance, and verification budgets.

## Quickstart

### Prerequisites & Bootstrap
```bash
bash scripts/bootstrap-clone-design.sh
```
Installs/verifies runtime dependencies (Playwright + Chromium, CLI tools such as `@playwright/cli`, `agent-browser`, `dembrandt`, `ffmpeg`/`ffprobe`, and verification helpers) while respecting the blocklist in [AGENTS.md](./AGENTS.md).

### Mode A: `--url` + `--video` (Reference Video Provided)
When both a live URL and a recorded walkthrough video are supplied, skip Phase 0 and run Phase 1 + Phase 2 directly:
1. **Phase 1 — Video Motion Forensics**: Analyze the reference video via `core/01-video-motion-forensics/SKILL.md` (`ffprobe`, VFR->CFR normalization, 2-pass coarse-to-fine Bezier/spring curve fitting).
2. **Phase 2 — Route, HAR & DOM Token Audit**: Run `core/02-route-endpoint-parity/SKILL.md` and `core/03-dom-token-extractor/scripts/extract_design_system.mjs`.
3. **Phases 3–5**: Generate `<= 4 KB` section specs, run `lint-spec`, build/redesign sections in isolation, and pass `verify/`.

### Mode B: `--url` Only (Autonomous Auto-Recon)
When only a `--url` is provided (no `--video`), the pipeline automatically runs **Phase 0** first, then executes Phases 1–5 identically:
```bash
node core/00-auto-recon-recorder/scripts/auto_recon_record.mjs \
  --url https://example.com \
  --run-id example-run \
  --max-routes 10 \
  --out .clone_cache
```
Phase 0 records `.clone_cache/<run_id>/reference/walkthrough.webm`, `events.jsonl`, `routes.json`, and `network.har`, then feeds `walkthrough.webm` into Phase 1 and the captured HAR/routes into Phase 2.

## Skin Modes: 1:1 Audit vs. Clean-Room Redesign
- **1:1 Audit Mode (`data-skin="audit"`)**: Reproduces exact reference proportions, measured CSS tokens, fallback metric overrides, motion curves, and mocked route/endpoint responses for pixel + motion parity verification.
- **Clean-Room Redesign (`data-skin="brand"`)**: Preserves the extracted layout rhythm, component hierarchy, and motion choreography (`blueprint`) while swapping colors, typography, copy, and brand assets (`brand-skin`) without copying proprietary brand IP.

## Directory Layout
```text
web/clone_design/
├── AGENTS.md                         # Core pipeline contract, guardrails & blocklist (<80 lines)
├── CLAUDE.md                         # Agent bridge for progressive skill loading
├── README.md                         # Quickstart, modes & directory layout
├── core/
│   ├── 00-auto-recon-recorder/       # Phase 0: URL-only Playwright + CDP walkthrough recorder
│   ├── 01-video-motion-forensics/    # Phase 1: 2-pass video motion & curve forensics
│   ├── 02-route-endpoint-parity/     # Phase 2: Route discovery, HAR capture & MSW parity
│   ├── 03-dom-token-extractor/       # Phase 2: Raw CSS/WOFF2 + multi-viewport CSSOM extractor
│   ├── 04-*/ ... 07-*/               # Phases 3–5: Blueprint/skin, lint-spec, build & verify gates
├── overlays/                         # Stack & motion-engine overlays (loaded on demand)
├── skills/                           # Supporting reusable skill specs
├── templates/                        # Spec, contract & project templates
├── verify/                           # Immutable parity & CWV verification suite
├── scripts/                          # Bootstrap & utility scripts
└── .clone_cache/<run_id>/            # Ephemeral raw HTML/DOM/HAR/video cache (never committed)
```
