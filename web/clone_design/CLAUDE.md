# Claude Code / Antigravity / Cursor / Codex Bridge

Follow [AGENTS.md](./AGENTS.md) as the authoritative execution contract for `web/clone_design/`.

## Progressive Context Loading
- **Do not** preload all skills or raw cache files into context.
- Read only the active phase's `core/<phase>/SKILL.md` and the specific `overlays/*/SKILL.md` matching your target stack/motion library on demand.
- Auto-detect entry mode from inputs:
  - `--url` + `--video` -> Start at **Phase 1** (`core/01-video-motion-forensics/SKILL.md`) + **Phase 2** (`core/02-route-endpoint-parity/SKILL.md`, `core/03-dom-token-extractor/SKILL.md`).
  - `--url` only -> Run **Phase 0** (`core/00-auto-recon-recorder/SKILL.md`) first, then run Phases 1–5 identically.
- Check `.clone_cache/<run_id>/manifest.json` before starting any phase to honor existing artifacts or halt immediately if a `blocker` (`403` Turnstile / `401` / `429`) is recorded.
- Keep `verify/` immutable, keep section specs `<= 4 KB`, keep thumbnails `<= 640px`, and enforce the explicit blocklist in `AGENTS.md`.
