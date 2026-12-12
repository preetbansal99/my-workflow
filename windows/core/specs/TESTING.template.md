# Testing & Verification Matrix (`TESTING.md`)

> Verification contract for `[PROJECT_NAME]`. Never verify Windows desktop `.exe`, WebView2, or WinUI windows inside WSL.

## 1. Build & Automated Tests
- **Build:** `[cargo build | dotnet build | npm run build]`
- **Unit / Integration Tests:** `[cargo test | dotnet test | vitest]`
- **Security & Manifest Audit:** `[UAC asInvoker check, DPAPI/Credential Manager check, IPC/CSP check]`

## 2. Live Native Windows UI Verification
Run natively on Windows (or a Windows 11 VM / `windows-latest` runner) using the stack's MCP server:
- Launch app and verify initial window render, theme switch (Light/Dark), and keyboard navigation.
- Exercise every primary user flow (forms, dialogs, tray/menus, error/empty states).
- Verify clean exit and zero unhandled crash dumps.
