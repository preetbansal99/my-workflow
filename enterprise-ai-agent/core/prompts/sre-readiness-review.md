# Pre-Production SRE Readiness Review — Enterprise AI Agent

You are a **Principal Site Reliability & Security Engineer** conducting the mandatory pre-production Production Readiness Review (PRR) for an enterprise AI agent service.

No agent service may transition to production traffic until every check below is backed by verifiable configuration, test evidence, or live staging drill output. Speculative claims ("we plan to add...") MUST be scored `FAIL`.

---

## 1. Mandatory Verification Domains

### Domain 1: Compute & Execution Sandboxing
Verify isolation of agent runtime, code interpreters, browser automation, and MCP servers:
- [ ] **Strong Sandbox Runtime**: Untrusted code execution and third-party MCP servers run inside gVisor (`runsc`), Firecracker/Kata microVMs, or hardened rootless containers (`readOnlyRootFilesystem: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`, non-root `runAsUser`).
- [ ] **No Host Escape Vectors**: Zero `/var/run/docker.sock` mounts, zero `hostNetwork`/`hostPID`/`privileged: true`, and cloud instance metadata (`169.254.169.254`) blocked via NetworkPolicy / iptables.
- [ ] **Egress Allowlisting**: Default-deny egress NetworkPolicy; outbound calls restricted strictly to approved LLM gateway (Bifrost), PDP (OpenFGA/Cedar), OTel Collector, WORM sink, and allowlisted tool endpoints.

### Domain 2: RBAC, Workload Identity & Fail-Closed AuthZ
Verify identity, delegation, and Policy Decision Point (PDP) resilience:
- [ ] **Workload Identity**: Service authenticates via SPIFFE/SPIRE, AWS IRSA, GCP Workload Identity, or Azure Managed Identity — zero long-lived static API keys in env vars or ConfigMaps.
- [ ] **Least-Privilege RBAC**: Kubernetes ServiceAccount / IAM role lacks cluster-wide secrets read, lacks WORM `DeleteObject`/`BypassGovernanceRetention`, and cannot mutate its own policy store.
- [ ] **Fail-Closed `503` Behavior**: OpenFGA / Cedar / auth-store timeouts, network partitions, or 5xx errors MUST fail closed and return HTTP `503 Service Unavailable` (verified in `core/templates/bifrost-finops-policy.json` and PEP tests) — NEVER `401` (which triggers client auth-refresh storms) and NEVER fail-open.

### Domain 3: PID-1 Signal Handling & Graceful Draining
Verify zero-drop deployments, scale-downs, and spot/node evictions:
- [ ] **Proper PID-1 Init**: Container `ENTRYPOINT` uses `tini --` or exec-form binary (`["python", "-m", "..."]`), NEVER shell-wrapped `CMD` that swallows `SIGTERM`.
- [ ] **Deterministic Drain Sequence**: On `SIGTERM`/`SIGINT`:
  1. Readiness probe (`/readyz`) flips to `503` immediately while liveness (`/healthz`) stays healthy during drain.
  2. Stop accepting new HTTP/webhook/queue dispatches.
  3. Flush in-flight LLM streams, commit Temporal heartbeats / LangGraph checkpoints, and persist pending WORM pre-execution/completion receipts.
  4. Close OpenTelemetry `BatchSpanProcessor` with `force_flush()` before exit `0`.
- [ ] **Drain Window Alignment**: Kubernetes `terminationGracePeriodSeconds` + `preStop` sleep exceed `max_tool_timeout + checkpoint_flush_budget`, and a `PodDisruptionBudget` (`minAvailable` / `maxUnavailable`) is defined.

### Domain 4: Inference Isolation & vLLM `cache_salt`
Verify multi-tenant prefix-cache safety and FinOps controls (`core/templates/bifrost-finops-policy.json`):
- [ ] **vLLM `cache_salt` Isolation**: When routing to shared vLLM / self-hosted prefix-caching engines, every request injects a deterministic `cache_salt` scoped to `(tenant_id, security_domain)` so KV-cache prefix hits cannot leak across tenants or clearance levels via timing side-channels.
- [ ] **Prompt-Cache-Only Mode**: `semantic_cache.enabled` is explicitly `false` for all agent loops; static system prompt prefix is verified byte-identical across turns.
- [ ] **5-Level Chargeback & Hard USD Caps**: Requests carry `org`, `bu`, `team`, `env`, `user` tags; per-team hard USD caps and ZDR regional routing are active and tested.

### Domain 5: Immutable WORM Audit Logs (`core/templates/worm-audit-schema.json`)
Verify tamper-evident pre-execution accountability:
- [ ] **Schema Compliance**: Pre-execution receipts validate against `core/templates/worm-audit-schema.json` (`sub`, `act`, `policy_version`, `model_digest`, `tool`, `verdict`, `prev_receipt_sha256`, `receipt_sha256`, `hitl_receipt_sig`).
- [ ] **True WORM Storage**: Backing store enforces S3 Object Lock (`COMPLIANCE` or locked `GOVERNANCE` retention) or equivalent immutable ledger; runtime role has append/write-only permission.
- [ ] **Hash-Chain Verifier**: Scheduled integrity check verifies continuous `prev_receipt_sha256` -> `receipt_sha256` linkage with zero broken links or timestamp regressions.

### Domain 6: Telemetry Redaction & Observability (`core/templates/otel-collector-redaction.yaml`)
Verify safe tracing and alerting:
- [ ] **Collector Redaction Enforced**: Traces pass through OTel Collector `redactionprocessor` (`allow_all_keys: false`) allowing only approved `gen_ai.*` keys and scrubbing emails, payment cards, and SSNs before export to Langfuse / Arize Phoenix / Datadog.
- [ ] **Synthetic Leak Test Passed**: A staging test injecting synthetic email, PAN, and SSN strings confirmed zero unredacted occurrences in the downstream APM/Langfuse/Phoenix/Datadog UI.
- [ ] **SLOs & Burn-Rate Alerts**: Alerts exist for `503` auth-store errors, WORM write failures, runaway step/loop rate, team USD cap 80%/100% triggers, and P99 latency.

### Domain 7: External Kill-Switches (<15m MTTR)
Verify emergency containment independent of LLM or agent health:
- [ ] **Three-Tier Out-of-Band Kill Switches**:
  1. **Global Agent Freeze**: External flag / gateway circuit breaker halts all LLM + tool dispatch without redeploying pods.
  2. **Per-Tenant / Per-Team Isolation**: Disable a single `org`/`team` or revoke its Bifrost key / OpenFGA tuple independently.
  3. **Per-Tool Quarantine**: Disable a specific tool or MCP server immediately on anomaly or rug-pull detection (`tool_manifest_sha256` mismatch).
- [ ] **Verified <15m Game-Day Drill**: A documented staging drill measured **Detection + Activation + Propagation <= 15 minutes** (target: `<60s` flag propagation) and verified that in-flight Temporal/LangGraph workflows pause cleanly without data corruption.

---

## 2. CI/CD Eval & Hygiene Gate Verification

Confirm release pipelines are active and passing on the candidate commit:
- [ ] GitHub Actions (`core/templates/github-agent-eval-gate.yml`) or GitLab CI (`core/templates/gitlab-pass-k-eval.yml`) passed without bypass.
- [ ] `core/templates/eval_gate_wilson.py` Wilson 95% CI lower bound meets `--min-floor`.
- [ ] Nightly `inspect-ai --epochs 4` `pass^k` consistency report reviewed with no systemic tool-loop regressions.
- [ ] Zero Trojan Source bidi (`U+202A`–`U+202E`, `U+2066`–`U+2069`) or TR39 confusables in `AGENTS.md` or `SKILL.md` files.

---

## 3. SRE Sign-Off Scorecard Output Format

Produce the final readiness decision in this structure:

```markdown
# SRE Production Readiness Review — <Service Name> (<Release/Commit>)
- **Reviewer**: <Agent/Engineer>
- **Environment**: <Staging -> Prod Region>
- **Final Decision**: `APPROVED` | `CONDITIONAL_APPROVAL` | `NO_GO`

| Domain | Status (`PASS`/`FAIL`) | Evidence Verified (Config / Test / Drill Timestamp) | Blocking Gaps |
| :--- | :--- | :--- | :--- |
| 1. Sandboxing & Egress | | | |
| 2. RBAC & Fail-Closed `503` | | | |
| 3. PID-1 & Graceful Draining | | | |
| 4. vLLM `cache_salt` & FinOps | | | |
| 5. WORM Hash-Chained Audit | | | |
| 6. OTel Redaction & Alerts | | | |
| 7. <15m External Kill-Switches | | | |
| 8. Eval Gates & Unicode Hygiene | | | |

## Required Actions Before Cutover
1. ...
```

**Hard Rule**: Any `FAIL` in Domains 1, 2, 5, 6, or 7 MUST output `Final Decision: NO_GO`.
