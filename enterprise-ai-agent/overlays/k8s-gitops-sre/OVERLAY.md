# Overlay: Kubernetes GitOps, Inference Security & SRE Operations

Production platform engineering standards for running enterprise AI agents on Kubernetes with Argo CD GitOps, KEDA `>=2.20` autoscaling, DRA GPU/CPU isolation, graceful checkpointed drain, `PROMPTPEEK` mitigation, KMS `tmpfs` envelope encryption, Backstage cataloging, probabilistic SLOs, and a sub-15-minute external kill-switch.

---

## 1. GitOps Topology & Autoscaling (`Argo CD` + `KEDA >=2.20`)

### Argo CD App-of-Apps
Structure cluster delivery into two signed GitOps layers with branch protection and commit-signature verification:
1. **`platform-apps` (Root App-of-Apps):** Manages cluster primitives (`argo-cd`, `spire`, `keda`, `agentgateway`, `kubernetes-sigs/agent-sandbox`, `openfga`, `nvidia-dra-driver`).
2. **`agent-workloads` (Tenant/Domain App-of-Apps):** Each agent deploys via an isolated `Application` / `ApplicationSet` synced to its own namespace, `ServiceAccount`, `NetworkPolicy`, and `catalog-info.yaml`.

### KEDA `>=2.20` Queue & Session Scaling
Scale agent workers on real work queues (Temporal Task Queue lag, Kafka consumer lag, Redis active sessions, or Prometheus active-run gauge) rather than naive CPU utilization:
- Require **KEDA `>= 2.20`** for improved Prometheus/gRPC scaler resilience and scaled-job lifecycle handling.
- Set a warm `minReplicaCount` for latency-sensitive customer agents and a **hard `maxReplicaCount` ceiling** aligned with token/GPU spend caps so runaway loops cannot trigger unbounded cloud spend.

---

## 2. Node Pool Separation, K8s DRA & Stateful Session Drain

### GPU / CPU Pool Separation with K8s DRA + `safe-to-evict: "false"`
- **Inference Pool (GPU Nodes):** Runs `vLLM` / `SGLang` / `PromptGuard 2` / NLI verifiers. Schedule accelerators using **Kubernetes Dynamic Resource Allocation (DRA)** (`ResourceClaim` / `ResourceClaimTemplate`) for clean multi-GPU and fractional GPU partitioning.
- **Orchestrator Pool (CPU Nodes):** Runs Temporal workers, LangGraph services, MCP gateways, and OpenFGA.
- **Sandbox Pool (Isolated KVM / gVisor Nodes):** Dedicated tainted nodes (`dedicated=agent-sandbox:NoSchedule`) for `Kata v4.3.0+` or `gVisor`.
- **Eviction Protection:** Annotate active stateful agent orchestrator pods and GPU inference pods with:
  ```yaml
  cluster-autoscaler.kubernetes.io/safe-to-evict: "false"
  ```
  and configure `PodDisruptionBudget` (`minAvailable`) so cluster-autoscaler scale-down never terminates mid-flight streaming turns or uncheckpointed tool loops.

### PID-1 Graceful Session Drain (`preStop` + `terminationGracePeriodSeconds` + Postgres Checkpointing)
1. **PID-1 Signal Handling:** Run workers under `tini` / `dumb-init` (or native Python/Node SIGTERM handler) so Kubernetes `SIGTERM` reaches the agent runtime immediately instead of being swallowed by a shell wrapper.
2. **`preStop` Hook (5–10s):** Sleep briefly in `lifecycle.preStop` while readiness flips `NotReady` so Ingress/Envoy endpoints drain before refusing new connections.
3. **`terminationGracePeriodSeconds: 240`:** Allow active LLM streams and tool steps to reach a clean superstep boundary.
4. **Postgres Checkpointing on `SIGTERM`:** On receiving `SIGTERM`, stop accepting new turns, flush the current LangGraph/Temporal checkpoint state to Postgres (`langgraph-checkpoint-postgres` / Temporal event queue), and exit `0` so another pod resumes seamlessly.

---

## 3. Inference Side-Channel & Memory Encryption Controls

### vLLM `cache_salt` Against `PROMPTPEEK`
Shared prefix/KV caching across tenants exposes timing and cache-hit side channels (`PROMPTPEEK` attacks) that can leak whether another tenant's confidential system prompt or RAG document is resident in GPU KV cache.
- **Mandatory Control:** On every vLLM / inference gateway request, inject a **cryptographic per-tenant `cache_salt`** (e.g., `HMAC-SHA256(cluster_salt_key, tenant_id + ":" + acl_epoch)`).
- Never share prefix-cache namespaces across different `tenant_id`s or security classifications.

### Per-Tenant KMS Envelope Encryption via `tmpfs`
- Unwrap tenant Data Encryption Keys (DEKs) from Cloud KMS / HashiCorp Vault Transit on startup or session start.
- Store unwrapped DEKs and transient decrypted session buffers **exclusively in memory-backed `tmpfs`** (`emptyDir: { medium: Memory, sizeLimit: 64Mi }`)—**never** persist DEKs or plaintext tenant payloads to node root disk, container layers, or unencrypted EBS volumes.

---

## 4. Service Catalog, Shadow-AI Containment & Probabilistic SLOs

### Backstage (`Showcall/agent-catalog`) Registration
Every production agent MUST ship a `catalog-info.yaml` registered in Backstage (`Showcall/agent-catalog`) declaring:
- `owner` (SRE & Product team), `lifecycle: production`, `riskTier`
- `spiffeId`, `mcpDependencies`, `ragTier`
- `sloTargets` and the **external `killSwitchEndpoint`**.

### 14-Day Shadow-AI Containment Workflow
1. **Detect (Day 0–2):** Egress proxy, DNS logs, and CASB flag unapproved outbound traffic to public LLM APIs (`api.openai.com`, `api.anthropic.com`, `generativelanguage.googleapis.com`) or rogue MCP endpoints.
2. **Quarantine / Onboard (Day 3–13):** Engage business unit owner; migrate workload onto the enterprise AI/MCP Gateway (ZDR, Presidio DLP, OBO auth, Backstage registration).
3. **Hard Block (Day 14):** Automatically revoke unapproved egress exceptions at Day 14—zero permanent shadow-AI exemptions.

### Probabilistic SLOs (Alerting & Error Budgets)

| SLO Metric | Target (Reference) | Burn-Rate / Circuit Action |
|---|---|---|
| **TTFT (Time to First Token, p95)** | `<= 1.8s` | Page SRE if 5m p95 `> 3.5s`; shed non-critical batch traffic |
| **Tool Call Schema & Execution Accuracy** | `>= 98.5%` | Block rollout in Argo Rollouts canary; alert owning team |
| **NLI Citation Groundedness** | `>= 95.0%` | Trigger AST10 evaluation regression review |
| **Dollar-per-Minute (`$/min`) Burn Ceiling** | Per-agent cap (e.g., `$5.00/min`) | **Automated gateway circuit breaker** trips immediately on breach |
| **External Kill-Switch SLA** | **`< 15 minutes`** end-to-end (`< 60s` automated) | Mandatory quarterly GameDay validation |

---

## 5. External Sub-15-Minute Kill-Switch Architecture

The kill-switch **MUST be external to the agent and its orchestration loop** (so a stuck loop, compromised pod, or control-plane bug cannot ignore a shutdown signal):
1. **Layer 1 (`< 10s`):** Flip `agent_enabled=false` in the external **MCP/LLM Gateway** global Redis/Consul flag -> instantly rejects all model inferences and MCP tool calls for the target `agent_spiffe_id` or `tenant_id`.
2. **Layer 2 (`< 60s`):** Apply emergency `NetworkPolicy` quarantine (`podSelector` denying all ingress/egress) and delete the SPIRE workload registration entry (invalidating future OBO token exchanges).
3. **Layer 3 (`< 5m`):** Pause Argo CD auto-sync (`argocd app set --sync-policy none`) and scale KEDA `ScaledObject` / Deployment to `0` replicas.

Execute step-by-step via `overlays/k8s-gitops-sre/sre-incident-runbook.md`.

---

## 6. Required Environment Variables

```env
ARGOCD_SERVER=argocd.platform.internal
ARGOCD_APP_NAME=enterprise-agent-prod
KEDA_MIN_REPLICAS=2
KEDA_MAX_REPLICAS=20
VLLM_ENDPOINT=https://vllm.inference.svc.cluster.local:8000
VLLM_CACHE_SALT_HMAC_SECRET_REF=vault:secret/data/inference/cache-salt
KMS_ENVELOPE_KEY_ARN=
TMPFS_KEY_MOUNT_DIR=/dev/shm/tenant-keys
BACKSTAGE_CATALOG_URL=https://backstage.internal/api/catalog
AGENT_KILL_SWITCH_ENDPOINT=https://killswitch.platform.internal/v1/halt
AGENT_DOLLAR_PER_MIN_CEILING=5.00
```
