# Stack Overlay — Electron + Node Desktop App (`windows/electron/`)

## 1. Mandatory Renderer & IPC Security
Every `BrowserWindow` (including secondary/modal windows) MUST enforce:
- `contextIsolation: true`
- `sandbox: true`
- `nodeIntegration: false`
- `webSecurity: true`
- **Typed `contextBridge` Preload APIs:** Never expose raw `ipcRenderer` (`ipcRenderer.on`, `ipcRenderer.send`, `ipcRenderer.invoke`) directly to the renderer. Expose narrow, strongly-typed functions via `contextBridge.exposeInMainWorld(...)`, validate every payload in the main process (`ipcMain.handle`), and verify `event.senderFrame` origin.
- **Navigation & Window Guards:** Block `will-navigate` to untrusted origins and deny `setWindowOpenHandler` popups unless explicitly allowlisted (`shell.openExternal` for validated `https:` URLs only).

## 2. Build, Updates & Verification
- **Bundling & Packaging:** Use **`electron-vite`** for main/preload/renderer builds and **`electron-builder`** + **`electron-updater`** for NSIS / MSIX installers and signed delta updates.
- **Secrets:** Never store secrets in `electron-store` plaintext JSON — use Electron `safeStorage` (backed by Windows DPAPI) or Windows Credential Manager.
- **Live Verification:** Run native Windows E2E & GUI verification using **`mesomya/electron-driver`** and **`robertn702/playwright-mcp-electron`** (configured in `mcp.electron.json`).
