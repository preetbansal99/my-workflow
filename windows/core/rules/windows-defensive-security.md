---
trigger: always_on
description: Mandatory Windows defensive security rule covering UAC least privilege, DPAPI/Credential Manager, WebView2/IPC hardening, and Authenticode signing.
---

# Windows Defensive Security Rule (Always-On)

Every Windows desktop application built with this kit must enforce these baseline security controls:

## 1. Least-Privilege UAC Manifest
- Set `<requestedExecutionLevel level="asInvoker" uiAccess="false" />` in the application manifest by default.
- **Never** request `requireAdministrator` or `highestAvailable` unless a specific administrative hardware/system API strictly requires elevation—and isolate any elevated helper behind an explicit, narrow UAC prompt rather than running the UI process elevated.

## 2. Secrets & Credential Storage (No Plaintext)
- **Never** store API tokens, session cookies, refresh tokens, or encryption keys in plaintext JSON files, `.ini` files, environment dumps, or the Windows Registry (`HKCU\Software\...`).
- **Always** store sensitive credentials using:
  - **Windows Credential Manager** (`CredWriteW` / `CredReadW` / `PasswordVault` / `keyring` crate) for user tokens and secrets, OR
  - **DPAPI** (`CryptProtectData` / .NET `ProtectedData.Protect(..., scope: DataProtectionScope.CurrentUser)`) scoped strictly to `CurrentUser` for local encrypted blobs.

## 3. WebView2 / Tauri / Electron Bridge Hardening
- **Zero arbitrary shell execution:** Never expose unrestricted `cmd.exe`, `powershell.exe`, `ShellExecute`, or `child_process.exec` to web content. Expose only narrow, typed, allowlisted commands.
- **Strict CSP & Origin Isolation:** Enforce a restrictive `Content-Security-Policy` (no `unsafe-eval`, no unpinned remote scripts), validate all IPC payloads with strict schemas on the native/host side, and reject untrusted external origins/redirects.
- **Release Lockdown:** Disable WebView2 / Chromium DevTools, remote debugging ports, and verbose error stack traces in release builds.

## 4. Authenticode Signing & SmartScreen Hygiene
- Sign all release executables, DLLs, MSIX packages, and installers (`.exe`, `.msi`, `.msix`) with **SHA-256 Authenticode** and an **RFC 3161 trusted timestamp** (e.g., `http://timestamp.acs.microsoft.com`) prior to distribution so Windows Defender SmartScreen reputation builds cleanly and binaries are tamper-evident.
- For Microsoft Store / MSIX builds, ensure `Package.appxmanifest` declares only the minimum required capabilities (`runFullTrust` only when needed, avoid broad `broadFileSystemAccess` without justification).
