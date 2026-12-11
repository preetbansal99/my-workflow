# Loop Mode Pipeline (Antigravity IDE)

Every non-trivial engineering task follows this exact pipeline. No phase may be skipped without explicit justification.

---

## Pipeline Phases

### Phase 1: Intention Confirmation & Task Briefing (Gate 1)
- **Agents**: `brain-reader` & `orchestrator` / `planner`
- **Action**: Read `PROJECT_BRAIN.md` fresh. Generate the distilled Task Briefing and atomic Implementation Plan.
- **GATE**: **HALT AND WAIT FOR USER APPROVAL (`go`)**. Do not write code or run modifying commands before explicit approval.

### Phase 2: UI Design Review (Gate 2 — UI Only)
- **Agent**: `design-agent`
- **Action**: Required only when adding new UI pages, components, or altering user flows. Reviews design tokens, component patterns, accessibility, and layout aesthetics.
- **GATE**: If UI changes are involved, present the design draft and wait for user approval before frontend coding. If the task is non-UI (backend, config, bugs), proceed directly to Phase 3.

### Phase 3: Autonomous Implementation & QA Loop
- **Agents**: `dev-frontend`, `dev-backend`, `database-agent`, `bug-hunter`, `code-reviewer`
- **Action**: Execute the approved plan autonomously using Antigravity subagents (`invoke_subagent`) while strictly adhering to **`.agents/rules/ponytail.md`** (`full` mode):
  - Trace all callers and schema/type constraints before writing edits.
  - Developers implement the minimal root-cause diff (reusing existing repo utilities and native/DB constraints; no speculative abstractions).
  - QA specialists run tests, linters, and type-checks.
  - Reviewers evaluate diffs for correctness, security, and over-engineering (`ponytail-review`).
  - Fixes are resolved autonomously inside this loop.
- *Note: Do not pause for intermediate approvals inside Phase 3.*

### Phase 4: Final Audit & Brain Update
- **Agents**: `final-auditor` & `brain-reader`
- **Action**:
  - Run full verification suite (`./gradlew testDebugUnitTest`, `./gradlew lintDebug`, `./gradlew assembleDebug`).
  - Verify that no protected files or pre-existing untracked files were modified.
  - Update `PROJECT_BRAIN.md` to reflect completed architectural changes.

### Phase 5: Git Confirmation Gate (Gate 3 — Mandatory)
- **Action**: Present the complete diff, modified files list, and test validation evidence to the user.
- **GATE**: **HALT AND WAIT FOR EXPLICIT USER CONFIRMATION** before executing `git add`, `git commit`, or `git push`. This gate can NEVER be skipped, even in session-level auto-approval modes.

---

## Session Skip Rules
- If the user explicitly states **"skip approval for this session"** or uses `/skip`, Phase 1 and Phase 2 may auto-proceed.
- **The Phase 5 Git Confirmation Gate can NEVER be skipped.**
- Trivial read-only explanations, status checks, and codebase queries do not require entering the full Loop Mode pipeline.

---

## System Monitoring
`system-monitor` tracks execution boundaries:
- Intercepts if an unapproved UI change enters implementation without Phase 2 review.
- Intercepts if a Git commit or destructive database action is attempted without explicit confirmation.
- Flags any modification to protected files from `PROJECT_BRAIN.md`.
