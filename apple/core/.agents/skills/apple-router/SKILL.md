---
name: apple-router
description: Routes multi-device Apple requests ("use apple + <device>" or combinations like "use apple + ios + duo + watch") to load apple/core/ alongside the requested device skill overlays and MCP configurations.
---

# Apple Multi-Device Workflow Router

Activate whenever the user says **"use apple + `<device>`"** or combines multiple Apple device overlays (e.g., `"use apple + ios + duo + watch"`).

## Supported Targets
- `core` (always loaded automatically)
- `ios` — iPhone (OS 27, App Intents, Widgets, Live Activities)
- `ipad` — iPadOS 27 (adaptive layouts, toolbars, state restoration, Stage Manager)
- `macos` — macOS 27 Golden Gate (menu bar, SPM/Tuist packaging, settings UI, auto-update)
- `duo` — iPhone Duo / iOS 27.1 Foldable (hinge, scenes, dual-pane, vertical toolbars, camera)
- `watch` — watchOS 27 (WatchConnectivity, Digital Crown, complications, WidgetKit)
- `carplay` — CarPlay & CarPlay Ultra (media, ordering, templates, widgets/live activities)

## Mandatory Routing Steps

1. **Always Load Shared Core (`apple/core/`):**
   - Rules: `apple/core/.agents/AGENTS.md`, `apple/core/.agents/rules/loop-mode.md`, `apple/core/.agents/rules/ponytail.md`, `apple/core/.agents/rules/graphify.md`, `apple/core/.agents/rules/apple-compatibility.md`
   - Skills: `apple/core/.agents/skills/*`
2. **Load Every Requested Device Overlay (`apple/<device>/`):**
   - For each device in `{ios, ipad, macos, duo, watch, carplay}` mentioned by the user:
     - Read and apply the skills under `apple/<device>/skills/` (and `apple/duo/reference/` when `duo` is active).
     - Inspect `apple/<device>/mcp.template.json` and merge its `mcpServers` entries into the target project's `.agents/mcp_config.json` (or verify they are configured in the IDE).
3. **Bootstrap New Target Projects When Needed:**
   - If the target project does not yet have `.agents/` configured for the requested Apple device combination, run (or guide the user to run):
     ```bash
     ./apple/init-apple-project.sh <target_project_dir> <device1> [device2 ...]
     ```
4. **Linux Environment Note:**
   - If running on Linux without Xcode, consult `apple/linux-bridge/README.md` (`xtool`, `rcodesign`, `pymobiledevice3`, `simulator-use`, GitHub Actions macOS runners).
