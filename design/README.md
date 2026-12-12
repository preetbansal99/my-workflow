# Design & Anti-Slop Overlay Kit (`design/`)

A 100% self-contained, reusable Design & Anti-Slop workflow overlay (zero symlinks) combining **Astryx**, **Hallmark**, **Unslop**, **Hairline**, and optional **21st.dev** blocks.

---

## Architecture

```text
design/
├── README.md
├── MANIFEST.md
├── AGENTS.design.md                  # Mode router: Astryx vs Hallmark vs Unslop vs Hairline vs 21st
├── bootstrap-design-overlay.sh       # Idempotent physical installer (zero symlinks)
├── rules/
│   └── design-quality-gates.md       # Contrast, focus, reduced motion, zero fake metrics, anti-slop floor
├── skills/
│   ├── astryx-guide/                 # Meta Astryx (React 19+, pre-built CSS, 7 themes, swizzle)
│   ├── hallmark/                     # Together AI Hallmark (50 themes, sloplint, browser checks)
│   ├── unslop/                       # Unslop redline polish & token unification
│   ├── hairline-create/              # Isometric interactive technical diagrams (create)
│   └── hairline-adopt/               # Isometric interactive technical diagrams (adopt into codebase)
└── mcp/
    └── mcp.21st.template.json        # Optional 21st.dev streamable HTTP MCP (${API_KEY_21ST})
```

---

## Quick Start

```bash
# Preview installation without writing files
./design/bootstrap-design-overlay.sh --target /path/to/project --mode all --dry-run

# Web App / Dashboard / Tauri / Electron UI (Astryx + Unslop + Hairline)
./design/bootstrap-design-overlay.sh --target /path/to/project --mode app

# Landing / Marketing / Launch Page (Hallmark + Unslop + Hairline + optional 21st MCP)
./design/bootstrap-design-overlay.sh --target /path/to/project --mode landing --with-21st

# Full overlay (all 5 skills)
./design/bootstrap-design-overlay.sh --target /path/to/project --mode all
```

`bootstrap-design-overlay.sh` wraps `AGENTS.design.md` inside `<!-- BEGIN DESIGN OVERLAY -->` / `<!-- END DESIGN OVERLAY -->` markers inside `<target>/.agents/AGENTS.md`, so re-running updates cleanly without duplicating sections or overwriting unrelated files.

---

## Tooling Prerequisites & Optional Integrations

### Hallmark (`skills/hallmark/`)
- **Runtime:** Requires **Node.js 18+** to run Hallmark scripts (`scripts/sloplint.mjs`, `scripts/theme.mjs`, `scripts/capture.mjs`, `scripts/sloplint-render.mjs`).
- **Browser Rendering (Optional):** Real-browser screenshot capture and render linting (`capture.mjs` / `sloplint-render.mjs`) require **Chromium / Puppeteer** when run locally.

### Astryx (`skills/astryx-guide/`)
- **Runtime:** **React 19+** for `@astryxdesign/core` and **Node.js 22.13+** for `@astryxdesign/cli`.
- **Beta Note:** `@astryxdesign/charts` and `@astryxdesign/vega` are `@canary` only.

### Optional 21st.dev Setup (`mcp/mcp.21st.template.json`)
- **CLI & Skill Setup:**
  ```bash
  npm i -g @21st-dev/cli
  21st login
  npx @21st-dev/cli install-skill
  ```
- **MCP Template:** Copy or merge `mcp/mcp.21st.template.json` (`--with-21st`) and export `API_KEY_21ST` in your environment.
- **Free Tier Note:** The 21st.dev free tier allows up to **2 component generations per day**—reserve it for at most 1–2 high-impact interactive landing blocks, then run Unslop to unify tokens.
