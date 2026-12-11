# PROJECT BRAIN — Android App

> Single source of truth for all agents. Only the **Brain Reader Agent** (`brain-reader`) reads this file in full and distills task-specific briefings.
> Last generated: YYYY-MM-DD

---

## 1. Project Overview
- **Project Name:** `[PROJECT_NAME]`
- **Package / Application ID:** `[com.example.app]`
- **Purpose:** `[One-paragraph summary of the Android app and target users]`
- **Website Source Reference (if ported, read-only):** `[PATH_TO_WEBSITE_SOURCE_CODE]`

---

## 2. Tech Stack & Commands
- **Language & UI:** Kotlin, Jetpack Compose, Material Design 3 (Edge-to-Edge, adaptive layouts)
- **DI & Codegen:** Hilt with KSP (never KAPT)
- **Navigation:** Navigation Compose (type-safe routes)
- **Networking:** Retrofit / Ktor + OkHttp (Bearer auth + token refresh interceptors)
- **Local Persistence:** Room (offline cache + versioned migrations) + DataStore (non-sensitive prefs)
- **Secure Storage:** EncryptedSharedPreferences / Android Keystore (tokens & sensitive secrets)
- **Testing:** JUnit / Coroutines Test / Compose UI Test

### Verification & Build Commands
- **Unit Tests (`[TEST_CMD]`):** `./gradlew testDebugUnitTest`
- **Lint (`[LINT_CMD]`):** `./gradlew lintDebug`
- **Debug APK Build (`[BUILD_CMD]`):** `./gradlew assembleDebug`
- **Instrumentation Tests:** `./gradlew connectedDebugAndroidTest`
- **Live Device / Emulator Check:** `adb devices` + `android-cli-plugin` / `android_ui_verification`

### Key Artifacts & Directories
- **Feature Parity Spec:** `SPEC.md`
- **API Contract:** `openapi.yaml`
- **Material 3 Design System:** `DESIGN.md`
- **Version Catalog:** `gradle/libs.versions.toml`
- **App Entry / Source Root:** `app/src/main/java/...` (or `kotlin/...`)

---

## 3. Recent Updates
1. **[YYYY-MM-DD] — Initial Kit Setup:**
   - `[Summary of scaffolding, modules implemented, and Gradle/ADB verification outputs]`

---

## 4. Architecture & Data Flow
- **Auth & Token Lifecycle:** `[OAuth / Bearer JWT / refresh interceptor / Keystore storage]`
- **Offline-First & Caching:** `[Room single-source-of-truth / Flow / sync strategy]`
- **Screen State Standard:** Sealed `UiState` (`Loading`, `Content`, `Empty`, `Error` with retry, `Offline`)

---

## 5. Local Database (Room) Schema Summary
| Entity / Table | Purpose | Migration / Version Notes |
|----------------|---------|---------------------------|
| `[ExampleEntity]` | `[Cached items]` | `v1` |

---

## 6. Protected / Do Not Touch List
- `[PATH_TO_WEBSITE_SOURCE_CODE]` — strictly read-only reference
- `app/proguard-rules.pro` / `network_security_config.xml` — verify via `auth-security` before modifying
- `local.properties` / signing keystores — never commit

---

## 7. Things Already Tried and Rejected
- **KAPT:** Rejected in favor of KSP for faster incremental builds and modern Kotlin compatibility.
- **WebView wrapper:** Rejected in favor of native Jetpack Compose + Material Design 3 screens.
