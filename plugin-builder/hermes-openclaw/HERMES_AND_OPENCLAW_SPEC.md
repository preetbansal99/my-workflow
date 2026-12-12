# Hermes Agent & OpenClaw Ecosystem Specification

> Support autonomous daemon agents (Hermes, OpenClaw, NanoClaw, ZeroClaw) cleanly without breaking CLI or web manifests.

## 1. Hermes Agent Integration
- **Manifest & Entrypoint (`plugin.yaml`):**
  - Expose Python `register(ctx)` entrypoint (supporting up to **27 lifecycle hooks**, custom tools, and gateway notifications).
  - **Known Constraint:** Hermes Agent has **no post-compaction hook** and **does NOT load project-local `.hermes/plugins/` when running in gateway daemon mode**.
  - Install plugins under `~/.hermes/plugins/` and keep hook handlers idempotent; ship portable skills under root `plugin.json` or `hermes skills tap` (`~/.hermes/skills/`).
- **Skill Registry & Catalog Submission (`plugin-catalog/`):**
  - Pin immutable **40-character Git commit SHAs** (never floating `main` refs) when submitting entries to official Hermes plugin/skill catalogs.
- **Cross-Migration (`hermes import-agent`):**
  - Keep `SKILL.md` clean (`name`, `description`, `metadata.hermes`) so `hermes import-agent` converts seamlessly from `.claude-plugin` / `.agents/skills` without manual editing.

## 2. OpenClaw, NanoClaw & ZeroClaw Integration
- **Manifest (`openclaw.plugin.json`):**
  - Register capabilities via `definePluginEntry` / `defineToolPlugin` with strict JSON Schema `configSchema` (`additionalProperties: false`).
  - **CRITICAL (`openclaw#13248`):** OpenClaw closed native `mcpServers` in core. Do NOT expect OpenClaw core config to spawn raw stdio MCP servers directly—route MCP servers through the **`mcporter` bridge** (`mcpBridge.provider: "mcporter"`) or **`amor71/openclaw-mcp`**, OR wrap actions as native `defineToolPlugin` tools backed by your shared CLI/library.
- **Skill Distribution (`clawhub` CLI & OpenClaw Plugin Bundles):**
  - Package atomic skills (`metadata.openclaw.requires_bins`, `requires_env`) for **`clawhub`** automated publishing (`skill-publish.yml` / `package-publish.yml`).
  - Keep tool calls containerized and non-interactive so **NanoClaw** (per-agent container isolation) and **ZeroClaw** (Rust daemon + SOP + signed tool receipts) execute identical scripts cleanly.
