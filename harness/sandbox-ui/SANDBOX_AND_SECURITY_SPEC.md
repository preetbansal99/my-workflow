# Sandbox, Secret Brokering & Security Specification

> Enforce security boundaries mechanically outside the LLM context window.

## 1. Sandbox Decision Matrix

| Environment | Recommended Runtimes | Strengths & Isolation Boundary |
| --- | --- | --- |
| **macOS Apple Silicon (Local)** | **`apple/container`**, **`superradcompany/microsandbox`**, **`earendil-works/gondolin`**, **`anthropics/sandbox-runtime`** (`srt`) | Hardware VM / Seatbelt filesystem+network isolation; `gondolin` exposes `createHttpHooks` for egress & secrets |
| **Cloud / Server Scale** | **`e2b-dev/e2b`**, **`opensandbox-group/OpenSandbox`**, **`ai-openshell/openshell`** | Firecracker / container microVMs with sub-second snapshot restore + TLS vault mediation |
| **Code-Mode Micro-Sandbox** | **`pydantic/monty`** | Pure-Rust restricted Python subset for safe, sub-millisecond tool composition |

**Security Warnings (2026 Baseline):**
- **NEVER run hostile or untrusted LLM-generated code in Pyodide (in-browser/host Wasm memory limits) or bare Deno without OS/microVM containment.** Use `pydantic/monty` for strict pure-Python DSL execution or full microVM isolation (`e2b`, `gondolin`, `OpenSandbox`).
- **Avoid `daytonaio/daytona` as an assumed OSS sandbox dependency:** Daytona's open-source offering went private/commercial as of June 2026; standardize on `e2b`, `OpenSandbox`, `openshell`, or `apple/container` / `microsandbox`.

## 2. Zero-Raw-Key Secret Brokering
Raw API keys, OAuth tokens, and database passwords MUST NEVER appear inside the sandbox environment (`env`), filesystem, or LLM prompt context:
- **`tech4242/aquaman`:** Capability/credential broker proxy translating opaque handles into authenticated upstream requests outside the agent container.
- **Gondolin `createHttpHooks`:** Rewrite outbound HTTP headers on allowed domains only inside the host proxy layer.
- **OpenShell TLS Vault:** Terminate egress TLS at the sandbox boundary and inject short-lived tenant credentials solely for explicitly allowlisted endpoints.

## 3. HITL Hooks & Least Privilege
- **`PreToolUse` / `can_use_tool` Gates:** Intercept every tool call before execution to block banned patterns, enforce path confinement, and pause for human confirmation on state-changing/external actions (**`humanlayer/humanlayer`**, **`karanb192/mcp-least-privilege`**).
- **Prompt Injection Containment:** Inspect untrusted retrieved text & tool outputs using **`meta-llama/PurpleLlama`** (**LlamaFirewall** / Prompt Guard 2) or separate data vs. control flow cleanly via **`google-research/camel-prompt-injection` (CaMeL)** capability tracking. Pair with **`owasp-security`**, **`claude-mcp-sentinel`**, **`prompt-injection-tester`**, and **`owasp-llm-top10-audit`**.

## 4. Durable Agent Execution
For workflows that wait hours on human approvals or external webhooks (avoid double-charging or lost mid-flight state):
- TypeScript: **`restatedev/agent`** (`restate-agent` / `restate-gen-sdk` — journaled retries & serverless HITL suspend).
- Python / Polyglot: **`dbos-inc/dbos-transact-py`**, **`pydantic/pydantic-ai`**, or **`temporalio/temporal`**.
