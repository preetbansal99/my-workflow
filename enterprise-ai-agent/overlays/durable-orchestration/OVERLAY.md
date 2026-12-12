# Overlay: Durable Orchestration & Multi-Hour HITL

Enterprise execution plane guidance for long-running, auditable, resumable AI agent workflows with strict licensing hygiene and tamper-resistant Human-in-the-Loop (HITL) pause/resume gates.

---

## 1. Orchestration Engine Decision Matrix

Choose the orchestration runtime based on replay determinism, state duration, cloud residency, and licensing constraints:

| Criterion | **Temporal + PydanticAI / OpenAI / Claude SDK** | **LangGraph (MIT OSS) + Postgres Checkpointer** | **Restate (`BSL 1.1`)** | **Google ADK 2.0 / AWS Strands + Bedrock AgentCore** |
|---|---|---|---|---|
| **Execution Guarantee** | Strict **event-sourced deterministic replay**; survives pod crashes, deploys, and multi-month pauses | Checkpoint-per-superstep state machine (`langgraph-checkpoint-postgres`); resumes from latest superstep | Durable execution via append-only journal & Virtual Objects; deterministic side-effect memoization | Cloud-managed session/runtime state on Vertex AI Agent Engine or AWS Bedrock AgentCore |
| **Max Practical Pause** | Days to **months/years** (Timers, Signals, Updates with zero pinned worker RAM) | Hours to **weeks** (Postgres `checkpoints` + `checkpoint_writes`; worker exits on `interrupt()`) | Hours to **months** (Durable Promises & Awakeables with zero pinned compute) | Session TTL / cloud provider limits (check regional retention quotas) |
| **Multi-Agent / Cyclic Graphs** | Explicit parent/child Workflows & Activities; clean saga compensation | Native cyclic graph DSL (`StateGraph`), conditional edges, subgraphs | Service-to-service RPC + Virtual Object single-writer concurrency | Native hierarchical / A2A multi-agent delegation |
| **Best Fit** | Regulated finance, procurement, ERP mutations, multi-system compensating sagas | Self-hosted cyclic research/coding/triage agents with existing Postgres ops | Teams wanting Temporal-like durability without Temporal Server + Cassandra/ES cluster ops | GCP-first or AWS-first enterprises standardizing on managed IAM/VPC microVM runtimes |
| **Primary Trade-off** | Strict determinism rules inside workflow code (no raw `datetime.now()`, random, or direct I/O in workflow thread) | No built-in distributed saga timer/cron engine unless paired with external queue/scheduler | `BSL 1.1` source-available license restrictions; newer ecosystem than Temporal | Cloud lock-in; limited portability across air-gapped or multi-cloud Kubernetes clusters |

### Selection Rule of Thumb
1. **Regulated / Financial / Multi-System Mutations:** Default to **Temporal** + **PydanticAI** (or **OpenAI Agents SDK** / **Claude Agent SDK**) inside Temporal Activities so every LLM turn and tool call is idempotent, retry-bounded, and deterministically replayable.
2. **Self-Hosted Cyclic Agent Graphs on Standard Postgres:** Use **LangGraph Core (`MIT`)** + **`langgraph-checkpoint-postgres` (`MIT`)** behind your own FastAPI/Go API service.
3. **Lightweight Durable Execution (Single-Binary Ops):** Use **Restate** *only* after Legal clears `BSL 1.1` terms for internal enterprise use.
4. **Managed Cloud-Native:** Use **Google ADK 2.0** (Vertex AI) or **AWS Strands Agents + Bedrock AgentCore** when data residency and IAM boundaries dictate zero self-managed orchestration control planes.

---

## 2. Enterprise Licensing Traps (Mandatory Procurement Gate)

Never assume an "open-source AI framework" is permissively licensed end-to-end. Commercial enterprise packs frequently sit inside the same monorepo or PyPI/npm namespace under restrictive licenses:

| Package / Component | Core OSS License | Licensing Trap / Commercial Boundary | Enterprise Mitigation |
|---|---|---|---|
| **LangGraph** | `langgraph` core & checkpointers: **MIT** | **`langgraph-api` / LangGraph Server / LangGraph Platform**: **Elastic License 2.0 (ELv2)** — prohibits offering as a managed/hosted service and restricts self-hosted enterprise control plane features without a commercial license. | Build your own FastAPI/Node HTTP wrapper around `langgraph` (`MIT`) + `langgraph-checkpoint-postgres` (`MIT`), or procure an enterprise LangSmith/LangGraph license. |
| **Restate** | SDKs: **MIT** | **Restate Server**: **BSL 1.1** (converts to Apache-2.0 after the BSL change date) — restricts production multi-tenant managed-service offerings to external third parties. | Legal sign-off required if external customers trigger or host Restate instances; safe for internal back-office workloads once approved. |
| **Mastra** | Core packages: **MIT** / **Apache-2.0** | **`ee/` directory (Enterprise Edition)**: **Commercial / Proprietary** (SSO, RBAC, enterprise audit logs, multi-tenant control plane). | Exclude `ee/` modules in CI license checks unless a Mastra Enterprise agreement is executed. |
| **CrewAI** | `crewai` OSS: **MIT** | **CrewAI Enterprise / AMP Suite**: **Commercial SaaS / Proprietary** control plane, triggers, and RBAC integrations. | Pin `crewai` OSS only or obtain commercial procurement approval; block unapproved telemetry/phone-home calls in egress proxy. |

**CI Enforcement:** Run `syft` + license policy gates (`FOSSA` / `ort` / `pip-licenses` / `license-checker`) on every PR and fail builds introducing `ELv2`, `BSL-1.1`, `SSPL`, or proprietary `ee/` packages without an explicit Legal waiver ID.

---

## 3. Durable Multi-Hour HITL Pause & Resume

Human approvals routinely take **hours to days** (timezone shifts, dual-control sign-off, finance review). **Never** hold an HTTP request, WebSocket, or worker thread open waiting for a human.

### Pattern A: LangGraph `interrupt()` + Postgres Checkpointer (`MIT`)
1. Before executing a high-risk tool, invoke `decision = interrupt(approval_payload)` inside the graph node.
2. LangGraph serializes the full `StateSnapshot` to Postgres (`checkpoints` table) and exits the worker immediately (zero memory/compute pinned while waiting).
3. An out-of-band approval service renders the canonical payload (`overlays/durable-orchestration/hitl-approval-contract.json`), collects a cryptographic signature (`signed_receipt`), and verifies the payload hash.
4. On receipt, your API service invokes `graph.invoke(Command(resume=signed_receipt), config={"configurable": {"thread_id": thread_id}})`.
5. The node re-runs from the top of the interrupted node—**keep all side effects strictly after `interrupt()`** and verify `signed_receipt.bound_payload_sha256` before calling the downstream tool.

### Pattern B: Temporal Signals, Updates & Escalation Timers
1. Workflow constructs an immutable `ApprovalRequest` (`payload_sha256`, `nonce`, `expires_at`) and emits it via an idempotent notification Activity (Slack/Teams/Jira/ServiceNow).
2. Workflow executes `await workflow.wait_condition(lambda: self.receipt is not None or self.expired, timeout=timedelta(hours=24))`.
3. While paused, the Temporal worker holds **zero memory**—state lives durably in Temporal event history.
4. Approver submits a signed receipt via **Temporal Update** (preferred for synchronous validation error feedback to the approval UI) or **Signal**.
5. If `timeout` fires first, a deterministic escalation path notifies the backup approver or cleanly marks the request `EXPIRED` and runs compensating actions.

### Pattern C: `withHuman` / Agentic Approval Protocol (AAP) / Restate Awakeables
1. Wrapper `withHuman(toolCall, policy)` generates a durable `awakeable_id` (Restate) or AAP correlation token and stores the `ApprovalRequest` hash in the approval ledger.
2. Execution yields immediately without re-executing upstream LLM reasoning steps.
3. Approval UI resolves the awakeable/callback endpoint with the signed `hitl-approval-contract.json` receipt.
4. Downstream tool executor acts as a Policy Enforcement Point (PEP) verifying signature, `nonce` single-use, `expires_at`, separation of duties (`approver_sub != initiator_sub`), and exact `SHA-256(JCS(args))` match.

---

## 4. Non-Negotiable HITL Invariants

1. **Bind Approvals to Canonical Argument Hashes:** Approving "Send wire transfer" is insufficient; the signature MUST bind `SHA-256(JCS(tool_name + canonical_args + tenant_id + amount))` so prompt injection or race conditions cannot swap parameters post-approval.
2. **Enforce Separation of Duties:** `approver_sub` MUST NOT equal `initiator_sub` or `agent_spiffe_id` for `HIGH` / `CRITICAL` risk tiers.
3. **Single-Use Nonces & TTL:** Every approval receipt expires (`expires_at`) and is consumed atomically via `idempotency_key` + `nonce` in Postgres/Redis to defeat replay attacks.
4. **Side-Effect Ordering:** In LangGraph, never place external API calls *before* `interrupt()` in the same node; on resume, the node replays from its entry point.

---

## 5. Required Environment Variables

```env
ORCHESTRATION_ENGINE=temporal
TEMPORAL_ADDRESS=temporal.platform.svc.cluster.local:7233
TEMPORAL_NAMESPACE=enterprise-agents-prod
TEMPORAL_TASK_QUEUE=agent-workflows
TEMPORAL_TLS_CERT_PATH=/var/run/spire/svid.pem
TEMPORAL_TLS_KEY_PATH=/var/run/spire/svid.key
LANGGRAPH_CHECKPOINT_POSTGRES_URI=
HITL_APPROVAL_SIGNING_JWKS_URL=
HITL_APPROVAL_DEFAULT_TTL_SECONDS=14400
HITL_REQUIRE_DUAL_APPROVAL_USD=10000
```
