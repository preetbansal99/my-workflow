# Stack Overlay — Cross-Platform .NET / WPF (`Avalonia 11.3/12 + WPF + Velopack`)

## 1. XAML & Binding Rules
- **Enforce Compiled Bindings (`x:DataType`):** Every `Window`, `UserControl`, and `DataTemplate` must declare `x:DataType="..."` and compile with `AvaloniaUseCompiledBindingsByDefault=true` (zero reflection bindings unless explicitly justified for dynamic items).
- **Theme Parity:** Support `FluentTheme` with automatic **Light** and **Dark** theme variants (`RequestedThemeVariant="Default"`), avoiding hardcoded hex colors in XAML — bind to `DynamicResource` / theme brushes.
- **Threading:** Marshal UI updates cleanly via `Dispatcher.UIThread` (never mutate `ObservableCollection` or visual state off the UI thread).

## 2. Packaging, Updates & Verification
- **Delta Auto-Updates:** Use **Velopack (`vpk`)** for installer & silent/delta auto-updates (`vpk pack`, `UpdateManager`), or MSIX when targeting Windows Store / managed enterprise deployment.
- **Build & Test:** `dotnet build`, `dotnet test`.
- **Live Visual Tree Verification:** Verify live XAML trees and UI automation natively on Windows using **`trrahul/XamlMcp`**, **`faze79/WPFVisualTreeMcp`** (for WPF / hybrid migration targets), and **`DilettoLabs.AvaloniaUI.MCP`** (configured in `mcp.avalonia.json`).
