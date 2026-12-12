# MCP SDK v2 & Universal Chat Mode Integration Spec

> Build ONE MCP v2 + `SKILL.md` codebase that reaches every major terminal CLI, desktop app, web chat interface, and IDE protocol.

## 1. Core Server Runtimes (Dual Transport)
- **TypeScript (`@modelcontextprotocol/server` v2):** Modular transport adapters supporting `--stdio` AND `--http` Streamable HTTP with Zod parameter validation.
- **Python (`mcp[cli]` / `PrefectHQ/fastmcp`):** Typed tools/resources/prompts; expose `BM25SearchTransform()` when bundling `>15` tools so hosts don't bloat context.
- **Hard Rule:** Log strictly to `stderr` in `stdio` mode; bind local HTTP listeners strictly to `127.0.0.1` with DNS-rebinding `Host`/`Origin` validation.

## 2. MCP Apps (`modelcontextprotocol/ext-apps`, `ui://`)
- Register HTML bundle resources with MIME type `text/html;profile=mcp-app` (`ui://<plugin>/<view>.html`).
- In tool call responses, return **both**:
  - Full structured text inside `content: [{ type: "text", text: ... }]` (guaranteeing text-only terminal clients never lose functionality)
  - Optional `_meta: { ui: { resourceUri: "ui://<plugin>/<view>.html" } }`
- **Do NOT combine experimental MCP Tasks with `.mcpb` or `_meta.ui`.**

## 3. Desktop, Web Chat & Protocol Adapters

| Client / Ecosystem | Packaging / Connection Pattern | Key Requirements |
| --- | --- | --- |
| **Claude Desktop (`.mcpb`)** | `manifest.json` (`0.4`) -> `npx @anthropic-ai/mcpb pack` | Bundled local server (`stdio`), explicit `user_config` secrets prompt; avoid MCP Tasks |
| **Claude Connectors & ChatGPT Apps** | Public HTTPS Streamable HTTP (`/mcp`) + OAuth 2.1 / PKCE | Register `ui://` MCP App views for ChatGPT interactive cards alongside text fallback |
| **Gemini Web** | `dist/<skill>.zip` (`skills/<name>/SKILL.md`) | Replaces personal Gems (Dec 17, 2026); keep each `.zip <= 100 MB` |
| **Open WebUI** | Direct Streamable HTTP OR `mcpo` (`config/mcpo.config.json`) | Exposes OpenAPI bridge cleanly via `uvx mcpo --config config/mcpo.config.json` |
| **LibreChat** | `config/librechat.mcp.yaml` | Prefer `type: streamable-http` for shared deployments or `type: stdio` locally |
| **Cherry Studio** | Built-in `stdio` / Streamable HTTP + `SKILL.md` `.zip` import | Supports portable skills & dual-transport MCP servers seamlessly |
| **IDE Protocol (`ACP`)** | `agentclientprotocol/agent-client-protocol` | Expose permission callbacks & structured diffs for ACP-compatible editors |
