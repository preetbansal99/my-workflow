# Personal & Headless Agents Rules

1. **OS Scheduler Outside, Agent Inside:** Trigger agents via `systemd` timers, `launchd`, or `cron`. Never keep an LLM loop sleeping/polling in memory.
2. **No `--resume` / `--continue` in Cron:** Every scheduled run must be stateless with freshly retrieved, bounded state to prevent quadratic token growth.
3. **Two-Layer Execution Budget:** Every agent invocation MUST set both an agent turn/step cap (`--max-turns`) and an OS `timeout` (plus `RuntimeMaxSec=` in `systemd`).
4. **`HEARTBEAT_OK` Short-Circuit:** Perform cheap deterministic shell/API checks before invoking an LLM; exit immediately with `HEARTBEAT_OK` when there is no actionable delta.
5. **Deterministic `PreToolUse` Hooks:** Enforce file-scope limits, secret redaction, and destructive-command blocks in deterministic per-tool hooks—not in system prompts alone.
6. **Sandbox with `srt` or Containers:** Execute untrusted/autonomous runs inside `anthropics/sandbox-runtime` (`srt`) or isolated containers with minimal filesystem and network permissions.
7. **Dedicated Non-Browsing Host:** Never expose agent control/WebSocket ports on a machine used for general web browsing (mitigates localhost WebSocket hijacks like OpenClaw **CVE-2026-25253**). Bind local APIs strictly to authenticated sockets or isolated loopback on a dedicated host/VM.
8. **Single-Instance Lock:** Guard scheduled scripts with `flock` (or `systemd` unit serialization) so slow runs never overlap.
