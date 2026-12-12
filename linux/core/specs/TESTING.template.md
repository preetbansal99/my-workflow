# TESTING — Linux Desktop QA & Verification Matrix

> Track automated unit tests, sanitizers, headless Wayland/AT-SPI2 UI verification, and packaging checks.

## 1. Unit, Integration & Sanitizer Gates
- **Unit / Integration Tests:** `<cargo test / ctest / meson test / pytest / npm test>`
- **Sanitizers (C/C++/Unsafe):** AddressSanitizer + UBSan (`-fsanitize=address,undefined`), `valgrind` / ThreadSanitizer where applicable
- **IPC / Portal Mocks:** Verify behavior when D-Bus portals cancel or return permission denied

## 2. Isolated Headless Compositor & Live UI Verification
- **Compositor Harness:** `weston --backend=headless-backend.so` / `cage` / `kwin_wayland --virtual` / `xvfb-run -a` (never pollute host desktop session)
- **Live MCP Inspection:** Stack MCP (`gtk-mcp`, `kwin-mcp`, `slint/mcp`, `mcp-server-tauri`, `electron-driver`, `agent-desktop-linux`)
- **Verified Flows:**
  - [ ] App launches with zero GLib/Qt/WebKitGTK critical warnings
  - [ ] Dark/light theme switch & fractional scaling (125% / 150% / 200%) show no clipping
  - [ ] Keyboard navigation & AT-SPI2 accessible names verified
  - [ ] Tray / GlobalShortcuts / FileChooser portal flow tested

## 3. Crash Triage & Packaging Verification
- **Crash Check:** `coredumpctl list --since -10m` confirms zero new core dumps during QA
- **Flatpak Lint:** `flatpak run org.flatpak.Builder --user ...` + `flatpak-builder-lint` clean
- **Portable Binaries:** `verify-appimage-portability` / `ldd` glibc baseline check (`ubuntu-24.04` or older)
