---
name: insecure-defaults
description: "Audit a file, directory, or codebase for insecure default configuration: fallback secrets, default credentials, fail-open switches, weak crypto, permissive access, and debug leakage."
---

# Insecure Defaults Audit (Trail of Bits Plugin Wrapper)

> Packaged from `trailofbits/skills` (`plugins/insecure-defaults/`). Consult the bundled corpus under `references/` and `commands/audit.md` when performing security audits on Linux desktop codebases, IPC/D-Bus handlers, systemd/Polkit helpers, or packaging configs.

## Usage
1. Inspect `references/` in this skill directory for language- and category-specific insecure-default checklists.
2. Sweep target codebases for:
   - Fallback secrets or hardcoded credentials (`|| "dev-secret"`, default API keys, debug tokens)
   - Fail-open security switches (`auth_admin` bypassing on error, `verify = false`, empty ACL allowlists)
   - Weak crypto or unauthenticated local IPC sockets (`0777` Unix sockets, plaintext HTTP/WS localhost bridges without tokens)
   - Debug/developer escape hatches left active in release builds
3. Trace every candidate finding to the actual security boundary before reporting. See `commands/audit.md` and `workflows/audit.js` for the automated sweep workflow.
