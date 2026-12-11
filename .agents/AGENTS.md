# Workspace Rules — [PROJECT_NAME] (Antigravity IDE)

> Replace bracketed placeholders (e.g., `[PROJECT_NAME]`, `[TEST_CMD]`) for your target project, or leave them as defaults if defined in `PROJECT_BRAIN.md`.

## 1. Loop Mode Pipeline
- **Enforcement**: For every non-trivial engineering task (new features, bug fixes, schema changes, or refactors), execute the Loop Mode Pipeline defined in `.agents/rules/loop-mode.md`.
- **Intention Gate**: Start non-trivial tasks by adopting the **Brain Reader** persona (`.agents/skills/brain-reader/SKILL.md`) to read `PROJECT_BRAIN.md` fresh and generate the Task Briefing and Implementation Plan. You must **HALT AND WAIT** for explicit user approval (`go`) before writing code or making modifications.
- **Read-Only Exception**: Trivial read-only questions, architecture explanations, and status checks do not require entering the full multi-agent pipeline, but still adhere to all Git and safety rules.

## 2. Antigravity Subagent Delegation
- When running multi-agent tasks, use Antigravity's native `invoke_subagent` tool.
- Pass clear task briefings, file scopes, and constraints to each child subagent.
- Verify child subagent outputs directly through file inspection, diffs, and test runs rather than assuming reports are verified.

## 3. Database and Remote Safety
- Follow the database topology defined in `PROJECT_BRAIN.md` (remote-only vs. local dev database `[DATABASE]`). Never start a local DB or run local migrations if the project is configured as remote-only.
- Apply schema changes strictly via tracked migration files (`[MIGRATIONS_DIR]`) using verified project workflows or database MCP tools—never edit already-applied migrations.
- Destructive database actions (`DROP`, `TRUNCATE`, `DELETE` without `WHERE`, constraint drops) require explicit double confirmation.

## 4. Quality and Git Gates
- Run verification checks with real tool output before marking any task complete (`[TEST_CMD]`, `[TYPECHECK_CMD]`, `[LINT_CMD]`, `[BUILD_CMD]`).
- Never run `git add`, `git commit`, or `git push` without showing the diff/status and receiving explicit user confirmation.
- **Preserve Untracked & Protected Files**: Do not modify, stage, or delete pre-existing untracked files or protected files/tables listed in the Task Briefing / `PROJECT_BRAIN.md` without explicit user approval.

## 5. Ponytail Always-On Rule (`.agents/rules/ponytail.md`)
- **`ponytail` (`full` mode)** is permanently active for every engineering task, Loop Mode iteration, and subagent (`ponytail`, `ponytail-review`, `ponytail-audit`, `ponytail-debt`).
- Trace all callers (`grep`) and schema/constraint boundaries *before* editing, apply the YAGNI → reuse → stdlib → native → minimal diff ladder, and never simplify away security, input validation, or data-integrity error handling.
