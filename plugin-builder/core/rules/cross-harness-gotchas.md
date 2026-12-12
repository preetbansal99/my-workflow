# Rule: Verified Cross-Harness Compatibility Gotchas (Dec 2026)

> Hard-won platform boundaries verified against late-2026 agent runtimes. Follow strictly to avoid silent load failures or CI rejections.

1. **Root `plugin.json` (Agent Plugins 1.0) is Closed-Schema:**
   - Top-level `plugin.json` for Agent Plugins 1.0 **rejects unknown top-level properties** (such as custom `"author"`, `"commands"`, or Claude-specific `"hooks"` object syntax).
   - Keep `.claude-plugin/plugin.json` and root `plugin.json` as separate generated files emitted by `generate-manifests.mjs`.
2. **Antigravity MCP & Rule Limits:**
   - While `enable-agent-plugins-spec` is off/default, Antigravity ignores portable `mcp.json` and reads **`mcp_config.json`** (using **`serverUrl`** rather than `url` for remote HTTP endpoints).
   - Keep individual rule files strictly **under `24,000` bytes** (`~24 KB`).
   - Legacy `.agent/workflows/` directories are obsolete; use **`.agents/skills/<name>/SKILL.md`**.
3. **OpenClaw Removed Core Native `mcpServers` (`openclaw#13248`):**
   - Core OpenClaw configuration no longer accepts a native `mcpServers` map directly.
   - Route MCP tools into OpenClaw via the **`mcporter` bridge** or **`amor71/openclaw-mcp`**, and ship valid **`openclaw.plugin.json`** (`definePluginEntry` / `defineToolPlugin`).
4. **Hermes Agent Gateway Loading & Hooks:**
   - Hermes Agent has **no post-compaction hook** and **does NOT load project-local `.hermes/plugins/` when running in 24/7 gateway mode**.
   - Load Hermes plugins globally from **`~/.hermes/plugins/`** with **`plugin.yaml` (`register(ctx)`)**, or install skills via root `plugin.json` / **`~/.hermes/skills/`** (`hermes skills tap`).
5. **Gemini CLI & Gemini Web Differences:**
   - **Gemini CLI** does NOT automatically pass host shell environment variables into extension MCP processes — every needed secret/variable MUST be explicitly declared in **`gemini-extension.json`** `"settings"` (`envVar` entries).
   - **Gemini Web** (replacing personal Gems from Dec 17, 2026) accepts **`SKILL.md` `.zip` archives `<= 100 MB`** — build zero-bloat per-skill `.zip` artifacts in CI.
6. **Hooks Never Port Cleanly:**
   - Claude Code hooks (`PreToolUse`/`PostToolUse`), Gemini CLI hooks, OpenCode TypeScript plugins, and Hermes lifecycle hooks use completely incompatible APIs and event names.
   - Keep hooks **strictly optional enhancements** delegating logic to standalone POSIX scripts (`scripts/`) so every skill/CLI/MCP tool works 100% even on hosts without hook support.
