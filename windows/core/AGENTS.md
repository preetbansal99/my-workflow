# Workspace Rules — Windows Desktop App (Antigravity IDE)

## 1. Split Source-of-Truth Documentation
Keep `AGENTS.md` concise and route living specifications into dedicated docs under `docs/specs/` (initialized from `.agents/specs/`):
- `docs/specs/SoT-ARCH.md` — architecture, IPC boundaries, persistence, AI routing
- `docs/specs/UI-SPEC.md` — Fluent 2 tokens, windowing, states, accessibility
- `docs/specs/IMPLEMENTATION-PLAN.md` — vertical-slice milestones
- `docs/specs/TESTING.md` — unit, integration, and live native UI verification matrix

## 2. Loop Mode Pipeline (5 Phases)
Every non-trivial feature, refactor, or bugfix follows `.agents/rules/loop-mode.md`:
1. **Phase 1 — Intention Gate:** Read `PROJECT_BRAIN.md` (via `brain-reader`) + `docs/specs/SoT-ARCH.md`, produce Task Briefing & Implementation Plan, and **HALT AND WAIT for `go`**.
2. **Phase 2 — UI Design Review:** Validate Fluent 2 foundations, dark/light themes, keyboard/a11y, and window states in `docs/specs/UI-SPEC.md` (**HALT for UI approval** when adding/changing screens).
3. **Phase 3 — Vertical-Slice Implementation & Live MCP UI Verification:** Implement minimal vertical slices under `.agents/rules/ponytail.md` (`full` mode) and verify live UI behavior via the stack's configured Windows MCP tools.
4. **Phase 4 — Security, QA & Crash Audit:** Run `.agents/rules/windows-defensive-security.md` checks, automated test suite, and crash/dump triage (`windbg-*` / `debug-crash-dump`).
5. **Phase 5 — Release & Git Gate:** Run packaging/signing checks (`winapp-package`, `winapp-signing`, `nsis-installer-generator` / `wix-toolset-config`), show full `git status` + diff, and **HALT for explicit user confirmation** before `git add`, `git commit`, or `git push`.

## 3. Native Windows Verification Rule (CRITICAL)
- **NEVER verify Windows desktop `.exe`, WebView2, WinUI 3, Avalonia, or Electron GUI windows inside WSL.** WSLg / X11 forwarding does not accurately reproduce Windows DWM composition, WebView2 GPU/IPC behavior, DPI scaling, UAC, or UI Automation trees.
- Always run live GUI and UIA verification **natively on Windows** (host Windows 11, a local Windows 11 VM, or a `windows-latest` CI runner) using `mcp.windows-core.json` (`Windows-MCP`, `mcp-windows`, `terminator`) and your stack MCP server.

## 4. Windows 11 On-Device AI Routing Note
When adding local AI features on Windows 11:
- **Windows AI APIs (`Microsoft.Windows.AI`):** Use for Copilot+ PC NPU-accelerated text, imaging, and recall/semantic primitives. Note the **Phi Silica → Aion Instruct** model transition window (Dec 2026–Jan 2027) and note that **Windows App SDK 2.6.4+ removes the Limited Access Feature (LAF) token requirement** for these APIs.
- **Foundry Local 2.1:** Use for local OpenAI-compatible model serving across **NPU / GPU / CPU** with official **C# / JS / Rust SDKs** (works broadly on non-Copilot+ hardware too; see `local-ai-agents` skill).
- **Windows ML (`Microsoft.Windows.AI.MachineLearning`):** Use for custom ONNX model inference with automatic Execution Provider (EP) selection across DirectML / NPU / CPU.

## 5. Ponytail Always-On Rule (`.agents/rules/ponytail.md`)
- **`ponytail` (`full` mode)** is permanently active across every task and subagent. Trace all callers and IPC/XAML/schema boundaries before editing, reuse existing primitives, and never simplify away defensive security checks.
