# Linux Overlay — Pure Rust Native GUIs (`rust-native`)

> Appended to `core/AGENTS.md` for pure Rust Linux desktop apps using **Slint**, **GPUI / gpui-component**, **Iced / libcosmic**, or **egui**. Choose one UI lane in `docs/specs/SoT-ARCH.md` and keep shared state strictly decoupled from rendering.

## 1. Framework Lanes & Verification Commands

### Lane A: Slint (`.slint` declarative UI)
- Enable fast iteration with live preview:
  ```bash
  SLINT_LIVE_PREVIEW=1 cargo run --features slint/live-preview
  ```
- Run static syntax/type checks and formatting after every `.slint` edit:
  ```bash
  slint-viewer --check .
  slint-lsp format --check <file.slint>
  ```
- Enable `slint/mcp` (embedded Slint MCP HTTP server) or `RKTakami/mcp-rust-slint-server` to inspect live `.slint` component trees and states.

### Lane B: GPUI (`gpui-kit` / `gpui-component`)
- **Exact Revision Pinning Rule:** Always inspect the exact **`gpui` / `gpui-component` commit rev or tag in `Cargo.lock` and `~/.cargo/git/checkouts/`** before writing code. NEVER assume `main` HEAD APIs match the pinned crate because GPUI evolves rapidly across revisions.
- Keep heavy async work on background executors (`cx.background_spawn(...)`) and update entities strictly on the foreground `App` / `Window` context.

### Lane C: Iced / libcosmic (COSMIC Desktop)
- Verify message passing, subscriptions, cosmic applets/theming, and `iced::Task` patterns directly against official **`book.iced.rs`** / **`libcosmic-book`** documentation rather than outdated pre-0.13 `Command::perform` tutorials.

### Lane D: egui (`eframe`)
- Watch out for **Wayland touchpad scroll scaling issues (`emilk/egui#8985`)**: test smooth trackpad scrolling and HiDPI `pixels_per_point` scaling explicitly under native Wayland (`eframe` `wgpu` / `glow` backends) and expose clean keyboard accessibility hooks where needed.

## 2. Rust Linux Desktop Hygiene
- Pair `rust-pro`, `rust-async-patterns`, `rust-review`, and `rust-testing-quality` skills for borrow-checker cleanliness, zero `unwrap()` in UI event paths, and bounded async channels.
- Standardize Linux integration using `ashpd` (Portals), `zbus` v6 (D-Bus), `oo7` (Secret Service), and `ksni` (StatusNotifierItem tray).
