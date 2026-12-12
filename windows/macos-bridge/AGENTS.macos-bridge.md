# Overlay — Build, Package, Sign & Test Windows Apps from macOS / Linux (`windows/macos-bridge/`)

Use this overlay when your primary development machine is **macOS** or **Linux** and you are shipping a Windows desktop app.

---

## 1. Local Cross-Build & Packaging Matrix (macOS / Linux Host)

| Task | Stack | Tool / Repo | Notes / Command |
|------|-------|-------------|-----------------|
| **Cross-compile Tauri NSIS `.exe`** | Tauri v2 (Rust) | `rust-cross/cargo-xwin` | `cargo xwin build --target x86_64-pc-windows-msvc --release` (or `npx tauri build --runner cargo-xwin --target x86_64-pc-windows-msvc`) |
| **Cross-publish .NET / Avalonia** | Avalonia / .NET 10 | `dotnet publish` | `dotnet publish -c Release -r win-x64 --self-contained` (and `-r win-arm64`) |
| **Cross-package Electron** | Electron | `electron-builder` | `npx electron-builder --win nsis` (uses Wine/NSIS on macOS/Linux; prefer `windows-latest` CI for native add-ons) |
| **Build `.msi` on macOS/Linux** | Generic / WiX | `GNOME/msitools` (`wixl`) | `wixl -o installer.msi installer.wxs` (install via `brew install msitools` / `apt install wixl`) |
| **Build `.msix` on macOS/Linux** | Store / MSIX | `microsoft/msix-packaging` (`makemsix`) | `makemsix pack -d ./app-staging -p MyApp.msix` |
| **Authenticode Sign on macOS/Linux** | All `.exe`/`.msi`/`.msix` | `ebourg/jsign` or `mtrojnar/osslsigncode` | `jsign --storetype PKCS12 --keystore cert.p12 --tsaurl http://timestamp.acs.microsoft.com MyApp.exe` (or `osslsigncode sign -pkcs12 cert.p12 -t http://timestamp.acs.microsoft.com -in in.exe -out out.exe`) |

> **Important Note for WinUI 3:** WinUI 3 / Windows App SDK C++/WinRT XAML compiler requires Windows MSBuild SDKs. Develop/edit on macOS/Linux if desired, and compile/package WinUI 3 inside a local Windows 11 VM or the GitHub Actions `windows-latest` workflow (`.github/workflows/windows-release.yml`).

---

## 2. Local Windows 11 VM Testing (Never Use WSL for GUI Checks)
Run real Windows 11 native GUI, WebView2, WinUI 3, and UIA checks locally via:
- **macOS Apple Silicon (`arm64`):** **`utmapp/UTM`** running Windows 11 ARM64 (with `x64` Prism emulation for `win-x64` testing).
- **Linux (`x86_64` KVM):** **`quickemu-project/quickemu`** (`quickget windows 11 && quickemu --vm windows-11.conf`) or **`dockur/windows`** (containerized KVM Windows 11 with RDP/web viewer).

---

## 3. Cloud CI/CD Release Pipeline (`workflows/windows-release.yml`)
For production releases, Trusted Signing, Microsoft Store submission, and WinGet publishing, use **`workflows/windows-release.yml`** on GitHub Actions `windows-latest`:
- Matrix builds (`tauri`, `winui3`, `avalonia`, `electron`)
- **Azure Artifact Signing** (`azure/artifact-signing-action` with OIDC + `http://timestamp.acs.microsoft.com`)
- Optional **Microsoft Store** submission (`msstore` CLI)
- Automatic **WinGet** manifest PRs (`vedantmgoyal9/winget-releaser` → `microsoft/winget-pkgs`)
