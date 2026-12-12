# Architecture Source of Truth (`SoT-ARCH.md`)

> Canonical architecture spec for `[PROJECT_NAME]`. Keep `AGENTS.md` lean and maintain system boundaries here.

## 1. System Overview & Stack
- **Stack:** `[tauri | winui3 | avalonia | electron]`
- **Target OS:** Windows 11 / Windows 10 (`x64` / `arm64`)
- **Distribution Format:** `[MSIX | NSIS | WiX | Velopack | Store]`

## 2. Process & Security Boundaries
- **UI / Renderer Process:** `[WebView2 / WinUI XAML / Avalonia / Chromium]`
- **Core / Host Process:** `[Rust / .NET 10 / Node Main]`
- **IPC / Bridge Contract:** `[Typed Tauri Commands | contextBridge | ViewModel Services]`
- **Secrets & Persistence:** Windows Credential Manager / DPAPI (`CurrentUser`), local DB/config paths (`%LOCALAPPDATA%\[AppName]`).

## 3. On-Device AI Integration (If Applicable)
- **Routing:** `[Windows AI APIs (Microsoft.Windows.AI) | Foundry Local 2.1 | Windows ML]`
- **Fallback Strategy:** `[CPU/GPU fallback or cloud endpoint when NPU unavailable]`

## 4. Protected Files & Constraints
- `[List manifests, signing configs, and core bridge files requiring explicit approval]`
