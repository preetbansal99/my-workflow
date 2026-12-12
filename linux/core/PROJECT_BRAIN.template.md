# PROJECT BRAIN

> Single source of truth for all agents. Only the **Brain Reader Agent** (`brain-reader`) reads this file in full and distills task-specific briefings.
> Last generated: YYYY-MM-DD

---

## 1. Project Overview
- **Project Name:** `[PROJECT_NAME]`
- **Purpose:** `[One-paragraph summary of what the product does and who it serves]`
- **Repository / Environments:** `[Production URL / Staging URL / Branch strategy]`

---

## 2. Tech Stack & Placeholders
Fill these in so stack-agnostic agent skills resolve exact commands and paths:

- **Framework (`[FRAMEWORK]`):** `[e.g., Next.js App Router / FastAPI / Go Fiber]`
- **Database (`[DATABASE]`):** `[e.g., PostgreSQL via Supabase (remote-only) / Local Postgres]`
- **Client State (`[STATE_MANAGEMENT]`):** `[e.g., Zustand / Redux / None]`
- **Styling & UI (`[STYLING]` / `[UI_LIBRARY]`):** `[e.g., Tailwind CSS v4 + shadcn/ui]`
- **Testing (`[TEST_FRAMEWORK]` / `[E2E_FRAMEWORK]`):** `[e.g., Vitest + Playwright / Pytest]`
- **Hosting (`[HOSTING_PROVIDER]`):** `[e.g., Vercel / Fly.io / AWS]`

### Verification & Tooling Commands
- **Type-check (`[TYPECHECK_CMD]`):** `[e.g., npm run type-check]`
- **Lint (`[LINT_CMD]`):** `[e.g., npm run lint]`
- **Test (`[TEST_CMD]`):** `[e.g., npm run test]`
- **Build (`[BUILD_CMD]`):** `[e.g., npm run build]`
- **Migrations (`[MIGRATION_CMD]` / `[MIGRATIONS_DIR]`):** `[e.g., supabase migration new / supabase/migrations]`
- **Generate DB Types (`[GEN_TYPES_CMD]`):** `[e.g., npm run generate-types]`

### Key Directories & Files
- **Source Root (`[SRC_DIR]`):** `src`
- **Pages / Views (`[PAGES_DIR]`):** `src/app`
- **UI Components (`[UI_COMPONENTS_DIR]`):** `src/components`
- **State Modules (`[STATE_DIR]`):** `src/stores`
- **API Endpoints (`[API_DIR]`):** `src/app/api`
- **Shared Lib (`[LIB_DIR]`):** `src/lib`
- **Auth Middleware (`[MIDDLEWARE_FILE]`):** `[e.g., src/middleware.ts]`
- **Server Config (`[SERVER_CONFIG_FILE]`):** `[e.g., next.config.ts]`
- **DB Types (`[DB_TYPES_FILE]`):** `[e.g., src/lib/types/database.ts]`

---

## 3. Recent Updates
*Keep the last 3–5 major milestones here in reverse chronological order.*

1. **[YYYY-MM-DD] — Initial Setup:**
   - `[Summary of changes, migrations applied, and verification results]`

---

## 4. Architecture & Data Flow
- **Auth & Session Model:** `[How users authenticate, session storage, domain/tenant checks]`
- **Data Fetching Strategy:** `[Client-side vs. server-side vs. BFF API routes]`
- **Caching / CDN:** `[Cache headers, edge rewrites, storage proxy rules]`

---

## 5. Database Schema Summary
*Updated via Database Agent proposals after schema migrations.*

| Table / Collection | Purpose | Access Policy / RLS Summary |
|--------------------|---------|-----------------------------|
| `[profiles]` | `[User profiles & roles]` | `[Owner read/update; admin read]` |

---

## 6. Protected / Do Not Touch List
Files, tables, or untracked artifacts that agents MUST NOT modify without explicit user approval:

- `[e.g., src/middleware.ts — core auth routing]`
- `[e.g., src/lib/auth.ts — session verification]`
- `[e.g., Any pre-existing untracked files to preserve]`

---

## 7. Known Constraints & Resource Limits
- **Database Topology:** `[Remote-only / Local dev allowed — specify migration rules]`
- **Plan Limits:** `[DB size limit, bandwidth/egress cap, compute execution cap]`
- **Runtime / Timeout Caps:** `[Max serverless duration, rate limits]`

---

## 8. Things Already Tried and Rejected
*Record rejected designs or libraries here so future agents do not re-propose them.*

- **`[Approach / Library]`:** Rejected because `[reason]`. Use `[chosen alternative]` instead.
