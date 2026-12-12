# Modular Linux Desktop App Workflow Kit

A 100% self-contained, zero-symlink agent workflow kit for building, hardening, testing, and packaging **Linux desktop applications** across GNOME/GTK4, KDE/Qt 6, Rust Native GUIs, Tauri v2, and Electron — including an optional **Apple Silicon macOS → Linux** cross-build and CI release overlay.

## Directory Layout

```text
linux/
├── README.md
├── MANIFEST.md
├── bootstrap-linux-project.sh        # Installs core/ + stack overlay(s) into any project's .agents/
├── core/                             # Shared Loop Mode, HIG/security/crash rules, packaging, QA, debug & local AI
│   ├── AGENTS.md
│   ├── PROJECT_BRAIN.template.md
│   ├── specs/                        # SoT-ARCH, UI-SPEC, IMPLEMENTATION-PLAN, TESTING templates
│   ├── rules/                        # loop-mode, ponytail, graphify, linux-defensive-security
│   ├── agents/                       # security-auditor, qa-expert, test-automator, debugger
│   ├── skills/                       # 32 core Linux desktop, portal, sandbox, debug, AUR/Nix/AppImage skills
│   └── mcp.linux-core.json           # agent-workspace-linux, computer-use-linux, wbox-mcp
├── gtk4/                             # Overlay 1: GTK4 + Libadwaita 1.6+ + Blueprint (.blp) + Meson
├── qt6/                              # Overlay 2: Qt 6 + QML + KDE Kirigami + KF6 + PySide6/C++
├── rust-native/                      # Overlay 3: Slint, GPUI/gpui-component, Iced/libcosmic, egui
├── tauri/                            # Overlay 4: Website -> Tauri v2 + Rust + WebKitGTK guardrails
├── electron/                         # Overlay 5: Electron + Ozone Wayland + contextBridge hardening
└── macos-bridge/                     # Overlay 6: Apple Silicon cross-build + pinned ubuntu-24.04(-arm) release CI
```

## Quick Start

Bootstrap any new or existing project directory with a single command (zero symlinks; safe to re-run):

```bash
# Native GNOME (GTK4 + Libadwaita 1.6+)
./linux/bootstrap-linux-project.sh --target /path/to/app --stack gtk4

# Native KDE Plasma 6 / Qt 6 (QML + Kirigami / PySide6)
./linux/bootstrap-linux-project.sh --target /path/to/app --stack qt6

# Pure Rust Native GUI (Slint / GPUI / Iced / egui)
./linux/bootstrap-linux-project.sh --target /path/to/app --stack rust-native

# Existing Web App -> Tauri v2 (from Apple Silicon macOS with CI workflow)
./linux/bootstrap-linux-project.sh --target /path/to/app --stack tauri --macos-bridge

# Electron on Linux (Wayland Ozone + strict renderer sandbox)
./linux/bootstrap-linux-project.sh --target /path/to/app --stack electron

# Preview without modifying files
./linux/bootstrap-linux-project.sh --target /tmp/test-linux-app --stack tauri --macos-bridge --dry-run
```

## What Gets Installed Into `<target>`
1. `.agents/rules/`, `.agents/agents/`, `.agents/skills/`, `.agents/specs/` — Physical copies of `core/` + `<stack>/`.
2. `.agents/AGENTS.md` — Merged instructions (`core/AGENTS.md` + `<stack>/AGENTS.<stack>.md`, plus `macos-bridge/AGENTS.macos-bridge.md` if requested).
3. `.agents/mcp.json` — Merged MCP configuration (`core/mcp.linux-core.json` + `<stack>/mcp.<stack>.json`).
4. `PROJECT_BRAIN.md` & `docs/specs/{SoT-ARCH,UI-SPEC,IMPLEMENTATION-PLAN,TESTING}.md` — Seeded only if missing (never overwrites existing project specs).
5. `.github/workflows/linux-release.yml` — Seeded if `--macos-bridge` is set and the workflow does not already exist.

## Key Guardrails Built In
- **Defensive Linux Security:** Bans `--filesystem=host` and root-GUI execution, enforces `ashpd` XDG Portals, `oo7` / `libsecret` keyring storage, Polkit privilege separation, `flatpak-builder-lint`, and deterministic `coredumpctl` crash triage.
- **Compositor & Driver Realism:** Enforces isolated headless QA (`weston --backend=headless-backend.so`, `kwin_wayland --virtual`, `cage`, `xvfb-run`), documents Tauri WebKitGTK `WEBKIT_DISABLE_DMABUF_RENDERER=1` transparency tradeoffs and Plasma tray quirks, Electron Ozone Wayland + `--force-renderer-accessibility`, and Libadwaita 1.6+ / Qt 6 unversioned QML standards.
- **Portable Release Baseline:** CI release workflow pins `ubuntu-24.04` and `ubuntu-24.04-arm` (never `ubuntu-latest` / `ubuntu-26.04`) so `.deb`, `.rpm`, AppImage, and Flatpak artifacts remain portable across supported Linux distributions.
