# Workspace Rules — [PROJECT_NAME] Android App (Antigravity IDE)

> Pre-configured for **Kotlin + Jetpack Compose + Material Design 3 + Hilt (KSP) + Navigation Compose + Room + DataStore**. Update `[PROJECT_NAME]` and any app-specific details in `PROJECT_BRAIN.md`.

## 1. Loop Mode Pipeline
- **Enforcement**: For every non-trivial engineering task (new features, bug fixes, schema/Room migrations, or refactors), execute the Loop Mode Pipeline defined in `.agents/rules/loop-mode.md`.
- **Intention Gate**: Start non-trivial tasks by adopting the **Brain Reader** persona (`.agents/skills/brain-reader/SKILL.md`) to read `PROJECT_BRAIN.md` fresh and generate the Task Briefing and Implementation Plan. You must **HALT AND WAIT** for explicit user approval (`go`) before writing code or making modifications.
- **Read-Only Exception**: Trivial read-only questions, architecture explanations, and status checks do not require entering the full multi-agent pipeline, but still adhere to all Git and safety rules.

## 2. Antigravity Subagent Delegation
- When running multi-agent tasks, use Antigravity's native `invoke_subagent` tool.
- Pass clear task briefings, file scopes, and constraints to each child subagent.
- Verify child subagent outputs directly through file inspection, diffs, and Gradle/ADB runs rather than assuming reports are verified.

## 3. Android Architecture & Safety Rules
- **Build & DI**: Use Gradle Kotlin DSL with Version Catalog (`gradle/libs.versions.toml`) and **KSP** (never KAPT) for Hilt and Room.
- **Local Persistence & Migrations**: Track Room database schema versions and explicit `Migration` objects cleanly—never ship destructive fallback migrations (`fallbackToDestructiveMigration`) to production without explicit user approval.
- **Security**: Store auth tokens exclusively in EncryptedSharedPreferences / Android Keystore (never plain `SharedPreferences` or `DataStore` unencrypted), configure `network_security_config.xml`, and maintain R8/ProGuard keep rules.
- **Read-Only Reference Safety**: If converting from a website source repo (`[PATH_TO_WEBSITE_SOURCE_CODE]`), treat that source directory as strictly read-only.

## 4. Quality and Git Gates
- Run verification checks with real tool output before marking any task complete:
  - Unit tests (`[TEST_CMD]`): `./gradlew testDebugUnitTest`
  - Lint (`[LINT_CMD]`): `./gradlew lintDebug`
  - Debug build (`[BUILD_CMD]`): `./gradlew assembleDebug`
  - UI verification (when emulator/device attached via `adb devices`): install debug APK and verify live screens via `android-cli-plugin` + `android_ui_verification`.
- Never run `git add`, `git commit`, or `git push` without showing the diff/status and receiving explicit user confirmation.
- **Preserve Untracked & Protected Files**: Do not modify, stage, or delete pre-existing untracked files or protected files listed in the Task Briefing / `PROJECT_BRAIN.md` without explicit user approval.

## 5. Ponytail Always-On Rule (`.agents/rules/ponytail.md`)
- **`ponytail` (`full` mode)** is permanently active for every engineering task, Loop Mode iteration, and subagent (`ponytail`, `ponytail-review`, `ponytail-audit`, `ponytail-debt`).
- Trace all callers (`grep`) and Room/DTO/Compose state boundaries *before* editing, apply the YAGNI → reuse → stdlib → native → minimal diff ladder, and never simplify away security, input validation, token refresh safety, or data-integrity error handling.
