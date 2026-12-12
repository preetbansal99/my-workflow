---
name: enterprise-agent-architecture
description: Separate lightweight reasoning loops from durable execution engines, enforce context-rot controls (<30 active tools via defer_loading, isolated subagents, typed message buses), and require deterministic verification.
---

# Enterprise Agent Architecture

Production enterprise agents fail when stochastic LLM reasoning loops are fused directly into durable state machines, bloated with 50+ active tool schemas, or trusted to self-report completion. Enforce strict separation of concerns across reasoning, durability, context boundaries, and verification.

## 1. Reasoning Loops vs. Durable Execution Engines

Never run unbounded agent loops directly inside HTTP handlers or raw workflow replay paths. Split the architecture into two distinct layers:

| Layer | Responsibility | Approved 2026 Stack | Rules |
| --- | --- | --- | --- |
| **Lightweight Reasoning Loop** | Bounded single-turn or short-horizon planning, tool selection, structured extraction | **PydanticAI**, **OpenAI Agents SDK** (Responses API), **Claude Agent SDK**, **AWS Strands Agents** | Stateless per step; bounded `max_turns` & USD/token cap; executes *inside* a durable Activity/Step. |
| **Durable Execution Engine** | Crash replay, retries, timers, long-running waits, saga compensation, HITL suspension | **Temporal**, **Restate** (note BSL 1.1), **LangGraph Postgres** (OSS MIT; avoid commercial `langgraph-api` Elastic 2.0 unless licensed) | Owns state checkpoints, idempotency keys, and out-of-band pause/resume. Never place non-deterministic LLM calls outside replay-safe Activities/Steps. |

### Execution Boundary Rules
1. **Wrap every LLM call and tool call in a durable Activity / Step** with explicit timeouts, retry policies (non-retryable on `4xx` policy/auth denials), and idempotency keys.
2. **Externalize state** to Postgres/Temporal/Restate—never hold workflow state only in process RAM or LLM conversation history.
3. **Avoid blocked legacy frameworks:** Do not use `microsoft/autogen` (archived Nov 20, 2026), `microsoft/semantic-kernel`, OpenAI Assistants API (sunset Aug 26, 2026), `openai/swarm`, OpenAI Visual Agent Builder, LangChain `AgentExecutor` / `create_react_agent`, or Prefect `ControlFlow`.

## 2. Context-Rot Controls

Long, polluted context windows degrade tool-calling accuracy, cause goal drift, and multiply prompt costs. Enforce four mandatory controls:

1. **Reset or compact sessions per sub-task:** Never carry raw multi-hour exploration transcripts into execution phases. Compact completed sub-tasks into minimal typed artifacts (JSON state + summary) and start a clean session for the next phase.
2. **Isolate exploration in subagents:** Delegate broad code search, log triage, and document discovery to read-only, short-lived subagents that return bounded, structured findings to the parent planner.
3. **Cap active tools `< 30` via `defer_loading: true` / Tool Search:** Keep active tool definitions in the model's context under 30 (target `<= 15–20`). Mark specialty/long-tail tools with `defer_loading: true` and expose a deterministic Tool Search / discovery index so schemas are loaded only on demand.
4. **Ban shared mutable cross-agent memory:** Agents MUST NOT read/write a shared, unvalidated mutable scratchpad or shared vector memory pool for coordination. Pass immutable, schema-validated payloads over **typed message buses** (e.g., Temporal Signals/Updates, Kafka/NATS with JSON Schema/Protobuf, or typed handoff contracts).

## 3. Deterministic Verification

LLMs optimize for plausible completion text, not ground-truth correctness. **Never trust agent self-reports** ("tests passed", "record updated", "deployed cleanly").

Every mutating workflow step MUST pass deterministic post-conditions in application/workflow code:
- **Process & CLI checks:** Assert non-zero exit codes, structured stdout/stderr parsers, and schema validators (`pydantic`, `zod`).
- **Database & API state checks:** Query authoritative DB rows, transaction receipts, or downstream API `GET` state after mutation to confirm expected post-state.
- **Automated tests & static gates:** Require real test-runner output, typecheck/lint pass, and contract assertions before advancing workflow state or closing a task.
