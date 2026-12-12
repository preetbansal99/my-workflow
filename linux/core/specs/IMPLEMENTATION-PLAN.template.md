# IMPLEMENTATION-PLAN — Linux Desktop Vertical Slices

> Concrete, atomic task checklist produced after `brain-reader` + Intention Gate approval (`go`).

## Phase 1: Foundation & XDG/App-ID Wiring
- [ ] Initialize build system & reverse-DNS App ID across `.desktop`, metainfo XML, and binary entrypoint
- [ ] Configure XDG directories (`$XDG_CONFIG_HOME`, `$XDG_DATA_HOME`), Secret Service integration (`oo7` / `libsecret`), and Portal clients (`ashpd` / `libportal`)
- [ ] Wire Flatpak manifest (`finish-args`) / packaging skeleton early so sandbox constraints are tested from slice 1

## Phase 2: Vertical Slices
### Slice 1: `<Core User Journey>`
- [ ] Data & D-Bus / local backend layer
- [ ] UI screen + declarative layout + loading/empty/error states
- [ ] Headless Wayland / Xvfb / MCP UI smoke test

### Slice 2: `<Secondary Feature>`
- [ ] Implementation + integration tests

## Phase 3: Hardening & Packaging
- [ ] Security audit (`flatpak-builder-lint`, `insecure-defaults`, sanitizer/ASan runs, Polkit review)
- [ ] Cross-distro packaging checks (Flatpak, AppImage portability, `.deb`/`.rpm` via `nfpm`)
