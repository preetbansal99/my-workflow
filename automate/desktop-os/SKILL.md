---
name: desktop-os-automation
description: VM-isolated desktop and OS automation following a strict 3-tier hierarchy (CLI/Shortcuts/MCP -> Accessibility/UIA/AT-SPI -> Vision), 1280x720 locked displays, Retina/1568px coordinate scaling, and HITL gates.
---

# Desktop & OS Automation Skill

Desktop GUI automation is fragile and high-privilege. Always exhaust deterministic OS APIs and accessibility trees before using vision-based mouse/keyboard control, and run all autonomous desktop agents inside an isolated VM.

## Strict 3-Tier Execution Hierarchy

Never use a higher-numbered tier when a lower tier can accomplish the task:

1. **Tier 1 — Native CLI, Deep Links & MCP (Preferred)**
   - Direct CLI binaries, `shortcuts run "<Name>"` (macOS), `raycast://` deep links, or dedicated app MCP servers.
   - Zero screen-coordinate dependency, deterministic exit codes, minimal token overhead.
2. **Tier 2 — OS Accessibility / UI Automation Trees**
   - **macOS:** `osascript` (JXA / AppleScript UI scripting) or **Hammerspoon2** (`hs.axuielement`).
   - **Windows:** `mediar-ai/terminator` (Windows UI Automation / UIA).
   - **Linux:** `agent-sh/computer-use-linux` (AT-SPI2 accessibility tree).
   - Target elements by role, label, and AX identifier—not raw pixels.
3. **Tier 3 — Vision-Based Computer Use (Last Resort)**
   - **Runtime:** `trycua/cua`, Claude `computer_toolset_20260801`, or **OmniParser** for UI grounding.
   - Only when native CLI and accessibility trees expose insufficient UI structure (e.g., custom OpenGL/Electron/RDP canvases).

## Mandatory VM Isolation & Display Contract

- **macOS Guests:** Run inside **Lume** VMs provisioned with **8 GB RAM / 50 GB disk** and **telemetry disabled**. Never execute autonomous GUI loops directly on the host desktop session.
- **Linux Guests:** Run inside **gVisor** or **QEMU/KVM** VM sandboxes with dedicated virtual display (`Xvfb`/Wayland headless).
- **Locked Display Resolution:** Lock VM display output to **`1280x720`** (16:9, 921,600 px) to prevent multi-monitor drift and keep screenshot scaling deterministic.
- **Coordinate Normalization:** Whenever working with higher-resolution or 2x Retina captures, normalize screenshots and map predicted coordinates back to logical/display space using `dpi_normalize.py`:
  `scale = min(1.0, 1568 / long_edge, math.sqrt(1_150_000 / total_pixels))`

## Safety & Verification Controls

- **Readback Before Enter/Submit:** After typing into a field or selecting a target, read back the field value / AX value (or inspect cropped screenshot) *before* pressing `Return` or clicking `Submit`.
- **HITL Gates for Irreversible Actions:** Pause and require explicit human approval before sending emails/messages, deleting files, executing financial transactions, granting OS permissions, or modifying system/security settings.
