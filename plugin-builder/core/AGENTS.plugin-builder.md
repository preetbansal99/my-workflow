# Universal AI Agent Plugin Builder — Master Instructions

> Build **ONE modular plugin repository** that runs cleanly across Claude Code, OpenAI Codex CLI, GitHub Copilot/VS Code, Gemini CLI & Web, Google Antigravity, Hermes Agent, OpenClaw, OpenCode, Pi, Cursor, Goose, Claude Desktop (`.mcpb`), ChatGPT Apps, Open WebUI, LibreChat, and Cherry Studio.

## 5-Phase Universal Plugin Build Pipeline

1. **Phase 1 — Scope & Shape Gate:**
   - Choose plugin shape in `PROJECT_BRAIN.md`:
     - **(a) Skills-Only:** Portable `skills/<name>/SKILL.md` + `references/` + POSIX `scripts/`.
     - **(b) CLI + `SKILL.md` + MCP v2 Hybrid (Recommended):** Gives universal reach across skill-only hosts, terminal agents, `.mcpb`, and remote HTTP chat clients.
     - **(c) Full-Stack Interactive:** Adds **MCP Apps (`ui://`)** for ChatGPT Apps / Claude Desktop interactive cards alongside text fallbacks.
   - **HALT AND WAIT for user `go`** before writing implementation code.
2. **Phase 2 — Core Implementation:**
   - Author vendor-neutral `skills/<name>/SKILL.md` (`< 500` lines; zero harness-specific tool names).
   - Build optional standalone POSIX CLI + dual-transport **MCP SDK v2** server (`stdio` + Streamable HTTP on `127.0.0.1` + optional `ui://` resources with full text fallback).
3. **Phase 3 — Deterministic Manifest Generation:**
   - Maintain **ONE source manifest** (`plugin.source.json`) and run `node manifests/generate-manifests.mjs` to emit all target manifests deterministically (`plugin.json`, `.claude-plugin/`, `.codex-plugin/`, `.cursor-plugin/`, `.antigravity-plugin/` + `mcp_config.json`, `gemini-extension.json`, `plugin.yaml`, `openclaw.plugin.json`, `.mcpb` `manifest.json`, `librechat.mcp.yaml`, `mcpo.config.json`).
4. **Phase 4 — Validation & Security Gate:**
   - Run `node manifests/generate-manifests.mjs --check`, `skills-ref validate`, `npx @modelcontextprotocol/inspector --cli --verify`, `cisco-ai-defense/skill-scanner`, `snyk/agent-scan`, `skilljack-evals`, plus `trojan-skill-hunter` and `plugin-validator` agents.
5. **Phase 5 — Multi-Registry Packaging & Publish:**
   - Pack `.mcpb` (`npx @anthropic-ai/mcpb pack`) and per-skill `.zip` archives (`<= 100 MB` for Gemini Web / Claude.ai / Cherry Studio), then ship via tag-gated OIDC CI (`mcp-publisher`, ClawHub, npm/PyPI, `skills.sh`, GitHub Releases).

## Non-Negotiable Cross-Harness Rules
- Read `core/rules/portable-skill-rules.md`, `core/rules/dual-transport-mcp.md`, and `core/rules/cross-harness-gotchas.md` before authoring any manifest, skill, or server.
- Never hand-edit generated target manifests without updating `plugin.source.json` and regenerating.
