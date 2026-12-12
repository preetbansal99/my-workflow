# Hermes Hard Rules & Guardrails

1. **Fixed Prompt Budget (`<10k` Tokens)**
   - Default 31 enabled tools consume ~30.6k tokens per turn before user input.
   - Disable unused toolsets and verify `hermes prompt-size` stays under `10,000` fixed tokens.

2. **Deterministic Pre-Collection (`--script` + `[SILENT]`)**
   - Scheduled jobs must run a Python `--script` pre-collector first.
   - Emit `[SILENT]` when no threshold or change triggers so the LLM is never invoked on idle ticks.
   - Support `--dry-run` in every pre-collector script so operators can test without mutating state.

3. **Cron Safety & Bounded Execution**
   - Always pass `--failure-deliver local` so execution errors stay in local logs/notifications rather than leaking to external channels.
   - Set `cron.catch_up_missed: false` to prevent thundering-herd catch-up bursts after downtime.
   - Always set `agent.max_turns` (e.g., `8`–`12`). `HERMES_CRON_TIMEOUT` tracks **inactivity only**—a chatty loop resets the timer and can run indefinitely without `agent.max_turns`.

4. **Strict Profile Isolation (`profile_routes`)**
   - Use one host multiplexer with explicit `profile_routes` per user/channel.
   - **Never share `MEMORY.md`**, session stores, or tool credentials across users.

5. **Network & Host Security**
   - Bind service and proxy ports exclusively to `127.0.0.1` (`8642` for Hermes, `9119` for `iron-proxy`). Never bind `0.0.0.0`.
   - Persist state under `/opt/data` with restricted host permissions.
   - Run `hermes security audit` before go-live and after config edits.
   - Enforce outbound allowlists via `hermes egress` (`iron-proxy`).
   - Keep `hermes pause` documented in runbooks as the one-command emergency stop.
