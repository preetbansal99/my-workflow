---
trigger: always_on
description: Apple multi-device compatibility, Swift 6.4 strict concurrency, OS 27 progressive enhancement, and runtime adaptivity rules.
---

# Apple Platform Compatibility Rules (Always-On)

## 1. SDK & Deployment Targets
- **Build SDK:** Compile with **Xcode 27 / OS 27 SDK** under **Swift 6.4 strict concurrency** (`complete` checking, actor isolation, `Sendable` enforcement). Use `anyAppleOS` availability checks when sharing OS 26+/27+ code across Apple platforms.
- **Minimum Deployment Targets:**
  - **iOS / iPadOS:** `17.0` (apps stay downloadable on iOS 17, 18, 26, and 27)
  - **macOS:** `14.0`+ (when targeting Mac)
  - **watchOS:** `10.0`+ (when targeting Apple Watch)

## 2. Progressive Enhancement (`CompatibilityModifiers.swift`)
**Centralize every OS availability branch inside `CompatibilityModifiers.swift`** (never scatter inline `#available` checks across dozens of feature views):
- **`if #available(iOS 27, *)`** → OS 27 toolbars, reorder/swipe actions, Foundation Models Dynamic Profiles, and App Intents View Annotations, with clean iOS 17/18 fallbacks.
- **`if #available(iOS 26, *)`** → Liquid Glass (`.glassEffect`, `GlassEffectContainer`) and Foundation Models, with `.ultraThinMaterial` and non-AI graceful fallbacks.
- **`if #available(iOS 18, *)`** → Modern `Tab(...)` syntax, zoom navigation transitions, and `MeshGradient`, with `.tabItem`, standard push transitions, and `LinearGradient` fallbacks on iOS 17.

## 3. Runtime Adaptivity (Zero Compile-Time Device Branching)
- **Never branch iPad or iPhone Duo at compile time** (`#if` device/idiom checks or hardcoded screen widths).
- Drive layout from **runtime adaptivity**: `ArrangementView`, `ReservedRegion`, `horizontalSizeClass`, `verticalSizeClass`, and `toolbarVerticalEdge`.
- Design fluidly for iPhone single-pane, iPhone Duo folded/unfolded/hinge postures, iPad split-view/Stage Manager, and macOS resizable windows from one shared SwiftUI view tree.
