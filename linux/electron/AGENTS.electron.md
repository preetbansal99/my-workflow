# Linux Overlay — Electron + Node Desktop App (`electron`)

> Appended to `core/AGENTS.md` for Electron + Chromium Linux desktop applications (eliminates WebKitGTK rendering quirks at the cost of Chromium bundle size).

## 1. Hard Electron Renderer & IPC Security
- **Mandatory BrowserWindow Defaults (zero exceptions):**
  - `contextIsolation: true`
  - `sandbox: true`
  - `nodeIntegration: false`
  - `webSecurity: true`
- **Typed `contextBridge` Preload APIs:** Expose only narrow, validated channels (`ipcRenderer.invoke` / scoped `on` listeners returning unsubscribe callbacks) via `preload.ts`. NEVER expose raw `ipcRenderer`, `fs`, `child_process`, or `require` to the renderer.
- **Navigation & CSP Guardrails:** Block unexpected `will-navigate` and `setWindowOpenHandler` origins; enforce strict Content Security Policy headers and reject unsafe external protocol handlers (`file://`, `smb://`).

## 2. Mandatory Linux Wayland Ozone & Accessibility Flags
- **Native Wayland Support:** Enable Chromium Ozone auto-detection so Electron runs natively on Wayland (HiDPI crisp rendering, touchpad gestures) while falling back cleanly on X11:
  - Pass `--ozone-platform-hint=auto` (or call `app.commandLine.appendSwitch('ozone-platform-hint', 'auto')` before `app.whenReady()`).
  - Test fractional scaling (`--enable-features=WaylandWindowDecorations` where appropriate) under both GNOME Mutter and KDE KWin.
- **AT-SPI2 Accessibility for QA & Screen Readers:**
  - Always test Linux accessibility/UIA automation with **`--force-renderer-accessibility`** enabled so Chromium exposes the full DOM accessibility tree over AT-SPI2.
- **Tray & Keyring on Linux:** Prefer `safeStorage` backed by `gnome_libsecret` / `kwallet` (check `safeStorage.isEncryptionAvailable()`) and keep `Tray` menu-driven for GNOME/KDE compatibility.

## 3. Build, Packaging & Automated QA Loops
- Standardize builds on `electron-vite` + `electron-builder` (AppImage / `.deb` / `.rpm` / unpacked tarball for Flatpak `zypak` wrapper).
- Verify live windows via **`mesomya/electron-driver`**, **`robertn702/playwright-mcp-electron`**, or Playwright's `_electron.launch()` + **`--remote-debugging-port=9222`** inside `xvfb-run -a` or headless Wayland.
