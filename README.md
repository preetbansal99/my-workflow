# Reusable Coding Workflow Template

A project-agnostic, drop-in multi-agent workflow setup for Antigravity IDE featuring **Loop Mode**, **Always-On Ponytail**, **Graphify** knowledge-graph integration, and a two-tier skills layout.

---

## Repository Structure

```text
my-workflow/
├── README.md                    # Setup & usage guide (this file)
├── PROJECT_BRAIN.template.md    # Starter template for your project's single source of truth
├── .antigravityignore           # Generalized ignore rules for Antigravity indexing
├── .gitignore                   # Excludes runtime/session artifacts & local OS files
├── skills-lock.json             # Lockfile metadata for upstream bundled skills
├── .agents/                     # Core drop-in folder to copy into any new project
│   ├── AGENTS.md                # Workspace rules (Loop Mode, Subagents, DB/Git gates, Ponytail)
│   ├── rules/
│   │   ├── graphify.md          # Consult & incrementally update graphify-out/
│   │   ├── loop-mode.md         # 5-phase gated engineering pipeline
│   │   └── ponytail.md          # Mandatory YAGNI / reuse / minimal-diff discipline
│   └── skills/                  # 94 core workflow, Ponytail, and companion skills
├── skills-library/              # Full archive of ~1,377 general-purpose & framework skills
├── plugins-library/             # Optional Antigravity plugins (swarm + 8 plugins)
├── commands-library/            # Built-in & portable / commands (21 entries: teamwork, grill-me, plan, etc.)
│
└── Domain Workflow Kits (100% self-contained, zero symlinks):
    ├── android-app/             # Kotlin + Jetpack Compose + Material 3 & Website-to-Android kit (178 skills)
    ├── apple/                   # Apple multi-device kit: iOS/iPadOS/macOS 27, Duo, watchOS, CarPlay (220 skills)
    ├── backend/                 # 10-layer Postgres 17–19 RLS, type-safe APIs, webhooks, OTel & CI kit (95 skills)
    ├── chatbot/                 # Enterprise RAG chatbot, PII scrubbing, HITL, omnichannel & evals kit (200 skills)
    ├── design/                  # Anti-slop UI overlay: Astryx, Hallmark, Unslop, Hairline & 21st.dev (5 skills)
    ├── harness/                 # Modular AI agent harness, daemon, memory, sandbox & evals kit (74 skills)
    ├── linux/                   # GTK4, Qt 6, Rust-native, Tauri v2, Electron & macOS cross-build kit (82 skills)
    ├── llm-finetuning/          # SFT, RLVR (Dr. GRPO/DAPO), Apple MLX, Spot/Modal, KLD & vLLM/SGLang kit (78 skills)
    ├── local-llm/               # Local sidecars (oMLX/llama-server), Embedded SDKs, Offline RAG, Voice & Scratch kit (39 skills)
    ├── plugin-builder/          # Universal cross-harness plugin, MCP Apps (ui://) & multi-manifest builder (47 skills)
    ├── web/                     # Anti-AI-slop, Apple-grade craft, OWASP/Edge SecOps & Web Vitals website kit (82 skills)
    └── windows/                 # WinUI 3, Tauri v2, Avalonia/WPF, Electron & macOS release bridge kit (134 skills)
```

### Why Two Skills Folders (Plus `plugins-library/`)?
- **`.agents/skills/` (Active Drop-In Set — 94 skills):** Contains the 17 multi-agent personas, workflow triggers (`task`, `skip`, `growth`, `graphify`), the 6 `ponytail*` skills, `session-handoff`, database skills (`supabase`, `supabase-postgres-best-practices`), and all companion base skills referenced by the core agents (`emil-design-eng`, `frontend-design`, `systematic-debugging`, `test-driven-development`, `security-auditor`, `verification-before-completion`, `planning-with-files`, etc.). Copying only `.agents/` keeps any new project self-contained (~2.2 MB) and fast to index.
- **`skills-library/` (Full Catalog — 1,377 skills):** Kept outside `.agents/` so Antigravity does not auto-load thousands of skills into every project by default. Copy any stack-specific skills you need (e.g., `react-patterns`, `nextjs-best-practices`, `python-pro`, `rust-pro`, `fastapi-pro`) from `skills-library/<skill-name>` into your project's `.agents/skills/`.
- **`plugins-library/` (Optional Antigravity Plugins — 9 plugins):** Contains a portable reference copy of Antigravity's built-in **`swarm`** plugin (including `native_swarm`, `native_swarm_coordination`, `swarm_pane`, `swarm_monitor`, and `swarm_narrator` skills + `swarm_board` sidecar) plus 8 project-agnostic plugins (`android-cli-plugin`, `chrome-devtools-plugin`, `dak`, `gdrive`, `gemini-api`, `modern-web-guidance-plugin`, `supabase`, `vercel-plugin`). Note: `swarm` is already built into Antigravity IDE (`/swarm`), and you can install/enable the others globally via Antigravity's Plugins Manager or copy any plugin folder into `.agents/plugins/<plugin-name>/` per project.
- **`commands-library/` (Built-In & Portable `/` Commands — 21 entries):** Archives portable definitions for Antigravity IDE-native `/` commands (`/teamwork`, `/grill-me`, `/plan`, `/goal`, `/boost`, `/learn`, `/compact`, `/schedule`, `/browser`) alongside disk-backed built-in skills (`/automation`, `/plugin`, `run-workflow`, `generative_ui`, `agy-customizations`, `antigravity_guide`, etc.). Kept outside `.agents/skills/` so dropping `.agents/` into a project does not override Antigravity's native built-in commands.

### Standalone Domain Workflow Kits (Zero-Symlink Overlays)
Each domain folder is **100% self-contained** with physical copies of all upstream skills, tailored rules/templates, and a dedicated bootstrapper script (where applicable):

| Kit | Scope & Stack | Entrypoint / Bootstrapper |
| :--- | :--- | :--- |
| [`android-app/`](android-app/README.md) | Kotlin + Jetpack Compose + Material 3, Android CLI plugin, VoltAgent mobile subagents, [`WEBSITE_TO_ANDROID_TASK.md`](android-app/WEBSITE_TO_ANDROID_TASK.md) | Copy `android-app/` core into target project |
| [`apple/`](apple/README.md) | iOS 27, iPadOS 27, macOS 27 (Golden Gate), iPhone Duo, watchOS 27, CarPlay & Linux-to-iOS bridge | [`./apple/init-apple-project.sh`](apple/init-apple-project.sh) |
| [`backend/`](backend/README.md) | PostgreSQL 17–19 RLS, type-safe APIs/Auth, Durable Workflows, Webhooks, Search/OLAP, OTel & Distroless CI | [`./backend/scripts/wire-backend.sh`](backend/scripts/wire-backend.sh) |
| [`chatbot/`](chatbot/README.md) | Enterprise RAG chatbots, pre-chunking PII scrubbing, TypeScript/Python stacks, Omnichannel, Voice & Evals | [`./chatbot/bootstrap-chatbot-project.sh`](chatbot/bootstrap-chatbot-project.sh) |
| [`design/`](design/README.md) | Anti-slop UI overlay: Meta Astryx, Hallmark, Unslop, Hairline diagrams & optional 21st.dev MCP | [`./design/bootstrap-design-overlay.sh`](design/bootstrap-design-overlay.sh) |
| [`harness/`](harness/README.md) | Custom AI agent harnesses: Coding Engine, 24/7 Personal Gateway, Memory/Tools, Sandbox & Evals | [`./harness/bootstrap-harness.sh`](harness/bootstrap-harness.sh) |
| [`linux/`](linux/README.md) | GTK4/Libadwaita, KDE/Qt 6, Rust Native (`Slint`/`GPUI`/`Iced`), Tauri v2, Electron & macOS release bridge | [`./linux/bootstrap-linux-project.sh`](linux/bootstrap-linux-project.sh) |
| [`llm-finetuning/`](llm-finetuning/README.md) | Stage 0 -> 6 fine-tuning: SFT (`Axolotl`/`Unsloth`), RLVR (`Dr. GRPO`/`DAPO`), MLX, SkyPilot/Modal/RunPod, KLD gate, vLLM/SGLang | [`./llm-finetuning/bootstrap-finetune.sh`](llm-finetuning/bootstrap-finetune.sh) |
| [`local-llm/`](local-llm/README.md) | Local sidecars (`oMLX`/`vllm-mlx`/`llama-server`), Embedded SDKs (`mlx-swift-lm`, `Transformers.js v4`), Offline RAG, Voice & From-Scratch golden logit gates | [`./local-llm/bootstrap-local-llm.sh`](local-llm/bootstrap-local-llm.sh) |
| [`plugin-builder/`](plugin-builder/README.md) | Single-source universal plugin scaffolding across CLI harnesses, OpenClaw/Hermes, `.mcpb`, `ui://` MCP Apps & security scanners | [`./plugin-builder/scaffold-plugin.sh`](plugin-builder/scaffold-plugin.sh) |
| [`web/`](web/README.md) | Anti-AI-slop, Apple-grade typography/motion, OWASP/Turnstile/Edge security, Stripe/Auth/RLS & Core Web Vitals CI | Copy `web/` `.agents/` + templates |
| [`windows/`](windows/README.md) | WinUI 3 (.NET 10), Tauri v2, Avalonia/WPF, Electron & macOS-to-Windows signing/WinGet CI bridge | [`./windows/bootstrap-windows-project.sh`](windows/bootstrap-windows-project.sh) |

---

## Quick Start: Using This in a New Project

### 1. Copy the Core Files
From your target project root:

```bash
# Copy the active workflow directory, ignore file, and brain template
cp -r /path/to/my-workflow/.agents ./
cp /path/to/my-workflow/.antigravityignore ./
cp /path/to/my-workflow/PROJECT_BRAIN.template.md ./PROJECT_BRAIN.md
```

*(Optional)* Add any stack-specific skills or plugins from `skills-library/` or `plugins-library/`:

```bash
cp -r /path/to/my-workflow/skills-library/nextjs-best-practices ./.agents/skills/
cp -r /path/to/my-workflow/skills-library/react-patterns ./.agents/skills/

# Optional: enable a plugin per-project
mkdir -p ./.agents/plugins
cp -r /path/to/my-workflow/plugins-library/vercel-plugin ./.agents/plugins/
```

*(Optional)* Append `.agents/` runtime exclusions from `.gitignore` into your target project's `.gitignore` so session artifacts (`teamwork/`, `sentinel_*`, `handoffs/`, `BRIEFING.md`, `ORIGINAL_REQUEST.md`, `graphify-out/`) are never committed accidentally.

### 2. Configure Project Placeholders
Fill in **`PROJECT_BRAIN.md`** and update the placeholders in **`.agents/AGENTS.md`** (or define them once in `PROJECT_BRAIN.md` under *Tech Stack & Conventions*):

| Placeholder | Example |
|-------------|---------|
| `[PROJECT_NAME]` | `Acme Web App` |
| `[FRAMEWORK]` | `Next.js App Router` / `FastAPI` / `Go` |
| `[DATABASE]` | `PostgreSQL (Supabase)` / `SQLite` |
| `[STATE_MANAGEMENT]` | `Zustand` / `Redux Toolkit` / `N/A` |
| `[STYLING]` / `[UI_LIBRARY]` | `Tailwind CSS v4` / `shadcn/ui` |
| `[TEST_CMD]` | `npm run test` / `pytest` |
| `[TYPECHECK_CMD]` | `npm run type-check` / `mypy .` |
| `[LINT_CMD]` | `npm run lint` / `ruff check .` |
| `[BUILD_CMD]` | `npm run build` |
| `[MIGRATIONS_DIR]` | `supabase/migrations` / `alembic/versions` |

---

## How the Workflow Operates

### Loop Mode Pipeline (`.agents/rules/loop-mode.md`)
Non-trivial engineering tasks follow 5 gated phases:
1. **Phase 1 — Intention Gate:** `brain-reader` reads `PROJECT_BRAIN.md` fresh and produces a distilled Task Briefing; `orchestrator` / `planner` produce an atomic plan. **Halts and waits for `go`.**
2. **Phase 2 — UI Design Review (UI tasks only):** `design-agent` produces a design spec / Stitch output and updates `DESIGN.md`. **Halts for approval.**
3. **Phase 3 — Autonomous Implementation & QA:** Implementing agents (`dev-frontend`, `dev-backend`, `database-agent`, `auth-security`), QA (`bug-hunter`, `test-writer`), and `code-reviewer` iterate until tests, lint, type-check, and reviews pass.
4. **Phase 4 — Final Audit & Brain Update:** `final-auditor` verifies cross-agent sign-offs and build checks, and proposes updates to `PROJECT_BRAIN.md`.
5. **Phase 5 — Git Confirmation Gate (Mandatory):** Shows the full diff, status, and verification results, and **always halts** for explicit confirmation before `git add`, `git commit`, or `git push`.

### Workflow Triggers, Slash Commands (`/`), & Always-On Rules
In Antigravity IDE, every skill under `.agents/skills/<name>/SKILL.md` is automatically exposed as a `/<name>` slash command (legacy `.agents/workflows/*.md` files were migrated into `.agents/skills/`).

#### Bundled Workspace `/` Commands (`.agents/skills/`)
| Command | Skill Path | What It Does |
|---------|------------|--------------|
| `/task` | `.agents/skills/task/SKILL.md` | Triggers the full Loop Mode pipeline (Brain Reader → Plan → `go` → Subagents → Final Audit → Git Gate). |
| `/skip` | `.agents/skills/skip/SKILL.md` | Bypasses the multi-agent Loop Mode pipeline and executes directly as a solo developer (Git/security gates still apply). |
| `/growth` | `.agents/skills/growth/SKILL.md` | Runs `growth-manager` for social media & Website SEO missions (no code/DB edits). |
| `/graphify` | `.agents/skills/graphify/SKILL.md` | Builds, queries, or updates the `graphify-out/` codebase knowledge graph. |
| `/ponytail` | `.agents/skills/ponytail/SKILL.md` | Applies YAGNI / stdlib / minimal-diff discipline (`lite` / `full` / `ultra`). |
| `/ponytail-review` | `.agents/skills/ponytail-review/SKILL.md` | Reviews a diff exclusively for over-engineering and bloat. |
| `/ponytail-audit` | `.agents/skills/ponytail-audit/SKILL.md` | Scans the entire repository for code/dependency bloat to delete or simplify. |
| `/ponytail-debt` | `.agents/skills/ponytail-debt/SKILL.md` | Lists all `ponytail:` shortcut comments into a tracked debt ledger. |
| `/ponytail-gain` / `/ponytail-help` | `.agents/skills/ponytail-*/SKILL.md` | Shows Ponytail impact scoreboard / quick-reference commands. |

*(Every other skill in `.agents/skills/`—such as `/brain-reader`, `/planner`, `/design-agent`, `/bug-hunter`, `/code-reviewer`, `/auth-security`, `/final-auditor`, `/systematic-debugging`, `/test-driven-development`—is also directly invokable via `/<skill-name>`.)*

#### Built-In Antigravity IDE `/` Commands (Archived in `commands-library/`)
These are provided natively by Antigravity IDE and archived as portable `SKILL.md` references in `commands-library/`:
- `/swarm` (uses the built-in `swarm` plugin, also archived in `plugins-library/swarm/`)
- `/teamwork` (full extracted Sentinel → Orchestrator → Explorer → Worker → Reviewer/Challenger/Forensic Auditor → Victory Auditor protocol in `commands-library/teamwork/SKILL.md`)
- `/plan`, `/grill-me`, `/goal`, `/boost`, `/learn`, `/compact`, `/schedule`, `/browser`, `/plugin`, `/automation`

#### Always-On Rules (`.agents/rules/`)
- **Ponytail (`full` mode):** Always active via `.agents/rules/ponytail.md` — enforces tracing callers first, reusing existing code, the YAGNI → stdlib → native → minimal-diff ladder, and never stripping security or data-integrity checks.
- **Graphify:** Always active via `.agents/rules/graphify.md` — queries `graphify-out/` before raw codebase sweeps and updates the AST graph after code edits.

### Core Agent Roster (17 Specialists)
| Category | Agents |
|----------|--------|
| **Planning & Context** | `brain-reader`, `orchestrator`, `planner`, `senior-reviewer` |
| **Design & Build** | `design-agent`, `dev-frontend`, `dev-backend`, `database-agent` |
| **Security & QA** | `auth-security`, `bug-hunter`, `test-writer`, `code-reviewer` |
| **Governance & Ops** | `final-auditor`, `system-monitor`, `usage-monitor`, `agent-manager`, `growth-manager` |
