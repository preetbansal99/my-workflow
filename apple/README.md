# Apple Multi-Device Workflow Kit (`apple/`)

A completely self-contained, modular Apple workflow kit supporting **iOS 27**, **iPadOS 27**, **macOS 27 (Golden Gate)**, **iPhone Duo (iOS 27.1 Foldable)**, **watchOS 27**, **CarPlay & CarPlay Ultra**, and a **Linux-to-iOS** build/signing bridge.

Tell any coding agent **"use apple + `<device>`"** (or combine multiple overlays like **"use apple + ios + duo + watch"**) and `apple-router` loads `apple/core/` alongside every requested device overlay and MCP configuration.

---

## Directory Map

```text
apple/
├── README.md                    # Directory map, usage examples & complete skill inventory
├── init-apple-project.sh        # One-command bootstrapper copying core + device overlays + MCP config
├── core/                        # Always-loaded shared foundation (155 skills)
│   ├── .antigravityignore       # Generalized ignores + DerivedData/, .build/, *.xcarchive, *.ipa, *.dSYM, .swiftpm/, Pods/
│   ├── PROJECT_BRAIN.template.md
│   └── .agents/
│       ├── AGENTS.md
│       ├── plugins/swarm/       # Physical copy of swarm plugin
│       ├── rules/
│       │   ├── apple-compatibility.md  # Xcode 27 / Swift 6.4 strict concurrency, iOS 17+ target, CompatibilityModifiers.swift
│       │   ├── graphify.md
│       │   ├── loop-mode.md
│       │   └── ponytail.md
│       └── skills/              # 155 core workflow, HIG, Swift/SwiftUI, Axiom, Security, Privacy & App Store Connect skills
├── ios/                         # iPhone OS 27 overlay (9 skills + mcp.template.json)
├── ipad/                        # iPadOS 27 overlay (6 skills + mcp.template.json)
├── macos/                       # macOS 27 Golden Gate overlay (13 skills + mcp.template.json)
├── duo/                         # iPhone Duo / iOS 27.1 Foldable overlay (21 skills + reference/ + mcp.template.json)
├── watch/                       # watchOS 27 overlay (4 skills + mcp.template.json)
├── carplay/                     # CarPlay & CarPlay Ultra overlay (7 skills + mcp.template.json)
└── linux-bridge/
    └── README.md                # Linux SwiftPM, signing, sideloading & remote macOS CI bridges
```

---

## Usage Examples

### 1. Bootstrap a Project in One Command
```bash
# iPhone-only app
./apple/init-apple-project.sh /path/to/MyApp ios

# Multi-device: iPhone + iPhone Duo foldable + Apple Watch
./apple/init-apple-project.sh /path/to/MyApp ios duo watch

# Universal Apple app (iPhone + iPad + Mac)
./apple/init-apple-project.sh /path/to/MyApp ios ipad macos
```

This physically copies `apple/core/.agents/`, `.antigravityignore`, `PROJECT_BRAIN.template.md` → `PROJECT_BRAIN.md`, overlays every requested `<device>/skills/` into `.agents/skills/`, and merges `<device>/mcp.template.json` into `.agents/mcp_config.json`.

### 2. Prompt Triggers in Chat
- `"use apple + ios"` — iPhone (OS 27, Liquid Glass, App Intents, Widgets, Live Activities)
- `"use apple + ios + duo"` — iPhone + iPhone Duo foldable (`ArrangementView`, `ReservedRegion`, dual-pane, hinge/scenes)
- `"use apple + ipad"` — iPadOS 27 (split-view, toolbars, state restoration, Stage Manager)
- `"use apple + macos"` — macOS 27 Golden Gate (AppKit/SwiftUI integrations, menu bar, settings UI, auto-update, SPM/Tuist)
- `"use apple + watch"` — watchOS 27 (`WatchConnectivity`, Digital Crown, WidgetKit complications, paired sim)
- `"use apple + carplay"` — CarPlay & CarPlay Ultra (media templates, ordering, cluster displays)
- `"use apple + ios + duo + watch"` — Combined multi-device workspace

### 3. Compatibility Standard (`apple/core/.agents/rules/apple-compatibility.md`)
- **Build SDK:** Xcode 27 / OS 27 SDK (`Swift 6.4` strict concurrency, `anyAppleOS` for shared OS 26+/27+ APIs).
- **Minimum Deployment Target:** `iOS 17.0` / `iPadOS 17.0` (`macOS 14.0+`, `watchOS 10.0+` when targeted).
- **Progressive Enhancement:** Centralize `#available(iOS 27, *)`, `#available(iOS 26, *)`, and `#available(iOS 18, *)` branches in `CompatibilityModifiers.swift` with clean iOS 17/18/Material fallbacks.
- **Runtime Adaptivity:** Never branch iPad or iPhone Duo at compile time — use `ArrangementView`, `ReservedRegion`, `horizontalSizeClass`, and `toolbarVerticalEdge`.

---

## Complete Skill Inventory

### `core/` (`155` skills in `apple/core/.agents/skills/`)
- **Apple Routing, Architecture & Swift/SwiftUI:** `apple-design` (123 HIG pages incl. `designing-for-iphone-duo.md`), `apple-motion-feel`, `apple-on-device-ai`, `apple-privacy-manifest`, `apple-router`, `authentication`, `axiom-audit-foundation-models`, `axiom-audit-iap`, `axiom-audit-swiftdata`, `axiom-health-check`, `axiom-performance`, `axiom-testing`, `building-native-ui`, `cloudkit`, `concurrency-auditor`, `ios-accessibility`, `ios-debugger-agent`, `ios-developer`, `ios-networking`, `liquid-glass`, `liquid-glass-motion`, `mobile-design`, `mobile-developer`, `mobile-security-coder`, `native-data-fetching`, `storekit`, `swift-architecture-skill`, `swift-codable`, `swift-concurrency`, `swift-concurrency-expert`, `swift-openapi-client-workflow`, `swift-security-expert`, `swift-testing-pro`, `swiftdata`, `swiftui-expert-skill` (SDK 27 + Liquid Glass), `swiftui-liquid-glass`, `swiftui-performance-audit`, `swiftui-ui-patterns`, `swiftui-view-refactor`.
- **App Store Connect (`asc-*`):** `asc-cli-usage`, `asc-release-flow`, `asc-signing-setup`, `asc-submission-health`, `asc-testflight-orchestration`, `asc-xcode-build`.
- **Apple HIG (`14` `hig-*` skills):** `hig-components-content`, `hig-components-controls`, `hig-components-dialogs`, `hig-components-layout`, `hig-components-menus`, `hig-components-search`, `hig-components-status`, `hig-components-system`, `hig-foundations`, `hig-inputs`, `hig-patterns`, `hig-platforms`, `hig-project-context`, `hig-technologies`.
- **Core Multi-Agent Workflow, Ponytail & Companion Skills (`95`):** `agent-manager`, `agent-orchestrator`, `analytics-product`, `api-design-principles`, `api-security-best-practices`, `architect-review`, `architecture-decision-records`, `audit-context-building`, `auth-implementation-patterns`, `auth-security`, `backend-architect`, `backend-security-coder`, `brain-reader`, `brand-guidelines`, `bug-hunter`, `code-reviewer`, `codebase-audit-pre-push`, `comprehensive-review-full-review`, `concise-planning`, `content-strategy`, `context-compression`, `context-fundamentals`, `database-agent`, `database-migrations-migration-observability`, `debugger`, `debugging-toolkit-smart-debug`, `design-agent`, `design-md`, `design-spells`, `dev-backend`, `dev-frontend`, `differential-review`, `dispatching-parallel-agents`, `e2e-testing-patterns`, `emil-design-eng`, `error-detective`, `error-diagnostics-smart-debug`, `error-handling-patterns`, `executing-plans`, `filesystem-context`, `final-auditor`, `find-bugs`, `frontend-design`, `frontend-security-coder`, `graphify`, `growth`, `growth-manager`, `incident-responder`, `lint-and-validate`, `multi-agent-patterns`, `openapi-spec-generation`, `orchestrator`, `planner`, `planning-with-files`, `ponytail`, `ponytail-audit`, `ponytail-debt`, `ponytail-gain`, `ponytail-help`, `ponytail-review`, `postgres-best-practices`, `production-code-audit`, `project-skill-audit`, `receiving-code-review`, `security-audit`, `security-auditor`, `senior-architect`, `senior-reviewer`, `seo-fundamentals`, `session-handoff`, `skill-writer`, `skip`, `sql-optimization-patterns`, `sql-pro`, `stitch-loop`, `subagent-driven-development`, `supabase`, `supabase-postgres-best-practices`, `system-monitor`, `systematic-debugging`, `task`, `tdd-orchestrator`, `test-automator`, `test-driven-development`, `test-writer`, `testing-patterns`, `ui-skills`, `ui-ux-pro-max`, `unit-testing-test-generate`, `usage-monitor`, `verification-before-completion`, `vibe-code-auditor`, `wcag-audit-patterns`, `workflow-orchestration-patterns`, `writing-plans`, `writing-skills`.

### `ios/` (`9` skills + `mcp.template.json`)
- **Skills:** `activitykit`, `app-intents`, `app-intents-27`, `apple-platforms-27`, `core-ai-27`, `foundation-models-27`, `ios-27-development`, `ios-simulator-skill`, `widgetkit`.
- **MCP:** `mobilebuildmcp` (`getsentry/MobileBuildMCP`), `xcode-mcpbridge` (`xcrun mcpbridge`), `axe` (`cameroncooke/axe`).

### `ipad/` (`6` skills + `mcp.template.json`)
- **Skills:** `ios-plan`, `ipados-27-development`, `state-restoration`, `swiftui-27-adoption`, `swiftui-layout`, `swiftui-toolbars`.
- **MCP:** `mobilebuildmcp`, `axe`, `auto-mobile` (`auto-mobile-oss/auto-mobile`).

### `macos/` (`13` skills + `mcp.template.json`)
- **Skills:** `auto-update`, `axiom-macos`, `bama`, `build`, `mac-design`, `macos-menubar-tuist-app`, `macos-patterns`, `macos-spm-app-packaging`, `new-mac-app`, `os-integrations`, `release`, `settings-ui`, `swift-apple-macos`.
- **MCP:** `xcode-mcpbridge`, `mobilebuildmcp`, `macos-ui-automation` (`mb-dev/macos-ui-automation-mcp`), `mac-mcp-server` (`ryota-murakami/mac-mcp-server`).

### `duo/` (`21` skills + `reference/` + `mcp.template.json`)
- **Skills:** `axiom-swiftui` (incl. `skills/iphone-duo.md`), `iphone-duo`, `iphone-duo-adaptive-layout`, `iphone-duo-camera`, `iphone-duo-camera-mirza`, `iphone-duo-capacitor`, `iphone-duo-design`, `iphone-duo-design-review`, `iphone-duo-development`, `iphone-duo-dual-pane-patterns`, `iphone-duo-flutter`, `iphone-duo-games`, `iphone-duo-hinge-and-scenes`, `iphone-duo-layout`, `iphone-duo-react-native`, `iphone-duo-readiness`, `iphone-duo-readiness-mirza`, `iphone-duo-scenes`, `iphone-duo-testing`, `iphone-duo-toolbars`, `iphone-duo-vertical-bars`.
- **Reference:** `apple/duo/reference/device-facts.md`, `api-index.md`, `sources.md`.
- **MCP & Tools:** `axe` (`cameroncooke/axe`), `ios-simulator-skill`, `app-store-connect-cli` (`asc`).

### `watch/` (`4` skills + `mcp.template.json`)
- **Skills:** `app-intents`, `axiom-watchos`, `watchos`, `widgetkit`.
- **MCP:** `auto-mobile` (18 watchOS tools), `simee` (paired iPhone↔Watch sim), `xcode-mcpbridge`.

### `carplay/` (`7` skills + `mcp.template.json`)
- **Skills:** `activitykit`, `axiom-integration`, `axiom-media`, `carplay`, `carplay-iosagent`, `carplay-ordering`, `widgetkit`.
- **MCP & Notes:** `auto-mobile` (experimental CarPlay sim) + Xcode 27 Device Hub CarPlay / CarPlay Ultra simulator notes.

### `linux-bridge/`
- [`linux-bridge/README.md`](linux-bridge/README.md) — Native Linux SwiftPM (`xtool`, `omarchy-apple-dev`, `rcodesign`, `zsign`, `pymobiledevice3`, `Sideloader`), cloud/remote bridges (`simulator-use`, `iphone-mcp`), and GitHub Actions macOS runners (`Q42/template-ios`, `Apple-Actions/*`).

---

## Upstream Notes
- All 26 upstream repositories resolved and copied cleanly (`0` skipped URLs).
- Where `hechen/iphone-duo-skills` and `mirzaaghazadeh/iphone-duo-skills` shared folder names (`iphone-duo-camera`, `iphone-duo-readiness`), both were kept by suffixing the second copy (`-mirza`). Similarly, `dpearson2699`'s `carplay` and `ios-agent`'s `carplay` are both preserved as `carplay` and `carplay-iosagent`.
- `CharlesWiltgen/Axiom` uses `axiom-audit-concurrency` as the full `SKILL.md` for `concurrency-auditor`, copied cleanly into `core/.agents/skills/concurrency-auditor/SKILL.md`.
