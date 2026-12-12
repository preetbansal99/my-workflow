# Manifest Compatibility Matrix & Single-Source Strategy

> Maintain ONE canonical `plugin.source.json` and run `node manifests/generate-manifests.mjs` to emit every target manifest deterministically. Check `--check` in CI to prevent schema drift.

## Cross-Harness Manifest Matrix (Dec 2026)

| Target Harness / Ecosystem | Manifest Files Generated | Key Schema Constraints |
| --- | --- | --- |
| **Agent Plugins 1.0** | `plugin.json`, `mcp.json` | Root `plugin.json` is **closed-schema** (`name`, `version`, `description`, `skills`, `mcp`); unknown keys fail validation |
| **Claude Code** | `.claude-plugin/plugin.json`, `.mcp.json`, `.claude-plugin/marketplace.json` | Supports `author`, `repository`, `skills`, `hooks`, `commands`, plus marketplace catalog entry |
| **OpenAI Codex CLI** | `.codex-plugin/plugin.json`, `.agents/plugins/marketplace.json` | Plugin descriptor + repo `.agents/plugins/marketplace.json` pointing to `skills/` |
| **Cursor** | `.cursor-plugin/plugin.json` | Workspace/plugin registration pointing to `skills/` and MCP definitions |
| **Google Antigravity** | `.antigravity-plugin/plugin.json`, `mcp_config.json` | Must emit `mcp_config.json` (uses `serverUrl` for remote Streamable HTTP endpoints while `enable-agent-plugins-spec` is off) |
| **Gemini CLI** | `gemini-extension.json` | Host shell env vars are NOT inherited; declare every required secret explicitly under `settings[].envVar` |
| **Gemini Web** | `dist/<skill>.zip` (`SKILL.md` `.zip`) | Each skill directory packaged cleanly at `<= 100 MB` |
| **Hermes Agent** | `plugin.yaml` | Python entrypoint `register(ctx)` + hooks; gateway loads from `~/.hermes/plugins/` or `hermes skills tap` |
| **OpenClaw** | `openclaw.plugin.json` | Core removed native `mcpServers` (`#13248`); pair with `mcporter` / `openclaw-mcp` bridge |
| **Claude Desktop (`.mcpb`)** | `manifest.json` (MCPB `0.4`) | Packed via `npx @anthropic-ai/mcpb pack`; incompatible with experimental MCP Tasks |
| **LibreChat / Open WebUI** | `config/librechat.mcp.yaml`, `config/mcpo.config.json` | Streamable HTTP / `mcpo` stdio-to-OpenAPI proxy configs |
