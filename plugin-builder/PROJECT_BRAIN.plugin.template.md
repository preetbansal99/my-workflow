# PROJECT_BRAIN — Universal AI Agent Plugin State

> Single factual source for this universal plugin repository. Fill Phase 1 decisions before implementing skills or MCP servers.

## 1. Plugin Scope & Shape
- **Slug / Package Name:** `[PLUGIN_SLUG]`
- **Plugin Shape:** `(a) Skills-Only` | `(b) CLI + SKILL.md + MCP v2 Hybrid (Recommended)` | `(c) Full-Stack MCP Apps (ui://) + .mcpb + Skills`
- **Primary Language / Runtime:** `[Node.js 22+ TypeScript (@modelcontextprotocol/server v2) | Python 3.12+ (mcp[cli] / fastmcp)]`

## 2. Target Harness Matrix (`plugin.source.json`)
- **CLI / IDE Harnesses:** `[Agent Plugins 1.0, Claude Code, Codex CLI, Cursor, Antigravity, Gemini CLI, OpenCode, Pi, Goose]`
- **Desktop & Web Chat:** `[Claude Desktop (.mcpb), ChatGPT Apps (ui://), Gemini Web (.zip <=100MB), Open WebUI (mcpo), LibreChat, Cherry Studio]`
- **Autonomous Daemons:** `[Hermes Agent (~/.hermes/plugins/ & tap), OpenClaw (mcporter bridge), ZeroClaw / NanoClaw]`

## 3. Verification & Security Commands
- **Build Command:** `[BUILD_CMD]`
- **Manifest Drift Check:** `node manifests/generate-manifests.mjs --check`
- **Skill Spec Lint:** `npx skills-ref validate skills/*`
- **MCP Protocol Smoke Check:** `npx @modelcontextprotocol/inspector --cli node dist/server.js --stdio --method tools/list`
- **Security Scanners:** `cisco-ai-defense/skill-scanner`, `snyk/agent-scan`, `trojan-skill-hunter`
- **Behavioral Evals:** `[promptfoo / skilljack-evals]`

## 4. Compatibility Boundaries & Constraints
- Root `plugin.json` strictly conforms to Agent Plugins 1.0 closed schema.
- Shared `SKILL.md` files strictly omit private harness tool names and stay `< 500` lines.
- No experimental MCP Tasks combined with `.mcpb` or `_meta.ui`.
