# Linux Overlay — GTK4 + Libadwaita 1.6+ (`gtk4`)

> Appended to `core/AGENTS.md` for native GNOME / GTK4 desktop applications.

## 1. Mandatory Declarative UI & Libadwaita 1.6+ Rules
- **Declarative Blueprint (`.blp`):** Author all new UI templates in **Blueprint (`.blp`)** rather than verbose raw `.ui` XML. Compile and validate every `.blp` edit immediately with `blueprint-compiler compile` (or `meson compile`) before advancing.
- **Libadwaita 1.6+ Modern Dialogs & Widgets (banned legacy APIs):**
  - Use **`Adw.AboutDialog`** and **`Adw.PreferencesDialog`** (never deprecated `Adw.AboutWindow` / `Adw.PreferencesWindow`).
  - Use **`Adw.AlertDialog`** (never `Gtk.MessageDialog` or deprecated `Adw.MessageDialog`).
  - Use **`Adw.StyleManager`** (`adw_style_manager_get_default()`) for light/dark theme integration (never deprecated `Gtk.StyleContext`).
  - Use stock `Adw.*` layout & row primitives: `Adw.ToolbarView`, `Adw.NavigationView`, `Adw.NavigationSplitView`, `Adw.Breakpoint`, `Adw.ActionRow`, `Adw.SwitchRow`, `Adw.ComboRow`, `Adw.SpinRow`, `Adw.StatusPage`, `Adw.ToastOverlay`.
- **Zero Custom-CSS Hijacking:** Never override core Libadwaita spacing, headerbar colors, or widget chrome with hacky custom CSS unless branding a dedicated canvas widget. Rely on standard Libadwaita style classes (`.suggested-action`, `.destructive-action`, `.card`, `.boxed-list`, `.flat`).

## 2. Build, Threading & Resource Management
- **Build System:** Use **Meson + Ninja** (or Cargo `gtk4-rs` / `relm4` / `meson` wrapper). Bundle icons, `.blp` compiled `.ui`, and CSS inside `GResource` (never load UI assets via fragile relative filesystem paths).
- **Main Loop Safety:** Never block the GLib main loop (`GMainContext`) with network or disk I/O. Offload work to `GTask` / `gio::spawn_blocking` / `tokio` bridge and marshal UI mutations back onto the main thread (`glib::idle_add_once` / `g_idle_add`).

## 3. Live Widget Tree & Screenshot QA
- Launch under an isolated compositor (`weston --backend=headless-backend.so` / `cage` / `xvfb-run -a` / `wbox-mcp`) and inspect the live widget tree, properties, and screenshots via **`alex-oleshkevich/gtk-mcp`** (and `88plug/screen-mcp` when visual verification is needed).
- Run with `G_DEBUG=fatal-criticals` in CI/tests so hidden `Gtk` / `GLib-GObject` assertion warnings fail loudly.
