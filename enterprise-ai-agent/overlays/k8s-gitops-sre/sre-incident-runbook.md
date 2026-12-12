# SRE & SecOps Incident Runbook: Enterprise AI Agent Containment

> **Target SLA:** Full external containment in **< 15 minutes** (Gateway cut-off in **< 60 seconds**).  
> **Scope:** Rogue agent behavior (ASI10), suspected prompt-injection tool abuse (ASI01/ASI02), cross-tenant leakage / `PROMPTPEEK` (ASI06), rug-pull MCP schema mismatch (`CVE-2025-54136`), or runaway `$/min` cost burn (ASI08).

---

## 1. Severity Classification & Immediate Triage (Minutes 0–2)

| Severity | Trigger Condition | Target Containment | Escalation |
|---|---|---|---|
| **SEV-1 (Critical)** | Cross-tenant data leak, unauthorized external side-effect, `CVE-2025-54136` rug-pull detected, sandbox escape attempt, or active exfiltration | **`< 5 min`** (Gateway halt + SPIRE revoke + NetPol quarantine) | Incident Commander + CISO On-Call + Legal/DPO |
| **SEV-2 (High)** | Runaway `$/min` spend ceiling tripped, infinite tool loop, repeated PromptGuard 2 / LlamaFirewall blocks, or unapproved shadow-AI endpoint | **`< 15 min`** (Gateway circuit break + KEDA scale-to-0) | On-Call SRE + Agent Owner |
| **SEV-3 (Medium)** | TTFT p95 SLO burn, tool-call accuracy drop `< 98.5%`, or non-critical RAG staleness | **`< 60 min`** (Argo Rollouts rollback) | Agent Owner |

Record Incident ID (`INC-YYYYMMDD-XXXX`) and capture UTC timestamp before mutating any cluster state.

---

## 2. Step-by-Step External Kill-Switch & Containment (Minutes 2–7)

### Step 2.1 — Instant External Gateway Cut-Off (`< 60s`)
Halt all LLM inference and MCP tool calls outside the agent pod:
```bash
# Option A: Invoke external kill-switch API
curl -fsS -X POST "https://killswitch.platform.internal/v1/halt" \
  -H "Authorization: Bearer ${INCIDENT_OPS_TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{
    "incident_id": "'"${INCIDENT_ID}"'",
    "agent_spiffe_id": "'"${TARGET_SPIFFE_ID}"'",
    "tenant_id": "'"${TARGET_TENANT_ID}"'",
    "reason": "SEV1_CONTAINMENT"
  }'

# Option B: Direct Redis/Gateway circuit-breaker flag fallback
kubectl -n agent-platform exec deploy/agentgateway -- \
  agentgateway-ctl circuit-break \
  --spiffe-id "${TARGET_SPIFFE_ID}" \
  --tenant "${TARGET_TENANT_ID}" \
  --ttl 86400
```

### Step 2.2 — Apply Emergency Pod Network Quarantine (`< 2m`)
Freeze network egress/ingress **without** immediately deleting pods if forensic memory capture is needed:
```bash
cat <<EOF | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: emergency-quarantine-${INCIDENT_ID}
  namespace: ${TARGET_NAMESPACE}
spec:
  podSelector:
    matchLabels:
      app.kubernetes.io/name: ${TARGET_AGENT_APP}
  policyTypes: ["Ingress", "Egress"]
EOF
```

### Step 2.3 — Pause GitOps Auto-Sync & Scale KEDA / Deployment to Zero (`< 5m`)
Prevent Argo CD or KEDA from automatically restarting or scaling the halted workload:
```bash
argocd app set "${ARGOCD_APP_NAME}" --sync-policy none
kubectl -n "${TARGET_NAMESPACE}" annotate scaledobject "${TARGET_SCALEDOBJECT}" \
  autoscaling.keda.sh/paused-replicas="0" --overwrite
kubectl -n "${TARGET_NAMESPACE}" scale deploy/"${TARGET_AGENT_APP}" --replicas=0
```
*(Note: If active Temporal workflows are running, pause/terminate affected workflow IDs via `temporal workflow terminate --workflow-id "${WF_ID}" --reason "${INCIDENT_ID}"`.)*

---

## 3. Token, Identity & Key Revocation (Minutes 5–10)

1. **Revoke SPIRE Workload Registration:**
   ```bash
   kubectl -n spire exec statefulset/spire-server -- \
     spire-server entry show -spiffeID "${TARGET_SPIFFE_ID}"
   kubectl -n spire exec statefulset/spire-server -- \
     spire-server entry delete -entryID "${SPIRE_ENTRY_ID}"
   ```
2. **Revoke Active RFC 8693 OBO & Downstream SaaS Tokens:**
   - Call Enterprise IdP token revocation endpoint (`/oauth2/v1/revoke`) for the agent's OAuth client / `act.sub` sessions.
   - If a specific remote MCP server (Salesforce, Atlassian, ServiceNow, Snowflake, Databricks, SAP) was abused, disable its connector entry in `mcp-gateway-policy.yaml` and rotate the OAuth client secret.
3. **Rotate Per-Tenant KMS DEK & vLLM `cache_salt` (If Data Leakage / `PROMPTPEEK` Suspected):**
   - Trigger KMS DEK rotation for affected `tenant_id` and bump the tenant `acl_epoch` so all vLLM `cache_salt` prefixes invalidate immediately.
   - Drain and recycle affected GPU inference pods to clear in-VRAM KV caches.

---

## 4. Hash-Chained Forensic Triage (Minutes 10–30)

**Preserve evidence before pruning pods, checkpoints, or Redis keys:**

1. **Export & Verify WORM Audit Chain Integrity:**
   - Query S3 Object Lock / Bucket Lock WORM archive for the incident window (`[T-60m, T+15m]`).
   - Run hash-chain verifier across `worm_chain_prev_hash -> worm_chain_entry_hash` to confirm zero log tampering and extract every `step_1_approval_request` through `step_5_execution_receipt`.
2. **Preserve Orchestration Checkpoints & Sandbox Logs:**
   - Snapshot read-only copy of Postgres `checkpoints` / Temporal event history for offending `thread_id` / `workflow_id`.
   - Export MCP gateway L7 logs (`tools/list` schema hashes, `Mcp-Session-Id`, `sub`, `act.sub`, `payload_sha256`).
   - Export PromptGuard 2, LlamaFirewall, and Presidio DLP alerts for the correlated `trace_id`.
3. **Root-Cause Classification:**
   - **Rug Pull (`CVE-2025-54136`):** Diff live `tools/list` JSON from upstream MCP server against pinned `toolsListSha256`.
   - **Indirect Prompt Injection (ASI01):** Inspect retrieved RAG `doc_id`s or external web/email payloads ingested immediately before the anomalous tool call.
   - **ACL / RLS Bypass (ASI06):** Run `overlays/permission-aware-rag/rag-rls-revocation-test.sql` and OpenFGA `Check` trace against the incident `principal_id`.

---

## 5. Safe Recovery & Post-Incident Exit Gate

Before lifting `emergency-quarantine-${INCIDENT_ID}` and re-enabling Argo CD sync:
- [ ] Root cause patched and verified in staging with a new regression test in the AST10 adversarial suite.
- [ ] All affected tokens, SPIRE entries, and (if applicable) KMS DEKs / `cache_salt` epochs rotated.
- [ ] Pinned `toolsListSha256` updated via signed PR if an MCP schema legitimately changed.
- [ ] InfoSec Incident Commander and SRE Lead sign off on resume; monitor TTFT, `$/min`, and DLP metrics at elevated cadence for 24 hours.
- [ ] Blameless postmortem published within 72 hours with Backstage (`Showcall/agent-catalog`) SLO review.
