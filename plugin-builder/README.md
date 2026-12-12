# Universal AI Agent Plugin Builder Kit

A **100% self-contained, zero-symlink workflow kit** for designing, building, security-scanning, and publishing **ONE portable plugin repository** across CLI agent harnesses, desktop hosts, chat UIs, and daemon ecosystems:

- **CLI & IDE Harnesses:** Claude Code, OpenAI Codex CLI, GitHub Copilot / VS Code, Gemini CLI, Google Antigravity, Cursor, OpenCode, Pi, Goose
- **Daemon & Personal Gateways:** Hermes Agent, OpenClaw (`mcporter`), NanoClaw, ZeroClaw
- **Chat Apps, Web & Protocols:** Claude Desktop (`.mcpb`), ChatGPT Apps (`ui://` MCP Apps), Gemini Web (`SKILL.md` `.zip`), Open WebUI (`mcpo`), LibreChat, Cherry Studio, ACP

## Directory Layout

```text
plugin-builder/
├── README.md
├── PROJECT_BRAIN.plugin.template.md
├── scaffold-plugin.sh                # Scaffolds a new universal plugin repo (zero symlinks)
├── core/                             # <120-line AGENTS, portable skill/MCP/gotchas rules, 13 core skills
├── manifests/                        # MANIFEST_COMPATIBILITY_SPEC, plugin.source.template.json, generate-manifests.mjs, 13 templates
├── mcp-and-chat/                     # MCP SDK v2 / FastMCP / Ext-Apps ui:// spec + 6 MCP skills
├── hermes-openclaw/                  # Hermes plugin.yaml & OpenClaw openclaw.plugin.json spec + 2 skills
└── validation-ci/                    # Security/spec CI doc, ci-validate-and-publish.yml, 2 agents, 3 eval/sentinel skills
```

## Quick Start

### 1. Scaffold a New Universal Plugin Repository
```bash
./plugin-builder/scaffold-plugin.sh /path/to/my-universal-plugin --slug my-universal-plugin
```
Or preview without writing files:
```bash
./plugin-builder/scaffold-plugin.sh /tmp/test-plugin --slug test-plugin --dry-run
```

### 2. Edit ONE Source Manifest & Generate All Targets
Edit `plugin.source.json`, then generate every target manifest deterministically without drift:
```bash
node manifests/generate-manifests.mjs --source plugin.source.json --out .
```
Check for manifest drift in CI:
```bash
node manifests/generate-manifests.mjs --check
```

## Built-In 2026 Safeguards
- **Closed-Schema Root `plugin.json` Protection:** Keeps Agent Plugins 1.0 `plugin.json` strictly schema-clean while generating `.claude-plugin/plugin.json`, `.codex-plugin/plugin.json`, `.cursor-plugin/plugin.json`, and `.antigravity-plugin/plugin.json` independently.
- **Antigravity & Gemini Realities:** Emits `mcp_config.json` (`serverUrl` for remote endpoints) alongside portable `mcp.json`, enforces `< 24 KB` rule sizing, and explicitly populates `settings[].envVar` in `gemini-extension.json`.
- **Dual-Transport MCP v2 + `ui://` Text Fallback:** Exposes both `stdio` and loopback `127.0.0.1` Streamable HTTP with full text fallback for terminal harnesses whenever returning `_meta.ui.resourceUri`.
- **OpenClaw & Hermes Isolation Guards:** Documents OpenClaw `#13248` (`mcporter` bridge) and Hermes gateway loading rules (`~/.hermes/plugins/`, `40-char` SHA catalog pinning).
