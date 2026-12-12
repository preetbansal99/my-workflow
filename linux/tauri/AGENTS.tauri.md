# Linux Overlay — Tauri v2 (`tauri`)

> Appended to `core/AGENTS.md` for Tauri v2 + Rust + Web frontend desktop apps running on Linux (WebKitGTK).

## 1. Hard Tauri v2 Security & API Rules
- **Hard Ban on Tauri v1 Patterns:** NEVER use legacy `tauri.conf.json` `allowlist`, `@tauri-apps/api/tauri`, or `tauri v1` event/fs plugins. Enforce **Tauri v2 ACL capabilities** (`src-tauri/capabilities/*.json`) and `@tauri-apps/api/core` (`invoke`).
- **Least-Privilege Capabilities:** Grant the narrowest possible capability scopes per window label. Never enable arbitrary shell execution (`tauri-plugin-shell` open/execute wildcards) or unrestricted `fs` host globs (`**`) without explicit user confirmation.
- **IPC Contract Discipline:** Validate every Rust `#[tauri::command]` payload with strict `serde` structs and explicit error enums (`Result<T, AppError>`), never raw untyped JSON blobs or silent unwraps.

## 2. Mandatory Linux WebKitGTK & Compositor Guardrails
WebKitGTK on Linux has three known compositor/driver traps — handle them explicitly rather than debugging blindly:
1. **NVIDIA + Wayland GBM / DMABUF Crashes & Blank Frames:**
   - Symptoms: blank WebView, freeze on launch, or `Gdk-Message: Error 71 (Protocol error)` / EGL failures on NVIDIA proprietary drivers under Wayland.
   - Mitigation: Document or selectively apply **`WEBKIT_DISABLE_DMABUF_RENDERER=1`** (or test `WEBKIT_DISABLE_COMPOSITING_MODE=1` as last resort).
   - **Tradeoff Warning:** `WEBKIT_DISABLE_DMABUF_RENDERER=1` fixes GPU buffer crashes/freezes **but disables/breaks hardware-accelerated transparent rounded corners (`transparent: true`), `backdrop-filter: blur()`, and smooth WebGL compositing**. Never ship `transparent: true` frameless glass windows as mandatory on Linux without testing both `DMABUF=0` fallback and opaque CSD/SSD styling.
2. **KDE Plasma Wayland Restore-from-Tray Bug:**
   - Closing to tray (`hide()`) and restoring (`show()` / `set_focus()`) on KWin Wayland can fail to raise/activate the window or show an unresponsive titlebar restore button unless `app_id` matches the `.desktop` entry and focus/unminimize sequences handle Wayland activation tokens carefully. Test close-to-tray + tray restore explicitly on Plasma 6.
3. **System Tray Left-Click & Tooltip Limits (`libayatana-appindicator`):**
   - Tauri's default Linux tray relies on `libayatana-appindicator` / AppIndicator D-Bus, which **ignores primary left-click events in GNOME/KDE** (opening the menu instead) and strips rich dynamic tooltips or custom StatusNotifierItem actions.
   - **Rule:** Design Linux tray UX around menu items as primary actions OR replace `tray-icon` with **`ksni`** (StatusNotifierItem + DBusMenu) when custom left-click activate or KDE native behavior is required.

## 3. Live Linux DOM, Screenshots & IPC QA
- Pair `tauri-v2-expert` agent with `cesarandreslopez/tauri-agent-tools` (skills: `tauri-agent-tools`, `tauri-bridge-setup`, `tauri-debug-quickstart`, plus `AGENTS.tauri-agent-tools.md`) and **`hypothesi/mcp-server-tauri`** (`npx @hypothesi/tauri-mcp-server`).
- Strip all test/bridge plugins from release builds (`#[cfg(debug_assertions)]` / separate Cargo feature) before packaging AppImage/Flatpak/`.deb`.
