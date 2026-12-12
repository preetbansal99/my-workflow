# Desktop & OS Automation Rules

1. **Strict 3-Tier Precedence:**
   - Tier 1: CLI / `shortcuts run` / `raycast://` / MCP first.
   - Tier 2: macOS `osascript` / Hammerspoon2, Windows `mediar-ai/terminator` (UIA), Linux `agent-sh/computer-use-linux` (AT-SPI) second.
   - Tier 3: Vision via `trycua/cua`, Claude `computer_toolset_20260801`, or OmniParser strictly last.
2. **Mandatory VM Isolation:** Never run autonomous GUI agents on your primary host OS session. Use Lume (`8 GB` RAM, `50 GB` disk, telemetry disabled) for macOS, or gVisor/QEMU for Linux.
3. **Locked Display Geometry:** Keep the guest display locked at `1280x720` during automation runs.
4. **Coordinate Normalization:** Normalize screenshots with `dpi_normalize.py` (`scale = min(1.0, 1568 / long_edge, math.sqrt(1_150_000 / total_pixels))`) and account for `2x` Retina backing scale factors before dispatching clicks.
5. **Readback Before Submit:** Always verify typed text or focused control state via AX readback or visual confirmation before sending `Enter` or clicking `Submit`.
6. **Human-in-the-Loop (HITL) Gate:** Any irreversible action (delete, send, purchase, sudo/TCC permission grant, credential entry) must halt for explicit human confirmation.
7. **Bounded Step Budgets:** Enforce a hard max-step cap and wall-clock timeout on every Tier 3 vision loop; abort and escalate on repeated no-op screenshots.
