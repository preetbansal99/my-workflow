# Rule: Deterministic Enforcement & Mechanical Gates

> Empirical rule: **"Never do in `AGENTS.md` what belongs in a hook, sandbox, or linter."** Prose prohibitions in system prompts fail roughly 38% of real long-horizon runs due to context drift, compaction loss, or persuasive tool outputs.

## 1. Move Invariants From Prose Into Code
Every safety, security, formatting, and architectural boundary MUST have a mechanical enforcement layer:

| Requirement | Unreliable Prose Approach | Deterministic Mechanical Gate |
| --- | --- | --- |
| Secret protection | "Do not print API keys or read `.env`" | OS/VM file blocklist + `aquaman` / Gondolin / OpenShell secret-brokering proxy (raw keys never enter sandbox) |
| Destructive commands | "Never `rm -rf` or `git push --force`" | `PreToolUse` / `can_use_tool` hook blocking/requiring explicit HITL approval |
| Domain / URL egress | "Only call approved docs domains" | MicroVM/proxy domain allowlist + TLS inspection (`createHttpHooks` / sandbox egress filter) |
| Code quality & types | "Write clean linted code" | Automated `typecheck`, `lint`, and unit tests executed automatically on edit/stop hooks |
| Schema & frontmatter | "Keep valid `SKILL.md` and MCP JSON" | CI/checkpoint schema validator failing fast before acceptance |

## 2. Failing-Only Check Injection
- Run deterministic linters, typechecks, and test gates outside the LLM prompt turn (in hooks or verification runners).
- When all checks pass, inject a compact 1-line confirmation (`checks: PASS (N tests)`).
- When a check fails, inject **ONLY the failing check name, exit code, and relevant failure slice** into the agent loop—never flood the context window with 500 lines of passing test output.
