# Enterprise AI Agent Blueprint

Production reference kit for regulated, multi-principal, cost-governed enterprise AI agents supporting both **Cloud-Native Managed** and **Sovereign VPC / Air-Gapped** deployments.

> Read [`AGENTS.md`](AGENTS.md) first—it defines the mandatory operational invariants and the 2025–2026 deprecated & supply-chain blocklist enforced across `core/` and all `overlays/`. (`CLAUDE.md` delegates directly via `follow @AGENTS.md`.)

---

## Quickstart: Cloud-Native vs. Sovereign VPC

### Option A: Cloud-Native Managed
Best when running on AWS, Azure, or GCP with enterprise IdPs and managed model endpoints.

- **Reasoning & Durability:** PydanticAI / OpenAI Agents SDK (Responses API) / Claude Agent SDK / Strands Agents inside **Temporal** or **LangGraph Postgres**
- **Models & Gateway:** **AWS Bedrock**, **Azure AI Foundry**, or **Google Cloud Vertex AI** over **PrivateLink / Private Service Connect** + **Kong 3.14 / Portkey / Agent Router**
- **Identity & Policy:** **Entra Agent ID** or **Okta Token Vault + XAA** (`sub` + `act.sub` via RFC 8693) + **AWS Cedar / OpenFGA / Permit**
- **Bootstrap:**
  ```bash
  ./scripts/bootstrap-enterprise-agent.sh \
    --target ../acme-enterprise-agent \
    --overlays durable-orchestration,identity-mcp-gateway,compliance-governance
  ```

### Option B: Sovereign VPC / Self-Hosted
Best for FinServ, Healthcare (HIPAA), Defense, EU Sovereign, or strict data-residency workloads.

- **Inference & Gateway:** Self-hosted **vLLM / SGLang** behind **Maxim Bifrost** or **Agent Router** (compiled Go/Rust, `>300 RPS`) with strict ZDR & regional pinning
- **Identity & Isolation:** **SPIFFE / SPIRE** workload SVIDs, **OPA / Cerbos** PDP, **gVisor / Kata / Firecracker** sandboxes (`sandbox-isolation`), and **k8s-gitops-sre** (Cilium + ArgoCD + Sealed/External Secrets)
- **Bootstrap:**
  ```bash
  ./scripts/bootstrap-enterprise-agent.sh \
    --target ../sovereign-vpc-agent \
    --overlays durable-orchestration,identity-mcp-gateway,permission-aware-rag,sandbox-isolation,compliance-governance,k8s-gitops-sre
  ```

---

## 10-Track Enterprise Stack Summary

| # | Track | Core Components & Controls |
| --- | --- | --- |
| **1** | **Reasoning Loops** | PydanticAI, OpenAI Agents SDK (Responses API), Claude Agent SDK, Strands; `<30` active tools via `defer_loading: true`; subagent exploration; typed message buses |
| **2** | **Durable Execution** | Temporal, Restate (BSL 1.1 check), LangGraph Postgres; replay-safe Activities/Steps, saga compensation, deterministic exit-code/DB verification |
| **3** | **Identity & Delegation** | RFC 8693 Token Exchange (`sub` + `act.sub`), SPIFFE/SPIRE, Entra Agent ID, Okta Token Vault + XAA, RFC 8707 `aud`, zero static keys or token passthrough |
| **4** | **AuthZ & Out-of-Band HITL** | Fail-closed per-tool PDP (`user ∩ agent` via OpenFGA, Cedar, OPA, Cerbos, Permit), CIMD over open DCR, CIBA / Temporal Signals / `withHuman` |
| **5** | **Security & Guardrails** | OWASP ASI01–ASI10 & AST10, Lethal Trifecta break (CaMeL), Microsoft ACS, NVIDIA NeMo Guardrails, Meta LlamaFirewall / PromptGuard 2, Presidio DLP |
| **6** | **MCP & Tool Gateway** | Streamable HTTP (`2025-11-25` / `2026-07-28`), CIMD + PKCE, containerized tool sandboxes (no host `stdio`), schema validation |
| **7** | **FinOps & AI Gateway** | Compiled Go/Rust gateways (`>300 RPS`: Bifrost, Agent Router, Kong 3.14), dual-layer budgets, provider prompt caching (no semantic cache on loops), ZDR audit, `503` on auth-store errors |
| **8** | **Permission-Aware RAG** | Document-ACL / ReBAC-filtered hybrid retrieval, taint-tagged chunks, no shared mutable cross-agent memory |
| **9** | **Observability & Evals** | OTel `semantic-conventions-genai` + Weaver `live-check`, 4-layer trace PII redaction, PR `promptfoo`/`deepeval` + Wilson 95% CI, nightly `inspect-ai` `pass^k` (`k=4..8`), monthly Cohen's $\kappa$ judge calibration |
| **10** | **Compliance & K8s/GitOps SRE** | Pre-execution hash-chained WORM audit logs (SOC 2 / ISO 42001), EU AI Act Digital Omnibus (Art. 5/50 active; Annex III Dec 2, 2027), HIPAA full-chain BAAs, SHA-256 pinned GitOps |

---

## 6-Overlay Selection Matrix

`core/` is always included; select overlays matching your architecture and compliance scope:

| Overlay | Path | Select When | Key Controls Included |
| --- | --- | --- | --- |
| **Durable Orchestration** | `overlays/durable-orchestration/` | Multi-step, long-running, or HITL workflows | Temporal / Restate / LangGraph Postgres workers, saga compensation, deterministic Activity boundaries |
| **Identity & MCP Gateway** | `overlays/identity-mcp-gateway/` | Tool/MCP calls across users, teams, or SaaS | RFC 8693 `sub`+`act.sub`, SPIFFE/SPIRE, CIMD, Streamable HTTP MCP, fail-closed PDP (`user ∩ agent`), CIBA HITL |
| **Permission-Aware RAG** | `overlays/permission-aware-rag/` | Enterprise corpus search with row/doc ACLs | ReBAC/OpenFGA pre/post-filter retrieval, Presidio ingestion DLP, provenance & taint tagging |
| **Sandbox Isolation** | `overlays/sandbox-isolation/` | Code execution, browser, or untrusted file parsing | Ephemeral microVM/gVisor/Kata sandboxes, zero raw secrets, CaMeL quarantine, Cilium egress allowlists |
| **Compliance & Governance** | `overlays/compliance-governance/` | SOC 2, ISO 42001, HIPAA, or EU AI Act workloads | Pre-execution hash-chained WORM receipts, ZDR verification, full-chain BAA checklist, EU AI Act Annex III readiness |
| **K8s & GitOps SRE** | `overlays/k8s-gitops-sre/` | Production Kubernetes & sovereign VPC operations | SHA-256 digest pinning, PrivateLink/PSC, vLLM/SGLang routing, OTel Collector `redactionprocessor`, `503` gateway circuit breakers |

---

## `scripts/bootstrap-enterprise-agent.sh` Usage Examples

`bootstrap-enterprise-agent.sh` copies (`cp -RL`, zero symlinks) `AGENTS.md`, `CLAUDE.md`, `core/`, and your selected overlays into a target repository and scaffolds a tailored `.env.example`.

```bash
# 1. Interactive mode (prompts for target directory and overlays in a TTY)
./scripts/bootstrap-enterprise-agent.sh

# 2. Core governance & skills only (no overlays)
./scripts/bootstrap-enterprise-agent.sh \
  --target ../my-agent-repo \
  --overlays none

# 3. Cloud-native regulated workflow (durable + identity/MCP + compliance)
./scripts/bootstrap-enterprise-agent.sh \
  --target ../finserv-agent \
  --overlays durable-orchestration,identity-mcp-gateway,compliance-governance

# 4. Full Sovereign VPC production stack (all 6 overlays)
./scripts/bootstrap-enterprise-agent.sh \
  --target ../sovereign-enterprise-agent \
  --overlays durable-orchestration,identity-mcp-gateway,permission-aware-rag,sandbox-isolation,compliance-governance,k8s-gitops-sre
```
