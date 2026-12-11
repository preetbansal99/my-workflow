---
name: browser
description: Operate a live webview browser via the browser subagent to navigate, click, fill forms, visually inspect rendered UIs, and verify local dev servers.
---

# /browser — Live Webview & UI Verification

Portable reference for browser subagent workflows.

> **Note:** In Antigravity IDE, `/browser` is an IDE-native runtime command backed by the `browser` subagent. Keep this in `commands-library/browser/` as a portable reference (do not copy into `.agents/skills/` inside Antigravity IDE).

---

## Execution Rules

1. **Delegate Live Web UI Work Directly:** Use `invoke_subagent` with `TypeName="browser"` (and `Model="flash"` unless another model is requested) rather than probing rendered pages via `curl` or headless scripts.
2. **Local Servers:** Start the local server first if needed, then immediately hand the `localhost:PORT` URL and clear completion criteria to the `browser` subagent.
3. **Staging Files:** Stage reference screenshots/files under `<Artifact Directory>/browser_sandbox/references/<filename>` and upload files under `<Artifact Directory>/browser_sandbox/uploads/<filename>`.
4. **Auth, Payment, & Bot Gates:** Never bypass CAPTCHAs, logins, or payment gates—pause and let the user complete them in the browser pane, then resume the same subagent via `send_message`.
5. **Verify Claims:** Cross-check visited origins and screenshots against host-reported facts before presenting results.
