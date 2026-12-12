# Rule: Cache-Stable Agent Loop & Steering Architecture

> Optimize for a single predictable loop with minimal moving primitives rather than bespoke orchestration sprawl.

## 1. Single Loop + 5–7 Core Primitives
- Start every harness with **one primary agent loop** equipped with 5–7 orthogonal primitives:
  1. `read` (range-bounded file/resource inspection)
  2. `write` (file creation / controlled overwrite)
  3. `edit` (exact surgical replacement)
  4. `bash` (sandboxed command execution)
  5. `search` (fast ripgrep/AST/code lookup)
  6. `task` / `subagent` (isolated child context delegation)
  7. `skill` (on-demand progressive `SKILL.md` loader)
- Specialized capabilities (code review, marketing copy, deep research, gateway ops) execute via **mode flags**, **`SKILL.md` trigger loads**, or **subagents**—never by rebuilding custom loops per mode.

## 2. Mode Switching Without Cache Invalidation
- **NEVER edit system prompt text or dynamically inject/remove tool JSON schemas mid-conversation.** Doing so destroys KV/prefix cache hit rates across providers.
- Expose stable top-level tools (`skill`, `task`, `mcp_discover` / `code_exec`) at the fixed prefix; pass domain expertise and dynamic workflows into the conversation stream or into freshly spawned subagents.

## 3. Failed Traces & Bulky Output Handling
- **Keep failed tool traces in context** (syntax errors, failing test lines, exit codes) so the model learns from real feedback instead of repeating identical mistakes.
- **Offload outputs `> 4KB`** (large logs, build outputs, huge API payloads, test dumps) to a session scratch directory on disk and inject ONLY a concise head/tail preview + the exact file path pointer back into context.

## 4. Steering, Queues & Branching Sessions (Pi Pattern)
- **`steer()` queue:** Allow the user or watchdog hook to inject high-priority corrective steering between tool calls without tearing down the entire turn or losing state.
- **`followUp()` queue:** Allow queued follow-up tasks to execute seamlessly right after the current run reaches a clean stop condition.
- **Branching Tree Sessions:** Store session turns as an append-only DAG/tree (`parent_id -> entry_id` JSONL) so side explorations, retries, and alternative branches never clobber the main trunk.
