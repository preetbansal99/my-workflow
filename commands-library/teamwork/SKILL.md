---
name: teamwork
description: Full multi-agent /teamwork execution protocol — Sentinel, Orchestrator, parallel Explorers, non-overlapping Workers, Senior Reviewers, Adversarial Challengers, Forensic Integrity Auditor, Remediation Loop, and Victory Auditor with persistent per-agent state files.
---

# /teamwork — Full Multi-Agent Execution & Verification Protocol

Portable, stack-agnostic definition capturing the full workflow executed after `/teamwork` is invoked: **Sentinel → Orchestrator → Explorers → Workers → Reviewers + Adversarial Challengers + Forensic Integrity Auditor → Remediation Loop → Victory Auditor**.

> **Note for Antigravity IDE users:** `/teamwork` is built into Antigravity IDE natively. Keep this in `commands-library/teamwork/` as a portable blueprint (do not copy into `.agents/skills/teamwork/` unless you intentionally want to override Antigravity's native `/teamwork` or are running in another agent tool).

---

## Architecture & Role Hierarchy

```text
User Request
   ↓
[1] Sentinel (.agents/teamwork/sentinel/)
   │  • Records ORIGINAL_REQUEST.md verbatim
   │  • Locks constraints (PROJECT_BRAIN.md, DB/Git gates)
   │  • Dispatches Orchestrator; relays only (no unilateral tech decisions)
   ↓
[2] Orchestrator (.agents/teamwork/orchestrator/)
   │  • Maintains plan.md, DISPATCH.md, progress.md, GATE_STATUS.md
   │  • Coordinates Phases 1–3 and remediation rounds
   ↓
   ├─ Phase 1: Parallel Explorers (explorer_<area>/) — read-only survey of files, callers, tests
   ├─ Phase 2: Milestone Workers (worker_<milestone>/) — non-overlapping code/test edits + Ponytail rules
   ├─ Phase 3: 3-Way Quality Gate (all must PASS)
   │     ├─ Senior Reviewers (reviewer_*) — code quality, types, contracts, boundaries [APPROVE | REQUEST_CHANGES]
   │     ├─ Adversarial Challengers (challenger_*) — actively probe edge cases, regressions, bypasses [APPROVE | REQUEST_CHANGES]
   │     └─ Forensic Integrity Auditor (auditor_*) — anti-cheating/facade check + independent build/test run [CLEAN | INTEGRITY VIOLATION]
   │
   │  (If ANY verdict != APPROVE/CLEAN -> Gate FAIL -> Remediation Round _remediation_r2 -> re-gate)
   ↓
[3] Victory Auditor (.agents/teamwork/victory_auditor/)
   │  • Independently verifies Orchestrator completion claim against ORIGINAL_REQUEST.md + real command outputs
   │  • Verdict: VICTORY CONFIRMED | REJECTED
   ↓
[4] Sentinel Final Report + Mandatory Git Confirmation Gate
```

---

## Runtime Workspace Structure (`.agents/teamwork/`)

All state files live under `.agents/teamwork/` (gitignored via `.gitignore`):

```text
.agents/teamwork/
├── ORIGINAL_REQUEST.md          # Verbatim user request (immutable source of truth)
├── sentinel/
│   ├── BRIEFING.md              # Identity, constraints, victory status, artifact index
│   └── handoff.md               # Final relay report to the user
├── orchestrator/
│   ├── BRIEFING.md              # Mission, constraints, active milestones
│   ├── DISPATCH.md              # Timestamped dispatch log
│   ├── plan.md                  # Phased milestones (Survey -> Build -> Review/Challenge -> Handoff)
│   ├── progress.md              # Live checklist, team roster, iteration count, heartbeats
│   ├── GATE_STATUS.md           # Per-agent verdicts + binary Gate Result (PASS / FAIL)
│   └── handoff.md               # Synthesized completion report for Sentinel & Victory Auditor
└── <agent_dir>/                 # e.g., explorer_auth/, worker_m1/, reviewer_1/, challenger_1/, auditor_1/, victory_auditor/
    ├── BRIEFING.md              # Agent working memory & identity
    ├── DISPATCH.md              # Scoped objective, mandatory inputs, output/verdict contract
    ├── progress.md              # Agent heartbeat & checklist
    └── handoff.md               # Findings, diff summary, test evidence, explicit verdict
```

---

## Phase-by-Phase Execution Protocol

### Phase 0: Sentinel Initialization
1. Save the user's request verbatim to `.agents/teamwork/ORIGINAL_REQUEST.md`.
2. Initialize `.agents/teamwork/sentinel/BRIEFING.md` with project constraints (e.g., `PROJECT_BRAIN.md` invariants, DB migration rules, protected files, verification commands `[TYPECHECK_CMD]`, `[LINT_CMD]`, `[TEST_CMD]`, `[BUILD_CMD]`).
3. Dispatch the **Orchestrator** via `invoke_subagent`. Sentinel makes **no technical decisions**—it routes, enforces gates, and escalates genuine blockers.

### Phase 1: Survey & Exploration (`explorer_*`)
1. Orchestrator writes `orchestrator/plan.md` and spawns **read-only Explorers** in parallel (one per subsystem/surface: e.g., permissions/auth, UI/routes, API endpoints, test infra).
2. Each Explorer writes its map of exact file paths, callers, schema/type dependencies, and test gaps to `<explorer>/handoff.md`.
3. No code is edited until survey handoffs confirm exact file ownership boundaries.

### Phase 2: Milestone Implementation (`worker_*`)
1. Orchestrator assigns non-overlapping file scopes across milestones (`M1..Mn`) to **Workers**. Two workers never edit the same file concurrently.
2. Each Worker must:
   - Read `ORIGINAL_REQUEST.md` and assigned `DISPATCH.md`.
   - Follow `.agents/rules/ponytail.md` (`full` mode): trace callers, reuse existing utilities, minimal root-cause diff, no stripped security/validation.
   - Run relevant local checks (`[TYPECHECK_CMD]`, `[LINT_CMD]`, `[TEST_CMD]`) and record real command output in `<worker>/handoff.md`.

### Phase 3: Three-Pronged Quality Gate & Remediation Loop
Orchestrator spawns **independent** verification agents in parallel (they must not rubber-stamp worker claims):

1. **Senior Reviewers (`reviewer_*`):**
   - Check code quality, type safety, interface/contract conformance, and file-boundary isolation.
   - Verdict: `APPROVE` or `REQUEST_CHANGES`.
2. **Adversarial Challengers (`challenger_*`):**
   - Actively try to break the implementation: edge cases, empty/null states, auth/permission bypasses, race conditions, SSR/hydration/routing regressions, and failure paths.
   - Verdict: `APPROVE` or `REQUEST_CHANGES`.
3. **Forensic Integrity Auditor (`auditor_*`):**
   - **Anti-cheating & anti-facade check:** Inspect all modified files to confirm there are NO hardcoded test results, dummy mocks bypassing real logic, commented-out assertions, or deceptive shortcuts.
   - Independently execute `[TYPECHECK_CMD]`, `[LINT_CMD]`, `[TEST_CMD]`, `[BUILD_CMD]`.
   - Verdict: `CLEAN` or `INTEGRITY VIOLATION` (with exact file/line evidence).

**Gate Evaluation (`orchestrator/GATE_STATUS.md`):**
- **PASS** only if **every** reviewer/challenger returned `APPROVE` and **every** auditor returned `CLEAN`.
- **FAIL** if any agent returned `REQUEST_CHANGES` or `INTEGRITY VIOLATION`:
  - Orchestrator opens a remediation round (e.g., `explorer_remediation_r2` → `worker_remediation_r2` → `reviewer_remediation_r2` → `auditor_remediation_r2`) and re-evaluates `GATE_STATUS.md` until **PASS**.

### Phase 4: Victory Audit (`victory_auditor`) & Git Confirmation Gate
1. Once `GATE_STATUS.md` is `PASS`, Orchestrator writes `orchestrator/handoff.md` and notifies **Sentinel**.
2. Sentinel **MUST** trigger an independent **Victory Auditor** (`victory_auditor/`) before reporting completion to the user.
3. Victory Auditor cross-checks `ORIGINAL_REQUEST.md`, `orchestrator/handoff.md`, `GATE_STATUS.md`, modified files, and observed command outputs, returning **`VICTORY CONFIRMED`** or **`REJECTED`**.
4. Once `VICTORY CONFIRMED`, Sentinel cleans up temporary crons/subagents (`manage_task(action="kill")` / `manage_subagents(action="kill_all")`), writes `sentinel/handoff.md`, reports completion to the user, and presents the **mandatory Git Confirmation Gate** (explicit user confirmation required before `git add`, `git commit`, or `git push`).

---

## Standard File Templates

### `DISPATCH.md` (Per-Agent Assignment)
```markdown
## <ISO-TIMESTAMP>
You are <Agent Name> (<Role>).

## Identity & Workspace
- Archetype: <teamwork_explorer | teamwork_worker | teamwork_reviewer | victory_auditor>
- Working directory: .agents/teamwork/<agent_dir>/
- Write your final report to: .agents/teamwork/<agent_dir>/handoff.md
- Maintain your heartbeat in: .agents/teamwork/<agent_dir>/progress.md

## Mandatory Input
- Read .agents/teamwork/ORIGINAL_REQUEST.md
- Read PROJECT_BRAIN.md (or distilled briefing)

## Scope & Objective
1. [Atomic deliverable / audit scope]
2. [Files owned / read-only boundary]

Conclude handoff.md with an explicit verdict: <DONE | APPROVE / REQUEST_CHANGES | CLEAN / INTEGRITY VIOLATION | VICTORY CONFIRMED / REJECTED>.
```

### `GATE_STATUS.md` (Orchestrator Gate Ledger)
```markdown
# Gate Status

## Gate — Iteration <N>
| Agent | Role | Type | Verdict | Source |
|-------|------|------|---------|--------|
| worker_m1 | <Worker Role> | worker | DONE | worker_m1/handoff.md |
| reviewer_1 | <Reviewer Role> | reviewer | APPROVE / REQUEST_CHANGES | reviewer_1/handoff.md |
| challenger_1 | <Challenger Role> | challenger | APPROVE / REQUEST_CHANGES | challenger_1/handoff.md |
| auditor_1 | Forensic Integrity Auditor | auditor | CLEAN / INTEGRITY VIOLATION | auditor_1/handoff.md |

Gate Result: **PASS / FAIL**
```

### `BRIEFING.md` (Sentinel / Agent Persistent Memory)
```markdown
# BRIEFING — <ISO-TIMESTAMP>

## Mission
<One-sentence objective>

## Identity & Constraints
- Archetype: <archetype>
- Working directory: .agents/teamwork/<agent_dir>/
- Key constraints: [DB safety, protected files, verification commands]

## Status & Victory Audit
- Phase: <survey | implementation | gate | remediation | complete>
- Victory Status: <PENDING | VICTORY CONFIRMED | REJECTED>

## Artifact Index
- .agents/teamwork/ORIGINAL_REQUEST.md
- .agents/teamwork/orchestrator/GATE_STATUS.md
- .agents/teamwork/<agent_dir>/handoff.md
```

### `sentinel/handoff.md` (Final Delivery Report)
```markdown
# Handoff Report: Sentinel Final Delivery

- **Verdict:** VICTORY CONFIRMED
- **Original Request:** .agents/teamwork/ORIGINAL_REQUEST.md

## 1. Observation
[Requirement-by-requirement summary of implemented behavior, touched files, and passing test/check counts]

## 2. Logic Chain
[Ordered trace: Sentinel -> Explorers -> Workers -> Reviewers/Challengers/Auditor -> Victory Auditor -> Cleanup]

## 3. Caveats
[Any known boundary conditions, migration/apply status, or deferred follow-ups]

## 4. Conclusion
[Explicit confirmation that all acceptance criteria and protected-file constraints passed]

## 5. Verification Method
[Exact runnable commands (`[TYPECHECK_CMD]`, `[LINT_CMD]`, `[TEST_CMD]`, `[BUILD_CMD]`) and observed outputs]
```
