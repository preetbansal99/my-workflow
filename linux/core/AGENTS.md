# Linux Desktop Workflow — Core AGENTS Instructions

> Self-contained Linux desktop engineering workflow combining Loop Mode rigor, split Source-of-Truth documentation, Wayland-first APIs, defensive security, and isolated live UI QA.

## 1. Mandatory Loop Mode Pipeline (Phases 1–5)
Every non-trivial feature, refactor, or bugfix follows `.agents/rules/loop-mode.md`, `.agents/rules/ponytail.md` (`full` minimal-diff engineering), `.agents/rules/graphify.md`, and `.agents/rules/linux-defensive-security.md`:

1. **Phase 1 — Intention Gate:** Run `brain-reader` on `PROJECT_BRAIN.md` + `docs/specs/*.md`, produce the Task Briefing and vertical-slice plan, and **HALT AND WAIT for explicit user approval (`go`)** before modifying code.
2. **Phase 2 — HIG & UI Spec Review:** Finalize `docs/specs/UI-SPEC.md` (GNOME HIG / KDE HIG / WCAG 2.2 AA contrast, keyboard navigation, AT-SPI2 semantics, dark/light portal response, Loading/Empty/Error/Offline states) and **HALT for approval** before building UI screens.
3. **Phase 3 — Vertical-Slice Build & Isolated Headless QA:** Implement feature-by-feature end-to-end (backend/D-Bus + UI + tests). Verify every visual slice inside an isolated compositor (`weston --backend=headless-backend.so`, `cage`, `kwin_wayland --virtual`, or `xvfb-run -a`) plus stack MCP inspection — never hijack the developer's active desktop session without explicit intent.
4. **Phase 4 — Security, Sanitizer & Crash Audit:** Run `security-auditor` / `insecure-defaults`, ASan/UBSan or `zeroize-audit` (for C/C++/unsafe Rust), `flatpak-builder-lint` (if packaged as Flatpak), and `coredumpctl list` crash check.
5. **Phase 5 — Packaging & Git Gate:** Verify portable builds (Flatpak / AppImage / `.deb` / `.rpm` / AUR / Nix) and present `git status` + diff summary, then **HALT for explicit user confirmation** before committing.

## 2. Split Source-of-Truth Docs (Keep `AGENTS.md` Lean)
Store durable project truth in split files under `docs/specs/` (templates in `.agents/specs/`) plus `PROJECT_BRAIN.md` and `NOTES.md`, rather than bloating `AGENTS.md`:
- `PROJECT_BRAIN.md` — High-level index, active constraints, and commands.
- `docs/specs/SoT-ARCH.md` — App ID, stack, D-Bus/Portals, Secret Service, Polkit boundary, Local AI engine.
- `docs/specs/UI-SPEC.md` — HIG rules, breakpoints, shortcuts, screen states matrix.
- `docs/specs/IMPLEMENTATION-PLAN.md` — Atomic vertical-slice checklist.
- `docs/specs/TESTING.md` — Unit, sanitizer, headless compositor QA, and packaging checklist.
- `NOTES.md` — Session discoveries, upstream compositor quirks, deferred technical debt (`ponytail:` items).

## 3. Standardized Linux Desktop Crates & APIs
Unless the project specifies an existing equivalent, standardize on modern Wayland/XDG-compliant libraries:
- **XDG Desktop Portals & Wayland GlobalShortcuts:** **`ashpd`** (Rust) or `libportal` (C/GTK/Vala) / D-Bus `org.freedesktop.portal.*`. Never use `XGrabKey` or direct `~/.config/autostart` writes when Portals apply.
- **D-Bus IPC:** **`zbus` v6** (Rust), `GDBus` (GLib/GTK), or `QtDBus` (Qt 6).
- **Secrets Storage:** **`oo7`** (Rust Secret Service + encrypted portal store) or `libsecret` / `QtKeychain`.
- **System Tray:** **`ksni`** (Rust StatusNotifierItem) or KDE `KStatusNotifierItem`. Avoid obsolete `libayatana-appindicator` / `gtk-tray-icon` XEmbed APIs.
- **Media Controls (MPRIS2):** **`mpris-server`** (Rust) or standard `org.mpris.MediaPlayer2.Player` D-Bus object.
- **Wayland vs X11 & App ID:** Always set reverse-DNS `app_id` consistently across `.desktop` filename (`<app_id>.desktop`), `StartupWMClass` / Wayland `xdg_toplevel.set_app_id`, Flatpak manifest ID, and D-Bus well-known name so dock pinning, icons, and portals bind properly.

## 4. Cross-Vendor Linux Local AI GPU Reference
When embedding local AI inference on Linux across NVIDIA, AMD, and Intel GPUs:
- **`llama.cpp`:** Build with **`-DGGML_BACKEND_DL=ON`** (dynamic backend loading) plus Vulkan/CUDA/ROCm/SYCL backends so a single app package dynamically selects the host GPU backend at runtime without forcing CUDA `.so` dependencies on AMD/Intel systems.
- **Ollama:** Prefer **`OLLAMA_VULKAN=1`** for broad AMD/Intel/mixed GPU support; document `cap_perfmon` (`CAP_PERFMON`) when GPU telemetry/profiling metrics are needed without root.
- **ONNX Runtime (ORT):** Route GPU acceleration via CUDA / TensorRT Execution Providers on NVIDIA, **MIGraphX EP** on AMD ROCm GPUs (prefer MIGraphX EP over deprecated ROCm EP), and **OpenVINO EP** or WebGPU EP on Intel/cross-vendor hardware, always with a graceful CPU fallback.
- **`whisper.cpp`:** Ship Vulkan or OpenBLAS/CPU fallback (`GGML_VULKAN=1` / `GGML_CUDA=1`) with clear model download progress and XDG cache storage (`$XDG_CACHE_HOME/<app>/models`).

## 5. Subagent Routing
- Security / Sandboxing review: `security-auditor` agent + `sota-sandboxing`, `insecure-defaults`, `zeroize-audit`, `c-review`, `rust-review`.
- Debugging & Crash triage: `debugger` agent + `gdb-cli`, `the-art-of-debugging`, `address-sanitizer`, `libfuzzer`.
- QA & Desktop UI inspection: `qa-expert` & `test-automator` agents + `agent-desktop-linux`, `ui-design-review`.
- Packaging & Distribution: `make-standalone-appdir`, `build-appimage-ci`, `verify-appimage-portability`, `aur-pkgbuild`, `aur-audit`, `nix-flakes`.
