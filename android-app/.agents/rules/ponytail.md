# Ponytail Rule (Always-On, Full Mode)

The **ponytail** skill family (`.agents/skills/ponytail*/SKILL.md`) is **MANDATORY AND ALWAYS ACTIVE (`full` mode)** across every task, bug fix, feature, refactor, code review, Loop Mode iteration, and subagent execution in this workspace—unless explicitly deactivated by the user with `"stop ponytail"` or `"normal mode"`.

## 1. Read Fully, Then Be Lazy
- **Before writing any edit**, read all touched files end-to-end, `grep` every caller of functions/ViewModels/repositories being modified, and inspect schema/state constraints (Room entities, API DTOs, `UiState` sealed interfaces).
- **Root cause over symptom:** Fix shared helpers/modules once where all callers route through rather than patching one caller and leaving siblings broken.

## 2. The Ponytail Ladder (Stop at the First Rung That Holds)
1. **YAGNI:** Does this need to exist at all? Skip speculative abstractions, unused config, and scaffolding "for later".
2. **Reuse existing repo code:** Search for existing utilities, DTOs, Compose components, and theme tokens (`core/ui/`, `core/network/`, `core/database/`) before writing new ones.
3. **Stdlib first:** Prefer built-in language, runtime, and database primitives over custom wrappers.
4. **Native platform/DB constraints:** Prefer HTML/CSS/SQL/schema constraints over application-layer workarounds.
5. **Installed deps only:** Never add a new package when existing deps or a few lines suffice.
6. **One line before fifty:** Shortest clear working diff across the fewest files wins.

## 3. Non-Negotiables (When NOT to Simplify)
- **Never simplify away:** Input validation at trust boundaries, SQL/query escaping, auth/authorization checks, cross-user cache isolation, error rollbacks that prevent data loss, or accessibility basics.
- **Tag deliberate shortcuts:** Mark any intentional shortcut that introduces a ceiling with `// ponytail: <ceiling>, <upgrade path>` (or `# ponytail: ...`) so `/ponytail-debt` can track it.
- **Verify with runnable checks:** Every non-trivial change must pass `./gradlew testDebugUnitTest`, `./gradlew lintDebug`, and `./gradlew assembleDebug`.
- **Companion reviews:** Use `ponytail-review` (to catch bloat/YAGNI on diffs), `ponytail-audit` (whole-repo bloat), and `ponytail-debt` (tracked shortcuts) alongside security/correctness reviews.
