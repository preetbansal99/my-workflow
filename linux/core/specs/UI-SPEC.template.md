# UI-SPEC — Linux Desktop HIG & Interface Specification

> Approved visual, interaction, and Freedesktop/HIG compliance specification before writing UI code.

## 1. Design System & Platform Compliance
- **HIG Baseline:** GNOME HIG (`Adw.*` / Blueprint) | KDE HIG (`Kirigami.*` / Breeze) | Custom Native / Fluent / Web tokens
- **WCAG 2.2 AA Floor:** Contrast ratios, keyboard tab order, visible `:focus` rings, AT-SPI2 accessibility labels, `prefers-reduced-motion` / reduced-animation toggle

## 2. Windowing, Chrome & Responsiveness
- **Titlebar / CSD / SSD Policy:** HeaderBar vs Server-Side Decorations (KDE Plasma / tiling WMs)
- **Adaptive Breakpoints:** Narrow (< 600px / mobile-like pane), Medium, Wide multi-pane (`Adw.Breakpoint` / `Kirigami.PageRow`)
- **Dark / Light Theme:** Follow `org.freedesktop.portal.Settings` `color-scheme` preference live (`Adw.StyleManager` / `Qt.styleHints`)

## 3. Screens & States Matrix
For every primary window/dialog:
- **Loading State:** `<skeleton / spinner / progress>`
- **Empty State:** `<Adw.StatusPage / Kirigami.PlaceholderMessage / actionable CTA>`
- **Error State:** `<inline banner / toast + retry, zero silent failures>`
- **Offline / Degraded Portal State:** `<fallback when portal or daemon unavailable>`

## 4. Shortcuts & Tray Behavior
- **In-App Shortcuts:** Standard `Ctrl+Q`, `Ctrl+W`, `Ctrl+,` (Preferences), `F1` / Help overlay
- **Wayland Global Shortcuts:** Must register via `org.freedesktop.portal.GlobalShortcuts` (never XGrabKey)
- **Close-to-Tray vs Quit:** Document exact Plasma/GNOME tray behavior and reopen flow
