# Design & Anti-Slop Overlay Kit — Manifest

All files inside `design/` are physical copies (zero symlinks). Temporary fetch files in `/tmp/design-kit-fetch/` were removed after copying.

---

## Upstream Provenance & Exact Paths

| Local Folder | Upstream Repo | Upstream Path Used | Notes |
|--------------|---------------|--------------------|-------|
| `skills/unslop/` | `https://github.com/heydamir/unslop` | `skills/unslop/` | Includes `SKILL.md`, `agents/openai.yaml`, `references/*`, `scripts/*` |
| `skills/hallmark/` | `https://github.com/nutlope/hallmark` | `skills/hallmark/` | Includes `SKILL.md`, `LICENSE`, `agents/openai.yaml`, `references/*` (50 themes), `scripts/*` (`sloplint.mjs`, `sloplint-render.mjs`, `capture.mjs`, `theme.mjs`, etc.) |
| `skills/hairline-create/` | `https://github.com/lucasmarkes/hairline` | `skills/hairline-create/` | Includes `SKILL.md`, `kernel.js`, `build.mjs`, `look.mjs`, `read.mjs`, `validate.mjs`, `examples/*`, references |
| `skills/hairline-adopt/` | `https://github.com/lucasmarkes/hairline` | `skills/hairline-adopt/` | Includes `SKILL.md` |
| `skills/astryx-guide/` | `https://github.com/meta/astryx` | `README.md`, `packages/core/README.md`, `packages/cli/README.md` | Authored `SKILL.md` directly from verified upstream README & CLI docs |

---

## Authored Files

- `AGENTS.design.md` — Mode router (App / Landing / Existing UI Cleanup)
- `rules/design-quality-gates.md` — Accessibility, contrast, reduced-motion, zero fake metrics, anti-slop guardrails, browser verification
- `mcp/mcp.21st.template.json` — Streamable HTTP MCP config for `https://21st.dev/api/mcp` with `${API_KEY_21ST}` placeholder
- `bootstrap-design-overlay.sh` — Idempotent physical overlay installer (`--mode app|landing|all`, `--with-21st`, `--dry-run`)
- `README.md` — Setup guide, prerequisites (Node 18+ / optional Chromium+Puppeteer for Hallmark, React 19+ / Node 22.13+ for Astryx, 21st CLI & 2/day free tier note)
