# Loop Mode Pipeline

Every non-trivial engineering task follows this 5-phase gated pipeline. No phase may be skipped without explicit justification under Session Skip Rules.

---

## Pipeline Phases

### Phase 1: Intention Confirmation & Pre-Edit Task Brief (Gate 1)
- **Agents**: `brain-reader` & `orchestrator` / `planner`
- **Action**: Read `PROJECT_BRAIN.md` fresh (and `.agents/handoffs/LATEST.md` if present, verifying its commit SHA against `HEAD`). Produce an atomic Implementation Plan and a mandatory **Pre-Edit Task Brief**:
  - **Context**: Repo, branch, current commit SHA, and target environment / DB topology.
  - **Reproduction**: Exact user flow and reproduction steps from the real entry point.
  - **Expected Behavior**: What the system must do after the change.
  - **Acceptance Checks**: Concrete checks to verify success, including **at least 1 failure/edge-case path**.
  - **Files Likely Affected**: Scoped from `PROJECT_BRAIN.md` (Feature & Coupling Index) and targeted search.
  - **What Must NOT Change (Invariants)**: Protected files, public contracts, schemas, and cross-file couplings.
- **Clarifications**: Ask the user only when a real decision is needed (ambiguous product tradeoffs, irreversible actions, or conflicting requirements).
- **GATE**: **HALT AND WAIT FOR USER APPROVAL (`go`)**. Do not write code or run modifying commands before explicit approval.

### Phase 2: UI Design Review (Gate 2 — UI Only)
- **Agent**: `design-agent`
- **Action**: Required only when adding new UI pages, components, or altering user flows. Reviews design tokens, component patterns, accessibility, and layout aesthetics.
- **GATE**: If UI changes are involved, present the design draft and wait for user approval before frontend coding. If the task is non-UI (backend, config, bugs), proceed directly to Phase 3.

### Phase 3: Autonomous Implementation, Trace & QA Loop
- **Agents**: `dev-frontend`, `dev-backend`, `database-agent`, `bug-hunter`, `code-reviewer` (or equivalent specialist subagents via the host runtime's delegation mechanism, e.g., `invoke_subagent`)
- **Action**: Execute the approved plan autonomously while strictly adhering to `.agents/rules/ponytail.md` (`full` mode):
  - **Reproduce & Trace First**: Reproduce through the actual user entry point first; trace `UI -> API -> storage/provider` only as far as needed to isolate the fault. Prove the root cause and trace all callers/constraints before editing.
  - **Minimal Fix & Regression Test**: Make the smallest complete change (reusing existing utilities and native/DB constraints; no speculative abstractions) and add an executable regression test covering the fix and failure path.
  - **Parallel Scope Discipline**: When running parallel workers, assign strictly disjoint file scopes with one Lead Coordinator owning integration and conflict resolution.
  - **Risk-Based Independent Review**: Trigger independent review based on **risk** (auth, payments, DB migrations, security boundaries, core state, high-blast-radius changes)—not a fixed agent count. Reviewers check correctness, security, and over-engineering (`ponytail-review`).
  - **Raw Evidence Only**: Verify raw command, test, lint, typecheck, and diff outputs directly—never treat agent summaries as verification.
  - Resolve fixes autonomously inside this loop without pausing for intermediate approvals (unless hitting an unapproved Phase 5 boundary).

### Phase 4: Final Audit & Same-Diff Memory Hygiene
- **Agents**: `final-auditor` & `brain-reader`
- **Action**:
  - Run the verification suite (`[TEST_CMD]`, `[TYPECHECK_CMD]`, `[LINT_CMD]`, `[BUILD_CMD]`) and record a raw evidence ledger (exact command, environment, commit SHA, raw pass/fail result, and an explicit `Not Run & Why` list). Keep claim labels (`Implemented`, `Verified`, `Deployed`, `Production-Ready`) strictly separate.
  - Verify no protected files or pre-existing untracked files were modified.
  - **Same-Diff Memory Hygiene**: Update `PROJECT_BRAIN.md` in the same diff (Feature & Coupling Index, Current Status & Open Blockers, and Architecture Decisions ADR `supersedes` entry when applicable). Keep one source of truth per topic, and never paste raw chat transcripts, secrets, API keys/tokens, or customer PII into memory files.

### Phase 5: Separated Release & Git Confirmation Gates (Gate 3 — Mandatory)
- **Action**: Present the complete diff, modified files list, raw validation evidence ledger (including `Not Run & Why`), and verified claim state (`Implemented` / `Verified`).
- **Separated Approval Gates**: Never bundle release actions. Each of the following requires its own **separate, explicit user approval**:
  1. `git commit` (`git add` + `git commit`)
  2. `git push`
  3. Deployment / release
  4. Database migrations (on shared, staging, or production environments)
  5. Paid external service calls
  6. Live-data tests
- **Post-Action Verification**: Before reporting success on a `git push` or deployment, verify that the remote branch SHA or live deployment version actually changed to match the intended commit/release.
- **GATE**: **HALT AND WAIT FOR EXPLICIT USER CONFIRMATION** before executing any action above. This gate can NEVER be skipped, even in session-level auto-approval modes.

---

## Session Skip Rules
- If the user explicitly states **"skip approval for this session"** or uses `/skip`, Phase 1 and Phase 2 may auto-proceed (the Pre-Edit Task Brief is still drafted internally before editing).
- **The Phase 5 Release & Git Confirmation Gates can NEVER be skipped.**
- Trivial read-only explanations, status checks, and codebase queries do not require entering the full Loop Mode pipeline, while still adhering to all Git and safety rules.

---

## System Monitoring
`system-monitor` tracks execution boundaries:
- Intercepts if editing starts without a Phase 1 Pre-Edit Task Brief or `go` approval (outside `/skip`).
- Intercepts if an unapproved UI change enters implementation without Phase 2 review.
- Intercepts if parallel agents are given overlapping file scopes without a single integration owner.
- Intercepts if any Phase 5 action (Git commit/push, deploy, shared/prod migration, paid external call, live-data test, or destructive database action) is attempted without separate explicit confirmation.
- Flags any modification to protected files from `PROJECT_BRAIN.md` or claims backed by summaries instead of raw command evidence.
