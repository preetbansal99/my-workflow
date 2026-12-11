# Linux-to-iOS Build, Signing & Simulator Bridge (`linux-bridge/`)

Reference guide for developing, building, code-signing, sideloading, and testing iOS / Apple apps when your primary coding environment is **Linux** (local toolchain or cloud/remote macOS bridge).

---

## 1. Native Linux SwiftPM Toolchain (No Mac Required for Build & Sign)

| Tool | Repo | Purpose | Quick Setup / Commands |
|------|------|---------|------------------------|
| **xtool** | `xtool-org/xtool` | Cross-platform Xcode replacement on Linux: downloads iOS SDK via Apple ID, compiles SwiftPM apps into `.ipa`, and installs onto USB/Wi-Fi devices | ```bash\n# Install & initialize SwiftPM iOS app\nxtool setup\nxtool new MyApp\nxtool dev\n``` |
| **omarchy-apple-dev** | `joshuaswarren/omarchy-apple-dev` | End-to-end Linux setup scripts & templates for Swift + xtool + Neovim/agent workflows on Arch/Omarchy Linux | Clone repo and follow its Linux Swift + iOS SDK bootstrap scripts |
| **rcodesign** | `indygreg/apple-platform-rs` | Pure-Rust Apple code signing & notarization CLI on Linux (signs `.app` / `.ipa` with `.p12` + `.mobileprovision`, no `codesign` binary needed) | ```bash\ncargo install apple-codesign\nrcodesign sign --p12-file cert.p12 --provisioning-profile app.mobileprovision MyApp.ipa\n``` |
| **zsign** | `zhlynn/zsign` | Fast C++ iOS `.ipa` re-signer for Linux/macOS | ```bash\nzsign -k cert.p12 -p <pass> -m app.mobileprovision -o signed.ipa unsigned.ipa\n``` |
| **pymobiledevice3** | `doronz88/pymobiledevice3` | Pure-Python iOS device management, tunnel (`start-tunnel`), syslog, crash reports, DDI mounting, and app install on Linux | ```bash\npip install pymobiledevice3\npymobiledevice3 apps install signed.ipa\npymobiledevice3 syslog live\n``` |
| **Sideloader** | `Dadoum/Sideloader` | Open-source cross-platform Apple ID / Anisette-compatible iOS sideloader for Linux | Use to sign & install development `.ipa` builds with free/paid Apple Developer accounts from Linux |

---

## 2. Remote / Cloud Simulator & Real-Device AI Agent Bridges

| Tool | Repo | Purpose | Usage |
|------|------|---------|-------|
| **simulator-use** | `NoMac-app/simulator-use` | Cloud-hosted iOS Simulator accessible from Linux with agent UI control | ```bash\nnpx simulator-use cloud start\n``` |
| **iphone-mcp** | `DamienDrash/iphone-mcp` | MCP server controlling a physical/tethered iPhone over `pymobiledevice3` / WebDriverAgent | Register in your agent `mcp_config.json` to inspect UI hierarchy, tap, and capture screenshots from Linux |

---

## 3. GitHub Actions macOS Runners (CI/CD & TestFlight)

When you need official Xcode 27 SDK builds, XCTest/Swift Testing on Apple simulators, or App Store Connect / TestFlight uploads from a Linux dev workflow:

- **Starter Template:** `Q42/template-ios` — clean CI/CD workflow patterns for Swift/iOS projects.
- **Official Signing & Upload Actions (`Apple-Actions/*`):**
  - `apple-actions/import-codesign-certs` — import `.p12` distribution/development certs into ephemeral macOS runner keychain
  - `apple-actions/download-provisioning-profiles` — pull App Store / Ad-Hoc / Development provisioning profiles via App Store Connect API key
  - `apple-actions/upload-testflight-build` — upload signed `.ipa` directly to TestFlight

```yaml
# .github/workflows/ios-ci.yml (runs on macos-latest from any Linux git push)
jobs:
  build-test:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build & Unit Test
        run: xcodebuild test -scheme MyApp -destination 'platform=iOS Simulator,name=iPhone 17'
```
