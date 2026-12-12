# Linux Overlay — macOS (Apple Silicon) to Linux Cross-Build, Packaging & VM QA (`macos-bridge`)

> Use when developing and building Linux desktop apps from an **Apple Silicon macOS** workstation (`arm64` host targeting both `x86_64` and `aarch64` Linux).

## 1. Local macOS Containers, Cross-Compilation & Packaging
- **Rootless Linux Containers on macOS:**
  - Use **Colima** (`abiosoft/colima`: `colima start --arch aarch64 --vm-type vz --vz-rosetta` or `--arch x86_64`), **Lima**, or **OrbStack** to compile native C/C++/GTK4/Qt6 binaries inside clean Ubuntu/Fedora rootfs environments without VM overhead.
- **Rust Cross-Compilation:**
  - Use **`cargo-zigbuild`** (`cargo zigbuild --target x86_64-unknown-linux-gnu.2.39`) to target deterministic older `glibc` versions directly from macOS, or **`cross-rs`** (`cross build --target x86_64-unknown-linux-gnu`) backed by Colima/Docker for C-linked crates (WebKitGTK, `gtk4-rs`, `dbus`, `openssl`).
- **Native macOS `.deb` & `.rpm` Creation (`nfpm`):**
  - Install **`goreleaser/tap/nfpm`** directly on macOS (`brew install goreleaser/tap/nfpm`) to emit reproducible `.deb` and `.rpm` packages straight from compiled artifacts (`nfpm pkg --packager deb` / `nfpm pkg --packager rpm`).
- **Nix Cross-Builds on Apple Silicon:**
  - Combine **`nix-darwin`** with **`input-output-hk/nix-linux-builder`** (Rosetta-enabled Linux VM builder) so `nix build .#packages.x86_64-linux.default` runs seamlessly from macOS.

## 2. Real Wayland / X11 / Tray / Flatpak Testing on Apple Silicon
Never declare Linux GUI/tray/portal behavior verified solely from static cross-compilation:
- Run a local **ARM64 Ubuntu Desktop or Fedora Workstation VM** in **UTM** (`utmapp/UTM` with Apple Virtualization / VirtIO GPU) or Lima GUI to verify:
  - Native Wayland CSD/SSD rendering & fractional scaling
  - StatusNotifierItem (`ksni` / AppIndicator) tray menus in GNOME & KDE Plasma 6
  - `org.freedesktop.portal.*` dialogs & Flatpak `flatpak run` sandbox permissions
  - `coredumpctl` clean exit checks

## 3. Mandatory Portable Glibc Baseline Rule (CI & Releases)
- **NEVER use `ubuntu-latest` for portable `.deb` or AppImage releases** (starting late 2026, `ubuntu-latest` maps to **`ubuntu-26.04`** with a newer `glibc` that breaks binaries on Ubuntu 24.04 LTS, Debian 12/13, Mint, and older Fedora/RHEL systems).
- **ALWAYS pin explicit runners in GitHub Actions:**
  - `ubuntu-24.04` for `x86_64` (`amd64`) portable builds
  - `ubuntu-24.04-arm` for `aarch64` (`arm64`) portable builds
- Reference workflow template copied to `.github/workflows/linux-release.yml` when `--macos-bridge` is enabled (builds Flatpak + `flatpak-builder-lint`, AppImage, `.deb`/`.rpm` via `nfpm`, GPG + `sigstore/cosign` `SHA256SUMS.txt` attestation, and optional AUR publish via `rursache/aur-deploy@v2`).
