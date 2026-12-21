@AGENTS.md

## Claude Code Notes
- Execute verification commands directly and cite raw output, exit code, and `HEAD` SHA — never claim passing checks from memory or subagent summaries.
- Enforce Pre-Edit Task Brief and separated user confirmation gates before `git commit`, `git push`, deploys, migrations, paid APIs, or live-data actions.
- Keep context lean: prefer `PROJECT_BRAIN.md`, `rg`, and native LSP over preloading docs; consult `.agents/rules/graphify.md` before any graph lookup.
