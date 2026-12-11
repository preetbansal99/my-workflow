# Android & Website-to-Android Workflow Kit (`android-app/`)

A complete, drop-in Antigravity kit for building native **Kotlin + Jetpack Compose + Material Design 3** Android apps (including 1-to-1 reverse-engineering from existing website codebases).

---

## What's Inside `android-app/`

```text
android-app/
├── README.md                    # This guide
├── WEBSITE_TO_ANDROID_TASK.md   # Ready-to-run /task prompt to convert any website into a native Android app
├── PROJECT_BRAIN.template.md    # Pre-configured Android PROJECT_BRAIN.md template
├── .antigravityignore           # Android/Gradle ignore rules (.gradle, build/, *.apk, local.properties)
├── .agents/                     # Complete drop-in folder for any Android project
│   ├── AGENTS.md                # Pre-filled Kotlin + Compose + Material 3 + Hilt (KSP) + Gradle gates
│   ├── rules/                   # loop-mode.md, ponytail.md (Android checks), graphify.md
│   ├── plugins/
│   │   └── android-cli-plugin/  # Live emulator/device inspection & Compose preview sidecar
│   └── skills/                  # 175 bundled skills (zero name collisions)
└── subagents-library/           # 166 specialist subagents across 10 categories (from VoltAgent/awesome-claude-code-subagents)
```

### Skill Sources Bundled in `.agents/skills/` (175 Total)
1. **Core Multi-Agent Workflow (`94` skills):** Loop Mode (`task`, `skip`), `ponytail*`, `brain-reader`, `orchestrator`, `planner`, `design-agent`, `dev-frontend`, `dev-backend`, `database-agent`, `auth-security`, `bug-hunter`, `code-reviewer`, `senior-reviewer`, `final-auditor`, `test-writer`, `system-monitor`, `session-handoff`, and all companion base skills.
2. **Mobile, Architecture, OpenAPI & QA (`10` additional from `skills-library/`):** `android-jetpack-compose-expert`, `android_ui_verification`, `kotlin-coroutines-expert`, `mobile-design`, `mobile-developer`, `mobile-security-coder`, `native-data-fetching`, `building-native-ui`, `openapi-spec-generation`, `subagent-driven-development`.
3. **Android Agent Skills (`27` skills from [`piyushverma0/android-agent-skills`](https://github.com/piyushverma0/android-agent-skills)):** `accessibility`, `adaptive-ui`, `android-architecture`, `android-setup`, `android-testing`, `biometrics`, `ci-cd-android`, `compose-animation`, `compose-navigation`, `compose-ui`, `datastore`, `design-system`, `design-tokens`, `firebase`, `gradle`, `hilt-di`, `kotlin-patterns`, `material3`, `notifications`, `offline-first`, `performance`, `permissions`, `play-store-release`, `retrofit`, `room-database`, `security`, `supabase-android`.
4. **Google Official Android Skills (`44` skills from [`android/skills`](https://github.com/android/skills)):** `agp-9-upgrade`, `android-cli`, `adaptive`, `jetpack-compose-performance`, `navigation-3`, `navigation-event`, `edge-to-edge`, `anr-audit-and-fix`, `r8-analyzer`, `android-intent-security`, `android-jni-security`, `android-permissions-security`, `testing-setup`, `camerax`, `wear-compose-m3`, `litert-lm`, `litert-runtime`, etc.

### Subagents Library (`subagents-library/`)
Includes **166** specialist subagent definitions from [`VoltAgent/awesome-claude-code-subagents`](https://github.com/VoltAgent/awesome-claude-code-subagents) across 10 categories (especially useful: `01-core-development/mobile-developer.md`, `api-designer.md`, `ui-designer.md`, `04-quality-security/security-auditor.md`, `code-reviewer.md`, `qa-expert.md`, `09-meta-orchestration/multi-agent-coordinator.md`).

---

## Quick Start

### 1. Drop Into Your Target Android Project
```bash
cp -r /path/to/my-workflow/android-app/.agents /path/to/your-android-app/
cp /path/to/my-workflow/android-app/.antigravityignore /path/to/your-android-app/
cp /path/to/my-workflow/android-app/PROJECT_BRAIN.template.md /path/to/your-android-app/PROJECT_BRAIN.md
```

### 2. Run the Website-to-Android Workflow
Open [`WEBSITE_TO_ANDROID_TASK.md`](WEBSITE_TO_ANDROID_TASK.md), fill in `[PATH_TO_WEBSITE_SOURCE_CODE]` and `[TARGET_ANDROID_PROJECT_DIR]`, and run it in Antigravity.

### Verification Commands (Pre-Configured in `.agents/AGENTS.md`)
- **Unit Tests:** `./gradlew testDebugUnitTest`
- **Lint:** `./gradlew lintDebug`
- **Build Debug APK:** `./gradlew assembleDebug`
