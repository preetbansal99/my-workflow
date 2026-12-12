# UI & Fluent 2 Design Specification (`UI-SPEC.md`)

> Visual, Fluent 2, windowing, and accessibility specification for `[PROJECT_NAME]`.

## 1. Visual & Fluent 2 Tokens
- **Theme Support:** Light, Dark, and High Contrast (system-synced via `ActualTheme` / OS listener)
- **Backdrop & Materials:** `[Mica | Mica Alt | Acrylic | Fluent 2 Surface Tokens]`
- **Typography & Spacing:** Segoe UI Variable / Fluent 2 ramp; 4px/8px grid.

## 2. Windowing & Shell Architecture
- **Main Window:** Minimum size, titlebar integration, custom chrome hit-testing.
- **Secondary Surfaces:** System tray / notification area, dialogs, settings page, keyboard shortcuts.

## 3. Screen & State Matrix
Every screen must specify:
- **Loading State:** `[Skeleton / ProgressRing]`
- **Empty State:** `[Actionable CTA]`
- **Error State:** `[Inline InfoBar + Retry]`
- **Accessibility:** Keyboard navigation (`Tab` order), AutomationId / ARIA labels, 4.5:1 contrast.
