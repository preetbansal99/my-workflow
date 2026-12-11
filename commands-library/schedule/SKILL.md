---
name: schedule
description: Schedule a recurring cron job or one-shot delayed timer via the IDE scheduler, with jitter, daemon, and task cancellation controls.
---

# /schedule — Cron & Timer Orchestration

Portable reference for scheduling recurring jobs and one-shot timers.

> **Note:** In Antigravity IDE, `/schedule` is an IDE-native runtime command backed by the `schedule` and `manage_task` tools (see also `commands-library/automation/SKILL.md`). Keep this in `commands-library/schedule/` as a portable reference (do not copy into `.agents/skills/` inside Antigravity IDE).

---

## Parameters & Rules

1. **Choose Schedule Mode:**
   - **Recurring (`CronExpression`):** Standard 5-field cron (e.g., `'0 9 * * 1-5'`). Set `IsDaemon: true` only for standing background jobs that outlive the current task; leave `ExactTiming: false` unless exact wall-clock firing is explicitly required.
   - **One-Shot (`DurationSeconds`):** Mutually exclusive with `CronExpression`. Optionally set `TimerCondition` (`'never'`, `'any'`, or a sender ID) to wake early on a message.
2. **Prompt Quality:** Make `Prompt` self-contained—include exact workspace paths, read-only/safety boundaries, and desired output format.
3. **Lifecycle Cleanup:** List, inspect, or cancel active schedules via `manage_task` (`list`, `status`, `kill`)—never use shell `sleep` loops as timers.
