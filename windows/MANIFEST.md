# Windows Workflow Kit — Inventory & Source Manifest

All files inside `windows/` are physical copies (zero symlinks). Every upstream repository was shallow-fetched, verified, and copied cleanly.

---

## Summary Counts

| Module | Skills | Agents | Rules | Extra Files |
|--------|--------|--------|-------|-------------|
| `core/` | 62 | 6 | 4 | `AGENTS.md`, `PROJECT_BRAIN.template.md`, 4 `specs/*.template.md`, `mcp.windows-core.json` |
| `tauri/` | 20 | 1 | 0 | `AGENTS.tauri.md`, `mcp.tauri.json` |
| `winui3/` | 33 | 3 | 0 | `AGENTS.winui3.md`, `mcp.winui3.json` |
| `avalonia/` | 15 | 0 | 0 | `AGENTS.avalonia.md`, `mcp.avalonia.json` |
| `electron/` | 4 | 1 | 0 | `AGENTS.electron.md`, `mcp.electron.json` |
| `macos-bridge/` | 0 | 0 | 0 | `AGENTS.macos-bridge.md`, `workflows/windows-release.yml` |

---

## Upstream Path & Fallback Log

1. **`codewithmukesh/dotnet-claude-kit` (`avalonia/`):**
   - Requested `skills/avalonia/SKILL.md` does **not** exist in the upstream repository.
   - **Fallback applied:** Copied `skills/desktop-mvvm/` (which contains `references/avalonia.md` with the Avalonia MVVM guidance) into `windows/avalonia/skills/desktop-mvvm/`.
2. **Path Normalization (Zero Functional Loss):**
   - `microsoft/win-dev-skills` hosts the `windbg` plugin (`windbg-diagnostic-method`, `windbg-user-wait-chain-analysis`, `diagnostician.agent.md`, `contrarian.agent.md`), while `microsoft/winappCli` hosts the `winapp` plugin (`winapp-*` + `winui-devtools`) and `plugins/winui/agent-plugin/` (`winui-dev.agent.md` + 7 `winui-*` skills).
   - `umutc6230/ui-design-skills-pack` (`skills/01-*..33-*`) were copied under `windows/core/skills/ui-pack-*` for clean namespacing.
   - `CopilotKit/OpenBot` (`Tauri-signing-SKILL.md` at repo root) was placed at `windows/tauri/skills/tauri-signing/SKILL.md`.
   - `wieslawsoltes/development-plugin-for-avalonia` (root `SKILL.md`) was placed at `windows/avalonia/skills/avalonia-plugin/SKILL.md` alongside its 6 `skills/avalonia-*` modules.
   - `Destro01400/windows-native` (root `SKILL.md`) was placed at `windows/avalonia/skills/windows-native/SKILL.md`.
   - `github/awesome-copilot` instructions (`winui3.instructions.md`, `mvvm-toolkit.instructions.md`) were placed in `windows/winui3/skills/winui3-instructions/` with a `SKILL.md` index wrapper.
   - `dotnet/skills` skills are organized under `plugins/dotnet*/skills/*`; selected `dotnet-csharp-expert`, `dotnet-msbuild*`, `dotnet-test*`, and `dotnet-diag-*` skills were copied into `windows/winui3/skills/`.

---

## Complete Contents by Module

### `core/`
- **Rules (`4`):** `loop-mode.md`, `ponytail.md`, `graphify.md`, `windows-defensive-security.md`
- **Agents (`6`):** `contrarian.agent.md`, `diagnostician.agent.md` (`microsoft/win-dev-skills`); `debugger.md`, `qa-expert.md`, `security-auditor.md`, `test-automator.md` (`VoltAgent/awesome-claude-code-subagents`)
- **Skills (`62`):**
  - Local copies (`7`): `architect-review`, `dispatching-parallel-agents`, `powershell-windows`, `subagent-driven-development`, `test-automator`, `verification-before-completion`, `windows-shell-reliability`
  - `winappCli` / `win-dev-skills` (`7`): `winapp-frameworks`, `winapp-package`, `winapp-performance`, `winapp-signing`, `winapp-troubleshoot`, `windbg-diagnostic-method`, `windbg-user-wait-chain-analysis`
  - `Altermoe/fluent2-design-skills` (`7`): `fluent-adapter-css`, `fluent-adapter-react`, `fluent-components`, `fluent-foundations`, `fluent-patterns`, `fluent-tokens`, `fluent-verify`
  - `umutc6230/ui-design-skills-pack` (`33`): `ui-pack-01-glassmorphism-dashboard` through `ui-pack-33-retro-pixel-os-ui`
  - Packaging, Store, AI, Automation, Crash (`8`): `debug-crash-dump` (`microsoft/ebpf-for-windows`), `local-ai-agents` (`microsoft/ai-agents-for-beginners`), `microsoft-store-publisher`, `msstore-cli` (`github/awesome-copilot`), `nsis-installer-generator`, `windows-authenticode-signer`, `wix-toolset-config` (`a5c-ai/babysitter`), `windows-automation` (`sbroenne/mcp-windows`)

### `tauri/`
- **Agents (`1`):** `tauri-specialist.md` (`escapeboy/claude-code-kit`)
- **Skills (`20`):** `rust-pro`, `rust-async-patterns` (local); `tauri-app-planning`, `tauri-scaffold`, `tauri-ipc`, `tauri-security`, `tauri-window`, `tauri-app-system-tray`, `tauri-app-window-menu`, `tauri-app-window-state`, `tauri-app-global-shortcut`, `tauri-app-updater`, `tauri-build` (`full-stack-skills/tauri-skills`); `tauri-agents-project-scaffolder`, `tauri-agents-review`, `tauri-syntax-commands`, `tauri-syntax-permissions`, `tauri-errors-build` (`Impertio-Studio/Tauri-2-Claude-Skill-Package`); `tauri-rsc-harness` (`ericrisco/rsc-harness`); `tauri-signing` (`CopilotKit/OpenBot`)

### `winui3/`
- **Agents (`3`):** `winui-dev.agent.md` (`microsoft/winappCli`), `CSharpExpert.agent.md` (`github/awesome-copilot`), `dotnet-core-expert.md` (`VoltAgent/awesome-claude-code-subagents`)
- **Skills (`33`):** `csharp-pro`, `dotnet-architect` (local); `winui-setup`, `winui-dev-workflow`, `winui-design`, `winui-code-review`, `winui-ui-testing`, `winui-packaging`, `winui-wpf-migration`, `winui-devtools` (`microsoft/winappCli`); `bawa`, `windows-design`, `ux-design`, `os-integrations`, `csharp-winui`, `build-and-verify`, `test-windows-app`, `distribute` (`daveebbelaar/bawa`); `dotnet-csharp-expert`, `dotnet-msbuild`, `dotnet-msbuild-property-patterns`, `dotnet-msbuild-antipatterns`, `dotnet-test-runner`, `dotnet-testability`, `dotnet-diag-performance`, `dotnet-diag-dump-collect` (`dotnet/skills`); `mvvm-toolkit`, `mvvm-toolkit-di`, `mvvm-toolkit-messenger`, `csharp-xunit`, `csharp-mstest`, `winui3-instructions` (`github/awesome-copilot`); `webview2-winui` (`shreyam1008/shre-skills`)

### `avalonia/`
- **Skills (`15`):** `avalonia-layout-zafiro`, `avalonia-viewmodels-zafiro`, `avalonia-zafiro-development`, `csharp-pro`, `dotnet-architect` (local); `avalonia-plugin`, `avalonia-bootstrap-and-lifetime`, `avalonia-bindings-and-xaml`, `avalonia-styling-and-resources`, `avalonia-fluent-design`, `avalonia-controls-and-windowing`, `avalonia-accessibility-and-validation` (`wieslawsoltes/development-plugin-for-avalonia`); `wpf` (`managedcode/dotnet-skills`); `desktop-mvvm` (`codewithmukesh/dotnet-claude-kit`); `windows-native` (`Destro01400/windows-native`)

### `electron/`
- **Agents (`1`):** `electron-pro.md` (`VoltAgent/awesome-claude-code-subagents`)
- **Skills (`4`):** `electron-development` (local); `electron-best-practices` (`jwynia/agent-skills`); `desktop-electron` (`OpenHands/OpenHands`); `agent-browser-electron` (`vercel-labs/agent-browser`)
