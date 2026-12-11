/task Build a complete, production-grade native Android app (Kotlin + Jetpack Compose + Material Design 3) from my existing website source code.

## Inputs
- **Website Source Code Path:** `[PATH_TO_WEBSITE_SOURCE_CODE]` (read-only reference — do NOT modify files here)
- **Target Android Project Directory:** `[TARGET_ANDROID_PROJECT_DIR]`
- **Android Workflow Kit Path:** `[PATH_TO_MY_WORKFLOW]/android-app` (e.g., `./android-app` if cloned locally)

---

## Step 0 — Assemble the Complete Android Kit (Do This First)
Before planning or writing app code, prepare `[TARGET_ANDROID_PROJECT_DIR]` with the pre-assembled Antigravity Android kit:
1. Copy the pre-configured Android kit from `[PATH_TO_MY_WORKFLOW]/android-app/`:
   - `android-app/.agents/` → `[TARGET_ANDROID_PROJECT_DIR]/.agents/` (already includes `AGENTS.md` with Android/Gradle placeholders, `rules/`, `plugins/android-cli-plugin/`, and **175** core + official Google Android + `android-agent-skills` + mobile/architecture/QA skills)
   - `android-app/.antigravityignore` → `[TARGET_ANDROID_PROJECT_DIR]/.antigravityignore`
   - `android-app/PROJECT_BRAIN.template.md` → `[TARGET_ANDROID_PROJECT_DIR]/PROJECT_BRAIN.md`
2. *(Optional)* Copy relevant subagent personas from `[PATH_TO_MY_WORKFLOW]/android-app/subagents-library/categories/` (sourced from `VoltAgent/awesome-claude-code-subagents`) or reference them when briefing subagents.
3. *(Optional)* Refresh upstream Android skills if online and newer versions are desired:
   - `https://raw.githubusercontent.com/piyushverma0/android-agent-skills/main/.antigravity/INSTALL.md`
   - If `android` CLI is installed: `android skills add --all --project=[TARGET_ANDROID_PROJECT_DIR]`

---

## Step 1 — Phase 1: Website Reverse-Engineering & Intention Gate (Parallel Subagents)
Use `invoke_subagent` to dispatch 3 parallel read-only subagents against `[PATH_TO_WEBSITE_SOURCE_CODE]`:
1. **Architecture & Feature Auditor (`architect-review` + `brain-reader`):** Map every route, screen, user role, state store, business rule, real-time/background flow, and edge case in the website. Write `[TARGET_ANDROID_PROJECT_DIR]/SPEC.md` with a 1-to-1 feature parity matrix (Zero omitted core features).
2. **API & Auth Extractor (`api-design-principles` + `openapi-spec-generation`):** Extract every backend endpoint, request/response DTO, auth/session/token-refresh mechanism, pagination rule, file upload, and error schema into `[TARGET_ANDROID_PROJECT_DIR]/openapi.yaml`. Note any backend CORS/cookie issues that need mobile bearer-token handling.
3. **Brand & UI Token Extractor (`ui-ux-pro-max` + `mobile-design`):** Extract exact brand colors, typography hierarchy, spacing, iconography, dark/light themes, and core user journeys from the website CSS/components into `[TARGET_ANDROID_PROJECT_DIR]/DESIGN.md` mapped to **Material Design 3** tokens (`ColorScheme`, `Typography`, `Shapes`, 48dp minimum touch targets, bottom nav / rail, native sheets/dialogs — NOT a WebView wrapper).

Then populate `PROJECT_BRAIN.md` with the distilled architecture, tech stack, and feature checklist, and present the **Phase 1 Task Briefing + Atomic Implementation Plan**.
**HALT AND WAIT for my `go` before scaffolding or writing code.**

---

## Step 2 — Phase 2: Design Sign-Off
After I say `go`, have `design-agent` (with `android-jetpack-compose-expert` + `mobile-design`) finalize the screen-by-screen Jetpack Compose UI architecture, navigation graph, and empty/loading/error states in `DESIGN.md`.
**HALT AND WAIT for my `go` on the UI plan before building screens.**

---

## Step 3 — Phase 3: Autonomous Implementation (Feature-by-Feature)
Build the complete Android app strictly under `.agents/rules/ponytail.md` (no over-engineering, no dead code, no stubbed/TODO buttons or fake hardcoded data where live APIs exist):
- **Core Foundation First:** Gradle (Kotlin DSL + Version Catalog `libs.versions.toml`), KSP (never KAPT), Hilt DI, Retrofit/Ktor + OkHttp interceptors (auth + token refresh), Room offline cache + DataStore, sealed `UiState` per screen, and Material 3 theme.
- **Parallel Feature Subagents:** Dispatch focused subagents (`android-jetpack-compose-expert`, `kotlin-coroutines-expert`, `mobile-developer`, `native-data-fetching`) per feature module/screen. Every screen must handle Loading, Content, Empty, Error (with retry), and Offline states.
- **Compile Gate After Every Feature:** Run `./gradlew assembleDebug` and fix all build/KSP/Compose errors immediately before moving to the next feature.

---

## Step 4 — Security, Automated Tests & Live APK Verification
Before marking the app complete, run all four verification gates with real command outputs:
1. **Security Audit (`mobile-security-coder` + `auth-security`):** Verify secure token storage (EncryptedSharedPreferences / Keystore), no hardcoded secrets, safe deep links, proper network security config, and ProGuard/R8 rules.
2. **Tests & Lint (`test-automator` + `bug-hunter`):** Write ViewModel unit tests (Coroutines Test), repository tests, and Compose UI tests. Run `./gradlew testDebugUnitTest lintDebug assembleDebug` until all pass cleanly.
3. **Live Emulator / Device UI Verification (`android-cli-plugin` + `android_ui_verification`):** If an emulator or connected Android device is available (`adb devices`), install the debug APK, launch the app, inspect the live UI tree, and click through every major user flow (auth, navigation, forms, error states, rotation/back press). Fix any runtime crash, clipping, or broken tap target and re-verify.
4. **Final Audit & Git Gate (`final-auditor`):** Update `PROJECT_BRAIN.md` with the final app structure, APK path, and verification outputs, then show `git status` and diff and **HALT** for my confirmation before committing.
