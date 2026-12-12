# SoT-ARCH — Linux Desktop Architecture Source of Truth

> Keep architectural decisions concise and authoritative here instead of bloating `AGENTS.md`.

## 1. Application Identity & Runtime Topology
- **Reverse-DNS App ID:** `<org.example.AppName>` (must match `.desktop`, D-Bus bus name, Flatpak ID, AppStream ID, and Wayland `app_id`)
- **UI Stack:** `GTK4 + Libadwaita` | `Qt 6 + QML / Kirigami` | `Rust Native (Slint / GPUI / Iced / egui)` | `Tauri v2` | `Electron`
- **Target Displays:** Wayland-native primary (`--socket=wayland`), X11 / XWayland fallback policy, HiDPI / fractional scaling behavior

## 2. Linux Desktop Integration & Standardized Crates / APIs
- **XDG Desktop Portals:** `ashpd` (Rust) or `libportal` / D-Bus `org.freedesktop.portal.*` (file chooser, notifications, background, URI open, Wayland `GlobalShortcuts`)
- **D-Bus IPC:** `zbus` v6 (Rust) / `GDBus` (GLib) / `QtDBus` (Qt 6) — document exported interfaces & peer authorization
- **Secrets & Keyring:** FreeDesktop Secret Service (`oo7` in Rust, `libsecret` in C/Python) or `org.freedesktop.portal.Secret` (zero plaintext tokens in `~/.config/`)
- **System Tray:** StatusNotifierItem (`ksni` in Rust, `KStatusNotifierItem` in KDE, `AppIndicator` D-Bus protocol) — avoid legacy XEmbed
- **Media Control (if applicable):** `mpris-server` / `org.mpris.MediaPlayer2`

## 3. Privilege Boundaries & Sandboxing
- **Sandbox Target:** Flatpak (`finish-args` manifest) / Snap / Bubblewrap / Landlock + seccomp-bpf
- **Privileged Helpers (if any):** Split unprivileged GUI from narrow D-Bus root helper authorized via Polkit `.policy` (`auth_admin_keep`)

## 4. Local AI / GPU Compute (Optional)
- **Inference Engine:** `llama.cpp` (`-DGGML_BACKEND_DL=ON`) | `Ollama` (`OLLAMA_VULKAN=1`) | `ONNX Runtime` (CUDA / TensorRT / MIGraphX / OpenVINO / WebGPU EP) | `whisper.cpp`
- **CPU Fallback & VRAM Limits:** `<model constraints and graceful degradation>`

## 5. Persistence & Packaging Targets
- **Config / Data / Cache:** `$XDG_CONFIG_HOME`, `$XDG_DATA_HOME`, `$XDG_CACHE_HOME`, `$XDG_STATE_HOME`
- **Distribution Formats:** Flatpak (Flathub), AppImage (`AppImagePackaging`), `.deb` / `.rpm` (`nfpm`), AUR (`PKGBUILD`), Nix Flake (`flake.nix`)
