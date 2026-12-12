# Stack Overlay — Tauri v2 + Rust + Web (`windows/tauri/`)

## 1. Hard Bans & Tauri v2 Rules
- **HARD BAN on Tauri v1 patterns:** Never use Tauri v1 `tauri.allowlist.*` configuration in `tauri.conf.json`, and never import `@tauri-apps/api/tauri`.
- **Mandatory Tauri v2 APIs & ACLs:**
  - Always import frontend invoke/core primitives from `@tauri-apps/api/core` (`invoke`, etc.).
  - Enforce granular **Tauri v2 capabilities** under `src-tauri/capabilities/*.json` (least-privilege permissions scoped per window label and URL origin).
- **IPC & Rust Safety:** Validate all command arguments in Rust, avoid `.unwrap()` / `.expect()` on untrusted inputs or I/O in production paths, keep secrets in Windows Credential Manager / DPAPI (`keyring` crate / Win32 DPAPI), and never expose unrestricted shell plugins to webviews.

## 2. Standard Website-to-Windows Wrapping Flow
1. **Initialize:** `npx @tauri-apps/cli@latest init` (or scaffold alongside existing frontend).
2. **Wire `build.frontendDist`:** Point `tauri.conf.json` `build.frontendDist` (and `devUrl`) at the website's built static/SSG output or local bundle (never wrap a remote unverified URL without strict CSP & capability isolation).
3. **Lock Down Capabilities:** Replace default broad permissions with explicit capability files under `src-tauri/capabilities/*.json`.
4. **Native Desktop Integrations:** Add system tray (`tauri-app-system-tray`), native window menu (`tauri-app-window-menu`), persistent window bounds (`tauri-app-window-state`), global shortcuts (`tauri-app-global-shortcut`), and signed delta auto-updates (`tauri-app-updater`).
5. **Build & Verify Natively on Windows:**
   - Rust checks: `cargo check`, `cargo test`, `cargo clippy -- -D warnings`
   - Package: `npx tauri build` (NSIS `.exe` / WiX `.msi`)
   - Live UI & IPC verification: verify via `hypothesi/mcp-server-tauri` (`npx @hypothesi/tauri-mcp-server`) or `mpiton/tauri-pilot` (configured in `mcp.tauri.json`).
