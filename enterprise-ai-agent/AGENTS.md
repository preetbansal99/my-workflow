# Enterprise AI Agent — Engineering Contract (`AGENTS.md`)

Read `core/skills/` before generating code. All rules below are mandatory.

## Operational Invariants

1. **Dual-Principal Auth (`sub` + `act.sub`):** Ban static API keys and shared admin accounts. Enforce RFC 8693 token exchange (`sub` = human, `act.sub` = agent) + SPIFFE/SPIRE (or Entra Agent ID / Okta Token Vault + XAA). Zero token passthrough: validate `iss`, RFC 8707 `aud`, `exp`, and scopes.
2. **`user ∩ agent` External PDP & Out-of-Band HITL:** Enforce per-tool fail-closed PDP checks (OpenFGA, AWS Cedar, OPA, Cerbos, Permit). Require tamper-proof out-of-band HITL (CIBA, Temporal Signals, `withHuman`). Use CIMD over open DCR.
3. **Break the Lethal Trifecta:** Never combine private data + untrusted external content + external egress in one context without capability isolation (CaMeL pattern). Enforce ACS, NeMo Guardrails, LlamaFirewall/PromptGuard 2, and Presidio DLP.
4. **Architecture & Context-Rot Controls:** Separate lightweight reasoning loops (PydanticAI, OpenAI Agents SDK, Claude Agent SDK, Strands) from durable engines (Temporal, Restate, LangGraph Postgres). Cap active tools `<30` via `defer_loading: true` / Tool Search; reset/compact per sub-task; isolate exploration in subagents; ban shared mutable cross-agent memory (use typed message buses).
5. **Deterministic Verification:** Never trust agent self-reports. Verify via exit codes, DB state checks, and automated tests.
6. **Zero Raw Secrets & Supply-Chain Pinning:** Never expose raw secrets in sandboxes, model context, or logs. Pin all container images and packages by immutable `@sha256:...` digests and lockfile hashes.
7. **Pre-Execution WORM Audit & Compliance:** Emit hash-chained WORM audit receipts *before* mutating tool execution (SOC 2 / ISO 42001). Enforce EU AI Act Digital Omnibus (Art. 5 bans & Art. 50 active; Annex III High-Risk by Dec 2, 2027) and full-chain HIPAA BAAs.
8. **FinOps, ZDR & Gateway Semantics:** Above 300 RPS use compiled Go/Rust gateways (Bifrost, Agent Router, Kong 3.14, Portkey/Prisma AIRS, TrueFoundry, Bedrock/Foundry/Vertex). Enforce dual-layer budgets (gateway chargeback + `max_turns` & USD/run). Ban semantic caching on multi-turn/tool loops. Audit ZDR ("No Training" != ZDR; disable Batch/Files/Search/global endpoints). Return `503` (never `401`) on gateway auth-store failures.
9. **Telemetry & `pass^k` CI Gates:** Instrument OTel `semantic-conventions-genai` + Weaver `live-check` + 4-layer trace PII redaction. Gate PRs via `promptfoo`/`deepeval` + Wilson 95% CI floor; run nightly `inspect-ai` `pass^k` (`k=4..8`); calibrate cross-family LLM judges monthly via Cohen's kappa ($\kappa$).

## Hard 2025–2026 Deprecated & Supply-Chain Blocklist

### Blocked Archived / Sunset
- `microsoft/autogen` (archived Nov 20, 2026) & `microsoft/semantic-kernel`
- OpenAI Assistants API (sunset Aug 26, 2026 → use Responses API), `openai/swarm`, OpenAI Visual Agent Builder
- LangChain `AgentExecutor` / `create_react_agent` & Prefect `ControlFlow`
- `microsoft/graphrag` (maintenance mode), `daytonaio/daytona` OSS
- Protect AI `rebuff` & `llm-guard`; WhyLabs / `whylogs` / `LangKit`

### Blocked Protocols
- MCP HTTP+SSE (`2024-11-05`) → require Streamable HTTP (`2025-11-25` / `2026-07-28`)
- Open DCR → require CIMD; ban uncontainerized host `stdio` MCP servers

### Supply-Chain & Licensing Alerts
- **LiteLLM (Mar & Oct 2026 compromises):** Prefer Bifrost / Agent Router / Kong 3.14; if unavoidable, isolate egress and pin immutable `@sha256:...` image digests.
- **Microsoft Agent Framework PyPI (Nov 18, 2026 compromise):** Enforce strict SHA-256 hash-pinning (`--require-hashes`) and verified artifacts.
- **Licensing:** `langgraph-api` (Elastic 2.0), Restate (BSL 1.1), Mastra `ee/` & CrewAI Enterprise (commercial)—verify license compliance before deployment.
