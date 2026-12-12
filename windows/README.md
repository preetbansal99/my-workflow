# Windows Desktop App Development Workflow Kit (`windows/`)

A 100% self-contained, modular Windows desktop workflow kit for Antigravity IDE and multi-agent coding workflows, built with physical copies (zero symlinks) across a shared `core/` and five selectable overlays: **`tauri`**, **`winui3`**, **`avalonia`**, **`electron`**, and **`macos-bridge`**.

---

## Architecture

```text
windows/
├── README.md
├── MANIFEST.md
├── bootstrap-windows-project.sh
├── core/                         # 62 skills, 6 agents, 4 rules, 4 spec templates, mcp.windows-core.json
├── tauri/                        # Overlay 1: Tauri v2 + Rust + Web (20 skills, 1 agent, mcp.tauri.json)
├── winui3/                       # Overlay 2: WinUI 3 + Windows App SDK + .NET 10 (33 skills, 3 agents, mcp.winui3.json)
├── avalonia/                     # Overlay 3: Avalonia 11.3/12 + WPF + Velopack (15 skills, mcp.avalonia.json)
├── electron/                     # Overlay 4: Electron + Node Desktop App (4 skills, 1 agent, mcp.electron.json)
└── macos-bridge/                 # Overlay 5: Cross-build, package, sign & test from macOS/Linux + CI workflow
```

---

## Quick Start

Bootstrap any Windows desktop repository (physical copies, zero symlinks):

```bash
# Preview without writing files
./windows/bootstrap-windows-project.sh --target /path/to/MyApp --stack tauri --macos-bridge --dry-run

# Website -> fast Windows desktop app (Tauri v2 + Rust)
./windows/bootstrap-windows-project.sh --target /path/to/MyApp --stack tauri

# Native Windows 11 app (WinUI 3 + .NET 10)
./windows/bootstrap-windows-project.sh --target /path/to/MyApp --stack winui3

# Cross-platform .NET / WPF (Avalonia + Velopack)
./windows/bootstrap-windows-project.sh --target /path/to/MyApp --stack avalonia

# Electron + Node desktop app
./windows/bootstrap-windows-project.sh --target /path/to/MyApp --stack electron

# Add macOS/Linux cross-build rules + GitHub Actions release workflow
./windows/bootstrap-windows-project.sh --target /path/to/MyApp --stack tauri --macos-bridge
```

What `bootstrap-windows-project.sh` sets up in `<target>`:
1. Copies `core/{rules,agents,skills}` + `<stack>/{skills,agents}` physically into `<target>/.agents/`.
2. Combines `core/AGENTS.md` + `<stack>/AGENTS.<stack>.md` (and `macos-bridge/AGENTS.macos-bridge.md` if `--macos-bridge`) into `<target>/.agents/AGENTS.md`.
3. Merges `core/mcp.windows-core.json` + `<stack>/mcp.<stack>.json` into `<target>/.agents/mcp.json`.
4. Initializes `<target>/docs/specs/` (`SoT-ARCH.md`, `UI-SPEC.md`, `IMPLEMENTATION-PLAN.md`, `TESTING.md`) and `PROJECT_BRAIN.md` without overwriting existing files.
5. With `--macos-bridge`, copies `macos-bridge/workflows/windows-release.yml` to `<target>/.github/workflows/windows-release.yml` if not already present.

---

## Key Guardrails Included in `core/`

- **Loop Mode & Split Source-of-Truth (`AGENTS.md` + `core/specs/`):** Keeps `AGENTS.md` lean by routing architecture, Fluent 2 UI, vertical-slice plans, and verification into `docs/specs/`.
- **Defensive Security (`core/rules/windows-defensive-security.md`):** Least-privilege UAC (`asInvoker`), Windows Credential Manager / DPAPI (`CurrentUser`), hardened WebView2/Tauri/Electron IPC + CSP, and SHA-256 + RFC 3161 Authenticode signing (`http://timestamp.acs.microsoft.com`).
- **Native Windows GUI Verification:** Bans testing `.exe`, WebView2, or WinUI windows inside WSL; pairs `Windows-MCP`, `mcp-windows`, and `terminator` with stack-specific MCP servers.
- **Windows 11 On-Device AI Routing (`AGENTS.md`):** Routes between `Microsoft.Windows.AI` (noting Phi Silica → Aion Instruct transition Dec 2026–Jan 2027 and no LAF token in Windows App SDK 2.6.4+), **Foundry Local 2.1** (`NPU/GPU/CPU`, C#/JS/Rust SDKs), and **Windows ML** (`Microsoft.Windows.AI.MachineLearning`).

See [`MANIFEST.md`](MANIFEST.md) for the complete inventory and upstream provenance of every skill, agent, rule, and fallback note.
