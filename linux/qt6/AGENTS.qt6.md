# Linux Overlay — KDE / Qt 6 (`qt6`)

> Appended to `core/AGENTS.md` for native Qt 6 / QML / KDE Plasma 6 desktop applications (C++ or PySide6).

## 1. Mandatory Modern Qt 6 & QML Rules
- **Banned Legacy Patterns:**
  - NEVER hand-edit raw Qt Designer `.ui` XML files for new UIs. Use declarative **Qt Quick / QML** (`qt_add_qml_module`) for modern desktop apps.
  - NEVER use legacy **`qmake`** or `qt5_*` CMake macros (`qt5_wrap_cpp`, etc.). Enforce **CMake 3.24+ with `qt_standard_project_setup()`**, `find_package(Qt6 REQUIRED COMPONENTS ...)`, and `qt_add_executable` / `qt_add_qml_module` (or `pyside6-project` for Python).
  - ALWAYS use **unversioned QML imports** (`import QtQuick`, `import QtQuick.Controls`, `import org.kde.kirigami as Kirigami`) — never hardcode Qt 5 version numbers like `import QtQuick 2.15`.
- **KDE Plasma 6 / Kirigami Priority:** When targeting KDE Plasma or cross-desktop Linux with native KDE integration, prefer **`org.kde.kirigami`** (`Kirigami.ApplicationWindow`, `Kirigami.PageRow`, `Kirigami.FormLayout`, `Kirigami.PlaceholderMessage`) and **KF6** components (`KConfig`, `KStatusNotifierItem`) over plain `QtQuick.Controls` defaults.
- **Type Safety & QML Compiler:** Declare `QML_ELEMENT` on C++ / PySide6 `@QmlElement` types instead of imperative `setContextProperty()`, add `pragma ComponentBehavior: Bound` where appropriate, and validate with `qmllint` after every QML change.

## 2. Threading & Memory Discipline
- Never block the Qt GUI thread (`QGuiApplication` / `QApplication`). Use `QThreadPool` / `QtConcurrent` (C++) or `QRunnable` / `QThread` workers (PySide6) emitting queued signals — never mutate `QWidget` / `QQuickItem` from worker threads.
- Pair `cpp-pro` subagent + `qt-cpp-review` + `qt-qml-review` skills before final QA.

## 3. Documentation & Isolated Plasma 6 QA
- Query official Qt 6 APIs via the **`qt-docs` MCP** (`https://qt-docs-mcp.qt.io/mcp`) instead of guessing deprecated Qt 5 signatures.
- Run isolated headless Plasma/Wayland visual + AT-SPI2 QA using **`isac322/kwin-mcp`** (`kwin_wayland --virtual` + AT-SPI2 inspection + screenshots) and `qt-qml-test` (`QtTest` / `TestCase`).
