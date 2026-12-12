# Rule: Dual-Transport MCP SDK v2 & MCP Apps Architecture

> Build ONE MCP server that seamlessly supports local CLI/desktop (`stdio`) AND web/remote chat clients (`Streamable HTTP` + optional `ui://` MCP Apps).

## 1. Standardize on MCP SDK v2
- **TypeScript:** `@modelcontextprotocol/server` (v2 modular server/transport packages, Zod schema validation).
- **Python:** Official `mcp[cli]` SDK or **`PrefectHQ/fastmcp`** (`@mcp.tool`, `BM25SearchTransform()`, typed context).
- Avoid legacy HTTP+SSE deprecated endpoints unless explicitly supporting an unupgradable client.

## 2. Mandatory Dual Transport (`stdio` + `Streamable HTTP`)
Expose explicit runtime modes (e.g., `--stdio` default for CLI/MCPB hosts, `--http --port 3333` for ChatGPT Apps / Claude Connectors / Open WebUI / LibreChat):
- **`stdio` rules:** NEVER write logs, banners, or progress spinners to `stdout` (`stdout` is strictly JSON-RPC frames); log exclusively to `stderr`.
- **`Streamable HTTP` local binding rules:**
  - Always bind local servers strictly to **`127.0.0.1`** (NEVER `0.0.0.0` locally).
  - Enforce **DNS-rebinding protection** (`Host` header allowlist rejecting non-localhost `Host` headers) and validate `Origin` headers on browser-facing transports.

## 3. MCP Apps (`modelcontextprotocol/ext-apps`, `ui://`) & Capability Boundaries
- When attaching an interactive widget via `_meta.ui.resourceUri` (`mimeType: "text/html;profile=mcp-app"`):
  - **ALWAYS populate full meaningful structured/plain text in `content`** alongside `_meta.ui.resourceUri` so text-only CLI harnesses (Claude Code, Codex, Hermes, OpenCode, Pi) still receive 100% of the data cleanly.
  - Design UI panes gracefully for constrained embedded viewports (zero arbitrary external script execution unless allowlisted in CSP).
- **Incompatibility Guard:** Do **NOT** combine experimental long-running **MCP Tasks** with desktop **`.mcpb`** local bundles or **`_meta.ui`** interactive MCP Apps.
