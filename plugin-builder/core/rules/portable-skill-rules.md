# Rule: Portable Cross-Harness Skill Authoring

> Follow the Agent Skills specification so every `SKILL.md` loads cleanly across Claude Code, Codex CLI, Gemini CLI & Web, Antigravity, OpenCode, Pi, Cursor, Copilot, Hermes, OpenClaw, and Cherry Studio.

## 1. File Naming & Progressive Structure
- Filename MUST be uppercase **`SKILL.md`** inside **`skills/<slug>/SKILL.md`** (`<slug>`: lowercase `a-z0-9-`, matching folder name).
- Keep **`SKILL.md` strictly under 500 lines** (ideally 100–250 lines). Offload detailed API docs, schemas, and scripts to subdirectories:
  - `references/` — on-demand reference docs
  - `scripts/` — POSIX shell / Python / Node helper scripts (clean exit codes, zero interactive TTY prompts)
  - `assets/` — templates, diagrams, schemas

## 2. Minimal YAML Frontmatter + Optional Harness Namespacing
Keep top-level YAML frontmatter portable and valid across strict parsers:

```yaml
---
name: my-plugin-skill
description: "Concise trigger-focused description of when and why an agent loads this skill."
metadata:
  hermes:
    version: "1.0.0"
  openclaw:
    requires_bins: ["my-cli"]
    requires_env: ["MY_API_KEY"]
---
```

- **Always include** non-empty `name` and `description`.
- Put harness-specific hints (`requires_bins`, runtime tags, icons) strictly under **`metadata.hermes`**, **`metadata.openclaw`**, or companion files like `agents/openai.yaml` rather than inventing proprietary top-level YAML keys that fail strict validators.

## 3. Zero Harness-Specific Tool Names in Shared Prose
- **NEVER mention private harness tool identifiers** (`TodoWrite`, `MultiEdit`, `Task`, `Read`, `Bash`, `apply_patch`, `run_command`, `invoke_subagent`) inside shared `SKILL.md` instructions.
- Express workflow steps using **portable generic intent**:
  - Bad: *"Call `TodoWrite` then dispatch a `Task` subagent using `Read`."*
  - Good: *"Track checklist progress, inspect relevant files in range, and delegate isolated verification subtasks when supported by the host."*
- That ensures identical execution across Claude Code, Codex (`apply_patch`), Hermes (`todo`, `delegate_task`, `read_file`), OpenClaw, Gemini CLI, and Antigravity.
