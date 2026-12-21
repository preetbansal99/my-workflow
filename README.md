# Reusable Coding & AI Workflow Kits (`my-workflow`)

A project-agnostic, zero-symlink collection of drop-in multi-agent workflows for Antigravity IDE, Claude Code, Codex CLI, Cursor, Windsurf, and OpenCode—combining a canonical `AGENTS.md` / `CLAUDE.md` root, **Loop Mode + Always-On Ponytail + Conditional Graphify** core, and **16 self-contained domain kits** covering web, mobile, desktop, backend, chatbots, local LLMs, fine-tuning, automation, and production AI agents.

---

## Repository Structure

```text
my-workflow/
├── README.md                    # Complete catalog & usage guide (this file)
├── AGENTS.md                    # Canonical cross-agent entry point (<80 lines; size-tiered memory & gates)
├── CLAUDE.md                    # Claude Code entry point (@AGENTS.md import + verification/gate notes)
├── PROJECT_BRAIN.template.md    # Starter template for project single source of truth & coupling index
├── docs/
│   └── production.template.md   # Production readiness checklist (shipping/production repos only)
├── .antigravityignore           # Generalized ignore rules for Antigravity indexing
├── .gitignore                   # Excludes runtime/session artifacts & local OS files
├── skills-lock.json             # Lockfile metadata for upstream bundled skills
│
├── Base Workflow:
│   ├── .agents/                 # Core drop-in folder (AGENTS.md mirror, 3 rules, 94 active skills)
│   ├── skills-library/          # Full archive of 1,377 general-purpose & framework skills
│   ├── plugins-library/         # 9 portable plugins (swarm + 8 installed plugins)
│   └── commands-library/        # 21 built-in & portable / command references (teamwork, grill-me, plan, ...)
│
└── Self-Contained Domain Workflow Kits (Zero Symlinks):
    ├── android-app/             # Kotlin + Jetpack Compose + M3 & Website-to-Android kit (178 skills)
    ├── apple/                   # Apple multi-device kit: iOS/iPadOS/macOS 27, Duo, watchOS, CarPlay (220 skills)
    ├── automate/                # "Automate Anything" across 10 tool sub-kits + 8 reliability primitives (72 skills)
    ├── backend/                 # 10-layer Postgres 17–19 RLS, type-safe APIs, webhooks, OTel & CI kit (95 skills)
    ├── chatbot/                 # Enterprise RAG chatbot, PII scrubbing, HITL, omnichannel & evals (200 skills)
    ├── design/                  # Anti-slop UI overlay: Astryx, Hallmark, Unslop, Hairline & 21st.dev (5 skills)
    ├── enterprise-ai-agent/     # RFC 8693 OBO, OpenFGA/Cedar, Lethal Trifecta, k8s sandboxes & pass^k CI (97 skills)
    ├── harness/                 # Custom AI agent harnesses: Coding, 24/7 Gateway, Memory/Tools, Sandbox (74 skills)
    ├── linux/                   # GTK4/Libadwaita, KDE/Qt 6, Rust-native, Tauri v2, Electron & CI bridge (82 skills)
    ├── llm-finetuning/          # Stage 0->6 SFT, RLVR (Dr. GRPO/DAPO), Apple MLX, Spot/Modal, KLD, vLLM (78 skills)
    ├── local-llm/               # Local sidecars (oMLX/llama-server), Embedded SDKs, Offline RAG & Voice (39 skills)
    ├── plugin-builder/          # Single-source universal plugin, MCP Apps (ui://) & multi-manifest builder (47 skills)
    ├── smb-ai-agent/            # Small-business AI agents: <$50/mo cap, 4-tier guardrails & 5 overlays (91 skills)
    ├── web/                     # Anti-AI-slop, Apple-grade craft, OWASP/Edge SecOps & Web Vitals CI (82 skills)
    │   └── clone_design/        # Dual-mode URL/video forensics, HAR mocks, clean-room skin & parity loop (73 skills)
    └── windows/                 # WinUI 3 (.NET 10), Tauri v2, Avalonia/WPF, Electron & release bridge (134 skills)
```

---

## Everything Included in This Repository

### 1. Base Workflow & Libraries
- **`.agents/` (Active Drop-In Set — 94 skills):** Contains `.agents/AGENTS.md` (mirroring root `AGENTS.md`), 3 rules (`loop-mode.md`, always-on `ponytail.md`, conditional `graphify.md`), the 17 multi-agent personas, workflow triggers (`task`, `skip`, `growth`, `graphify`), the 6 `ponytail*` skills, `session-handoff`, database skills (`supabase`, `supabase-postgres-best-practices`), and core companion engineering skills. Keeping `.agents/` lean avoids indexing thousands of unrelated files by default.
- **`skills-library/` (Full Catalog — 1,377 skills):** Archival skill library kept outside `.agents/`. Copy stack-specific folders (e.g., `nextjs-best-practices`, `fastapi-pro`, `rust-pro`) into your project's `.agents/skills/` as needed.
- **`plugins-library/` (9 plugins):** Portable reference copy of Antigravity's built-in `swarm` plugin plus 8 plugins (`android-cli-plugin`, `chrome-devtools-plugin`, `dak`, `gdrive`, `gemini-api`, `modern-web-guidance-plugin`, `supabase`, `vercel-plugin`).
- **`commands-library/` (21 entries):** Portable `SKILL.md` references for Antigravity IDE native `/` commands (`/teamwork`, `/grill-me`, `/plan`, `/goal`, `/boost`, `/learn`, `/compact`, `/schedule`, `/browser`, `/automation`, `/plugin`, `run-workflow`, `generative_ui`, etc.).

### 2. App, Web & UI Kits
| Kit | Skills | What It Covers | Entrypoint / Overlays |
| :--- | :--- | :--- | :--- |
| [`web/`](web/README.md) | 82 *(+73 in `clone_design/`)* | Apple-grade typography/motion (`impeccable`, `emil-design-eng`), OWASP/Turnstile/Edge SecOps (`CVE-2025-29927`), RLS, Stripe & Core Web Vitals CI | Copy `web/.agents/` + [`DESIGN.template.md`](web/DESIGN.template.md) + `web/ci/` |
| [`web/clone_design/`](web/clone_design/README.md) | 73 | Dual-mode (`--url` + `--video` or autonomous `--url` recon) site cloning/redesign: HAR+MSW mocks, CSSOM tokens, Framer/Webflow/Next/Shopify/WebGL overlays, `pixelmatch` & `ssim`/`lpips` parity gate | [`web/clone_design/scripts/bootstrap-clone-design.sh`](web/clone_design/scripts/bootstrap-clone-design.sh) (`--mode`, `--install-clis`, `--force`, `--dry-run`) |
| [`design/`](design/README.md) | 5 | Lightweight anti-slop UI overlay: Meta Astryx, Hallmark, Unslop, Hairline isometric diagrams & optional 21st.dev MCP | [`design/bootstrap-design-overlay.sh`](design/bootstrap-design-overlay.sh) (`--mode app\|landing\|all`, `--with-21st`, `--dry-run`) |
| [`android-app/`](android-app/README.md) | 178 | Kotlin + Jetpack Compose + Material Design 3, `android-cli-plugin`, VoltAgent mobile subagents & [`WEBSITE_TO_ANDROID_TASK.md`](android-app/WEBSITE_TO_ANDROID_TASK.md) | Copy `android-app/` core into target project |
| [`apple/`](apple/README.md) | 220 | Swift 6.4 / Xcode 27 foundation + 6 device overlays (`ios`, `ipad`, `macos`, `duo`, `watch`, `carplay`) + `linux-bridge/` | [`apple/init-apple-project.sh`](apple/init-apple-project.sh) `<target> <device...>` |
| [`windows/`](windows/README.md) | 134 | Windows 11 security/UAC/DPAPI rules + 4 desktop stacks (`tauri`, `winui3`, `avalonia`, `electron`) + `--macos-bridge` | [`windows/bootstrap-windows-project.sh`](windows/bootstrap-windows-project.sh) (`--stack`, `--macos-bridge`, `--dry-run`) |
| [`linux/`](linux/README.md) | 82 | Wayland/XDG portals, Flatpak/Polkit/libsecret hardening + 5 stacks (`gtk4`, `qt6`, `rust-native`, `tauri`, `electron`) + `--macos-bridge` | [`linux/bootstrap-linux-project.sh`](linux/bootstrap-linux-project.sh) (`--stack`, `--macos-bridge`, `--dry-run`) |

### 3. AI Agents, Chatbots & Automation Kits
| Kit | Skills | What It Covers | Entrypoint / Overlays |
| :--- | :--- | :--- | :--- |
| [`smb-ai-agent/`](smb-ai-agent/README.md) | 91 | Sub-\$50/mo text SMB agents, 4-tier code autonomy, cost circuit breakers, WhatsApp dedupe & Coolify deploy | [`smb-ai-agent/scripts/bootstrap-smb-agent.sh`](smb-ai-agent/scripts/bootstrap-smb-agent.sh) (`whatsapp-chatwoot`, `voice-receptionist`, `crm-booking-payments`, `zero-ops-rag`, `agency-multi-client`) |
| [`enterprise-ai-agent/`](enterprise-ai-agent/README.md) | 97 | RFC 8693 OBO (`sub`+`act`), OpenFGA/Cedar `user ∩ agent`, Lethal Trifecta break, WORM receipts, EU AI Act / HIPAA, Wilson/`pass^k` CI | [`enterprise-ai-agent/scripts/bootstrap-enterprise-agent.sh`](enterprise-ai-agent/scripts/bootstrap-enterprise-agent.sh) (`durable-orchestration`, `identity-mcp-gateway`, `permission-aware-rag`, `sandbox-isolation`, `compliance-governance`, `k8s-gitops-sre`) |
| [`automate/`](automate/README.md) | 72 | Tiers 0–6 automation router + 8 primitives (`idempotency.py`, `webhook_ingest.py`, `retry_dlq.py`, `circuit_breaker.py`, `heartbeat.sh`, `preflight_check.py`) across 10 tool sub-kits | [`automate/scripts/bootstrap-automate.sh`](automate/scripts/bootstrap-automate.sh) (`hermes`, `n8n`, `activepieces`, `kestra`, `windmill`, `browser`, `desktop-os`, `personal-agents`, `data-pipelines`, `devops-ci`, `all`) |
| [`chatbot/`](chatbot/README.md) | 200 | Enterprise RAG chatbots: pre-chunking Presidio PII redaction, hybrid search + reranker, Postgres RLS, HITL & eval CI | [`chatbot/bootstrap-chatbot-project.sh`](chatbot/bootstrap-chatbot-project.sh) (`--stack ts-saas\|python-enterprise`, `--omnichannel`, `--voice`, `--evals`, `--all`) |
| [`harness/`](harness/README.md) | 74 | Custom AI agent harness architecture: coding engine, 24/7 gateway, context compression/memory, sandboxes, GEPA/Promptfoo evals, plus [`check-docs.mjs`](harness/scripts/check-docs.mjs) & [`benchmark-context.md`](harness/scripts/benchmark-context.md) | [`harness/bootstrap-harness.sh`](harness/bootstrap-harness.sh) (`--coding`, `--gateway`, `--memory`, `--domains`, `--sandbox`, `--evals`, `--all`) |
| [`plugin-builder/`](plugin-builder/README.md) | 47 | Build one portable plugin repo emitting 13 manifests (Agent Plugins 1.0, Claude Code, Codex, Antigravity, Gemini CLI, Hermes, OpenClaw, `.mcpb`, MCP Apps `ui://`) | [`plugin-builder/scaffold-plugin.sh`](plugin-builder/scaffold-plugin.sh) `<target> [--slug <kebab>] [--dry-run]` |

### 4. Backend, Local LLM & Model Training Kits
| Kit | Skills | What It Covers | Entrypoint / Overlays |
| :--- | :--- | :--- | :--- |
| [`backend/`](backend/README.md) | 95 | 10 backend layers: Postgres 17–19 RLS, Hono/FastAPI/tRPC, Better Auth, Valkey/Inngest/Trigger/DBOS/Restate, webhooks, ParadeDB/ClickHouse, OTel & Distroless CI | [`backend/scripts/wire-backend.sh`](backend/scripts/wire-backend.sh) `--target <dir> --client <web\|apple\|android-app\|windows\|linux\|chatbot\|harness\|all>` |
| [`local-llm/`](local-llm/README.md) | 39 | Hardware sizing (`hardware_probe.sh`), loopback sidecars (`oMLX`/`vllm-mlx`/`llama-server` + `llama-swap`), Embedded SDKs, Offline FTS5+vector RAG, Moonshine/Kokoro voice, `airgap_audit.sh` & from-scratch `golden_logit_gate.py` | [`local-llm/bootstrap-local-llm.sh`](local-llm/bootstrap-local-llm.sh) (`--runtimes`, `--sdks`, `--agents`, `--rag`, `--voice`, `--scratch`, `--all`) |
| [`llm-finetuning/`](llm-finetuning/README.md) | 78 | Stage 0->6 fine-tuning: `validate_dataset.py` (`{% generation %}`), `smoke_test_gate.py`, SFT (`Axolotl`/`Unsloth`/`TRL`), RLVR (`Dr. GRPO`/`DAPO`), MLX, SkyPilot/Modal/RunPod, 4-gate Promptfoo, `kld_verify.sh`, vLLM/SGLang & bridges | [`llm-finetuning/bootstrap-finetune.sh`](llm-finetuning/bootstrap-finetune.sh) (`--sft`, `--rl`, `--mlx`, `--cloud`, `--prod`, `--bridges`, `--all`) |

---

## How to Use This Repository

### Option A: General-Purpose Project Setup (`.agents/` Base Workflow)
From your target project root:

```bash
# 1. Copy the cross-agent root, active workflow directory, ignore rules, and PROJECT_BRAIN template
cp /path/to/my-workflow/AGENTS.md /path/to/my-workflow/CLAUDE.md ./
cp -RL /path/to/my-workflow/.agents ./
cp /path/to/my-workflow/.antigravityignore ./
cp /path/to/my-workflow/PROJECT_BRAIN.template.md ./PROJECT_BRAIN.md
# (Shipping/production repos only) Instantiate the production readiness checklist:
# mkdir -p docs && cp /path/to/my-workflow/docs/production.template.md ./docs/production.md

# 2. (Optional) Add mechanical doc/secret checks, context benchmark, extra stack skills, or plugins
mkdir -p ./harness/scripts
cp /path/to/my-workflow/harness/scripts/check-docs.mjs /path/to/my-workflow/harness/scripts/benchmark-context.md ./harness/scripts/
node ./harness/scripts/check-docs.mjs
cp -RL /path/to/my-workflow/skills-library/nextjs-best-practices ./.agents/skills/
mkdir -p ./.agents/plugins
cp -RL /path/to/my-workflow/plugins-library/vercel-plugin ./.agents/plugins/
```

*(Optional)* Copy `.agents/` runtime exclusions from `.gitignore` (`teamwork/`, `sentinel_*`, `handoffs/`, `BRIEFING.md`, `ORIGINAL_REQUEST.md`, `graphify-out/`) into your target project's `.gitignore`, then fill in **`PROJECT_BRAIN.md`** and update the placeholders in **`.agents/AGENTS.md`**:

| Placeholder | Example |
| :--- | :--- |
| `[PROJECT_NAME]` | `Acme Web App` |
| `[FRAMEWORK]` | `Next.js App Router` / `FastAPI` / `Go` |
| `[DATABASE]` | `PostgreSQL (Supabase)` / `SQLite` |
| `[STATE_MANAGEMENT]` | `Zustand` / `Redux Toolkit` / `N/A` |
| `[STYLING]` / `[UI_LIBRARY]` | `Tailwind CSS v4` / `shadcn/ui` |
| `[TEST_CMD]` / `[TYPECHECK_CMD]` | `npm run test` / `npm run type-check` |
| `[LINT_CMD]` / `[BUILD_CMD]` | `npm run lint` / `npm run build` |
| `[MIGRATIONS_DIR]` | `supabase/migrations` / `alembic/versions` |

### Option B: Domain Workflow Kits (One-Command Bootstrappers)
All bootstrappers perform **physical copies (`cp -RL`, zero symlinks)** and never overwrite an existing `PROJECT_BRAIN.md` (and most support `--dry-run` to preview changes first):

```bash
# Web / UI / Design / Clone
./design/bootstrap-design-overlay.sh --target /path/to/app --mode app --dry-run
./web/clone_design/scripts/bootstrap-clone-design.sh --target /path/to/clone --mode auto --install-clis

# Apple / Windows / Linux Desktop
./apple/init-apple-project.sh ~/Projects/MyApp ios duo watch
./windows/bootstrap-windows-project.sh --target /path/to/win-app --stack winui3 --macos-bridge
./linux/bootstrap-linux-project.sh --target /path/to/linux-app --stack gtk4

# Backend / Chatbot / Agents / Automation / Plugins
./backend/scripts/wire-backend.sh --target /path/to/api --client web
./chatbot/bootstrap-chatbot-project.sh --target /path/to/bot --stack ts-saas --omnichannel --evals
./smb-ai-agent/scripts/bootstrap-smb-agent.sh --target /path/to/smb --overlays whatsapp-chatwoot,crm-booking-payments
./enterprise-ai-agent/scripts/bootstrap-enterprise-agent.sh --target /path/to/ent --overlays durable-orchestration,identity-mcp-gateway,sandbox-isolation
./automate/scripts/bootstrap-automate.sh --target /path/to/auto --tools hermes,n8n,browser
./harness/bootstrap-harness.sh /path/to/harness --all
./plugin-builder/scaffold-plugin.sh /path/to/my-plugin --slug my-plugin

# Local LLMs & Model Fine-Tuning
./local-llm/bootstrap-local-llm.sh /path/to/local-app --runtimes --agents --rag
./llm-finetuning/bootstrap-finetune.sh /path/to/ft-repo --sft --rl --prod
```

- For **`web/`**: Copy `web/.agents/`, `web/AGENTS.md`, `web/DESIGN.template.md`, `web/PROJECT_BRAIN.web.template.md`, and `web/ci/` into your web project.
- For **`android-app/`**: Copy `android-app/.agents/`, `android-app/.antigravityignore`, and `android-app/PROJECT_BRAIN.template.md` into your Android project (see [`WEBSITE_TO_ANDROID_TASK.md`](android-app/WEBSITE_TO_ANDROID_TASK.md) to port a website).

### Option C: Combining Compatible Overlays
- **Full-Stack Web + Postgres RLS:** Start with `web/`, then run `./backend/scripts/wire-backend.sh --target <project> --client web`.
- **Anti-Slop Design Polish on Existing Apps:** Run `./design/bootstrap-design-overlay.sh --target <project> --mode landing --with-21st`.
- **Fine-Tuned Local/Enterprise Chatbot:** Bootstrap `chatbot/` or `local-llm/` and add `./llm-finetuning/bootstrap-finetune.sh <project> --mlx --bridges` (or `--sft --prod --bridges`).

---

## How the Base Cross-Agent Workflow Operates

### Loop Mode Pipeline (`.agents/rules/loop-mode.md`)
Non-trivial engineering tasks follow 5 gated phases:
1. **Phase 1 — Intention Gate & Pre-Edit Task Brief:** `brain-reader` reads `PROJECT_BRAIN.md` fresh (checking `.agents/handoffs/LATEST.md` commit SHA if present); `orchestrator` / `planner` produce an atomic plan + Pre-Edit Task Brief (repro, acceptance checks with >=1 failure path, invariants). **Halts and waits for `go`.**
2. **Phase 2 — UI Design Review (UI tasks only):** `design-agent` produces a design spec / Stitch output and updates `DESIGN.md`. **Halts for approval.**
3. **Phase 3 — Autonomous Implementation, Trace & QA:** Reproduce from the real entry point, trace only as far as needed, apply the smallest root-cause diff + regression test, enforce disjoint scopes for parallel workers, trigger risk-based independent review, and verify raw outputs.
4. **Phase 4 — Final Audit & Same-Diff Memory Hygiene:** `final-auditor` builds a Raw Evidence Ledger (with `Not Run & Why`, AI error-path checks, and strict claim labels) and updates `PROJECT_BRAIN.md` in the same diff.
5. **Phase 5 — Separated Release & Git Confirmation Gates (Mandatory):** Presents full diff and raw evidence, and **always halts** for separate explicit user approval before `git commit`, `git push`, deploy, DB migrations, paid APIs, or live-data tests.

### Workflow Triggers, Slash Commands (`/`), & Rules
Every skill under `.agents/skills/<name>/SKILL.md` is exposed in Antigravity IDE as `/<name>`.

#### Bundled Workspace `/` Commands (`.agents/skills/`)
| Command | Skill Path | What It Does |
| :--- | :--- | :--- |
| `/task` | `.agents/skills/task/SKILL.md` | Triggers the full Loop Mode pipeline (Brain Reader -> Plan -> `go` -> Subagents -> Final Audit -> Git Gate). |
| `/skip` | `.agents/skills/skip/SKILL.md` | Bypasses the multi-agent Loop Mode pipeline and executes directly as a solo developer (Git/security gates still apply). |
| `/growth` | `.agents/skills/growth/SKILL.md` | Runs `growth-manager` for social media & Website SEO missions (no code/DB edits). |
| `/graphify` | `.agents/skills/graphify/SKILL.md` | Builds, queries, or updates the `graphify-out/` codebase knowledge graph. |
| `/ponytail` | `.agents/skills/ponytail/SKILL.md` | Applies YAGNI / stdlib / minimal-diff discipline (`lite` / `full` / `ultra`). |
| `/ponytail-review` | `.agents/skills/ponytail-review/SKILL.md` | Reviews a diff exclusively for over-engineering and bloat. |
| `/ponytail-audit` | `.agents/skills/ponytail-audit/SKILL.md` | Scans the entire repository for code/dependency bloat to delete or simplify. |
| `/ponytail-debt` | `.agents/skills/ponytail-debt/SKILL.md` | Lists all `ponytail:` shortcut comments into a tracked debt ledger. |
| `/ponytail-gain` / `/ponytail-help` | `.agents/skills/ponytail-*/SKILL.md` | Shows Ponytail impact scoreboard / quick-reference commands. |

#### Built-In Antigravity IDE `/` Commands (Archived in `commands-library/`)
- `/swarm` (uses the built-in `swarm` plugin, also archived in `plugins-library/swarm/`)
- `/teamwork` (`commands-library/teamwork/SKILL.md`)
- `/plan`, `/grill-me`, `/goal`, `/boost`, `/learn`, `/compact`, `/schedule`, `/browser`, `/plugin`, `/automation`

#### Rules (`.agents/rules/`)
- **Ponytail (`full` mode, always-on):** Enforces tracing callers first, reusing existing code, the YAGNI -> stdlib -> native -> minimal-diff ladder, and preserving security/data-integrity checks.
- **Graphify (conditional):** Skipped for `<50k` LOC (default to `PROJECT_BRAIN.md` Feature & Coupling Index + `rg` + native LSP); for `50k–500k` LOC prefer native LSP / `ast-grep` and use `graphify` only for explicit multi-hop traces; for `>500k` LOC / monorepos enable nested `AGENTS.md` + graph/repo-map indexing.

### Core Agent Roster (17 Specialists)
| Category | Agents |
| :--- | :--- |
| **Planning & Context** | `brain-reader`, `orchestrator`, `planner`, `senior-reviewer` |
| **Design & Build** | `design-agent`, `dev-frontend`, `dev-backend`, `database-agent` |
| **Security & QA** | `auth-security`, `bug-hunter`, `test-writer`, `code-reviewer` |
| **Governance & Ops** | `final-auditor`, `system-monitor`, `usage-monitor`, `agent-manager`, `growth-manager` |
