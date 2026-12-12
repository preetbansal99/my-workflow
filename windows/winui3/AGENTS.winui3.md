# Stack Overlay — Native Windows 11 App (`WinUI 3 + Windows App SDK + .NET 10`)

## 1. Target Framework & Build Rules
- **Target Framework:** `<TargetFramework>net10.0-windows10.0.22621.0</TargetFramework>` (or newer Windows 11 SDK target when required).
- **Ban `AnyCPU`:** Always target explicit architectures (`<Platforms>x64;ARM64</Platforms>` / `<RuntimeIdentifiers>win-x64;win-arm64</RuntimeIdentifiers>`). Never ship `AnyCPU` for WinUI 3 / Windows App SDK apps.
- **Launch with `winapp run`:** Always launch and test unpackaged/packaged WinUI 3 builds via **`winapp run`** (from `microsoft/winappCli`) instead of executing the raw `.exe` directly, so Windows App SDK runtime identity and dependencies resolve properly.

## 2. Hard Namespace & XAML Bans
- **Ban legacy UWP/WPF namespaces:** Never use `Windows.UI.Xaml.*` (UWP), `System.Windows.*` (WPF), or `Windows.UI.Core.CoreDispatcher`.
  - Always use `Microsoft.UI.Xaml.*`, `Microsoft.UI.Dispatching.DispatcherQueue`, and `Microsoft.Windows.AppLifecycle`.
- **Native AOT Compatibility:** Always use **`{x:Bind}`** (compiled bindings with `x:DataType` / explicit property paths) instead of reflection-based `{Binding}` wherever Native AOT trimming/compilation is enabled.
- **Dialogs:** Always set `dialog.XamlRoot = this.Content.XamlRoot` (or the active window/element `XamlRoot`) before calling `await contentDialog.ShowAsync()`.

## 3. Verification & Live UI Tooling
- **Build & Unit Tests:** `dotnet build -p:Platform=x64`, `dotnet test` (xUnit/MSTest via `csharp-xunit` / `csharp-mstest`).
- **Live Visual Tree & UIA Verification:** Pair with **`trrahul/XamlMcp`** (XAML visual tree & property inspection) and **`shanselman/FlaUI-MCP`** (Windows UIA3 automation) configured in `mcp.winui3.json`, alongside `winui-ui-testing` and `winui-devtools`.
