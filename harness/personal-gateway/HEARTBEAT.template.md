# HEARTBEAT — Autonomous Standing Orders & Wake Checklist

> Evaluated on scheduled heartbeat ticks by the Gateway Daemon. Keep deterministic triggers crisp and bounded.

## Standing Orders
- **Check Inbox / Unread Mentions:** Scan allowed Slack/Discord/Email/WhatsApp channels for `@mentions` or urgent requests; draft replies for approval unless pre-authorized.
- **CI & Production Health:** Inspect failed builds, Sentry/monitoring spikes, or expired SSL/API tokens; alert only on newly opened regressions.
- **Memory Consolidation:** Summarize completed session JSONL transcripts from today into `memory/daily/YYYY-MM-DD.md` and prune stale scratch files `> 7 days`.

## Execution Rules
1. Never fire outbound messages, payments, or destructive commands directly from a heartbeat tick unless listed under `auto_approved_actions` in `HAND.toml` and verified by `PreToolUse` hooks.
2. Quiet hours (`23:00–07:30` local): hold low-priority alerts for the morning briefing (`08:00`).
3. Log every heartbeat wake to `.harness/logs/heartbeat.jsonl` (`status`, `duration_ms`, `tokens_used`, `actions_taken`).
