# Overlay: Compliance, Guardrails & Governance

Enterprise regulatory, security, and privacy compliance layer mapping OWASP Agentic Top 10 (ASI01–ASI10) and AST10 to concrete runtime guardrails, EU AI Act timelines, SOC 2 / ISO 42001 WORM audit trails with GDPR Art. 17 erasure compatibility, and HIPAA BAA verification.

---

## 1. OWASP ASI01–ASI10 & AST10 Control Mapping

| OWASP ID | Threat Category | Mandatory Architectural Control | Verification / Overlay Link |
|---|---|---|---|
| **ASI01** | **Agent Goal Hijack** (indirect prompt injection) | Instruction/data delimiter isolation; PromptGuard 2 + LlamaFirewall AlignmentCheck; read-only `AGENTS.md` / system config | Continuous AST10 indirect-injection red-team suite |
| **ASI02** | **Tool Misuse & Exploitation** | Deny-by-default MCP gateway (`mcp-gateway-policy.yaml`), strict JSON Schema validation, `<30` tool budget, HITL gate for mutations | Automated tool-fuzzing & CEL/OPA policy unit tests |
| **ASI03** | **Identity & Privilege Abuse** | RFC 8693 OBO (`sub` + `act`), SPIFFE/SPIRE SVIDs, `user ∩ agent` PEP, zero shared service tokens | Token-scope attenuation & confused-deputy tests |
| **ASI04** | **Agentic Supply Chain Vulnerabilities** | Private `modelcontextprotocol/registry` mirror, `CVE-2025-54136` schema-hash pinning, SBOM + license-trap CI gate (`ELv2`, `BSL-1.1`, `ee/`) | Gateway rug-pull simulation + SBOM signature check |
| **ASI05** | **Unexpected Code Execution (RCE)** | Firecracker / Kata `v4.3.0+` / gVisor `release-20261130.0+`, `readOnlyRootFilesystem`, no `docker.sock`, port 53 blocked, zero secrets in env | `k8s-agent-sandbox.yaml` + container escape probes |
| **ASI06** | **Memory & Context Poisoning** | Permission-aware RAG (`FORCE ROW LEVEL SECURITY` / OpenFGA / SpiceDB), fail-closed ACLs, `embedding_model_version` tagging | `rag-rls-revocation-test.sql` + canary revocation probes |
| **ASI07** | **Insecure Inter-Agent Communication** | SPIFFE mTLS between agents/gateways, signed A2A/MCP messages, OBO delegation depth cap (`<= 2`) | mTLS enforcement & unsigned-message rejection test |
| **ASI08** | **Cascading Failures** | Temporal/LangGraph deterministic retries, circuit breakers, `$/min` & token burn ceilings, KEDA `maxReplicaCount` | Chaos loop-injection & budget exhaustion drill |
| **ASI09** | **Human-Agent Trust Exploitation** | 5-step OWASP AISVS C9.2 tamper-resistant HITL (`hitl-approval-contract.json`), deterministic diff UI, dual-control & SoD | Parameter-swap tampering negative test |
| **ASI10** | **Rogue Agents** | External sub-15-minute kill-switch (`sre-incident-runbook.md`), behavioral anomaly detection, instant SPIRE SVID revocation | Quarterly GameDay kill-switch drill (`< 15m` SLA) |
| **AST10** | **Agentic Security Testing & Adversarial Evals** | Mandatory CI adversarial suite (Promptfoo / Garak / PyRIT) covering ASI01–ASI10 + NLI groundedness regression gates | Release-blocking CI eval score threshold |

---

## 2. Multi-Layer Runtime Guardrail Stack

Deploy defense-in-depth guardrails **outside** the agent's own reasoning prompt so prompt-injected models cannot disable their own safety controls:

1. **Microsoft Agent Governance Toolkit (AGT):** Enterprise agent policy control plane enforcing declarative tool governance, identity binding, runtime intent/action auditing, and telemetry export.
2. **NVIDIA NeMo Guardrails:** Programmable input, dialog (Colang), retrieval, and output rails enforcing topical boundaries, off-policy refusal, and pre-tool argument sanity checks.
3. **Meta LlamaFirewall / PromptGuard 2:**
   - **PromptGuard 2** on *all* untrusted ingress (user prompts, retrieved RAG chunks, emails, web pages, MCP tool responses) to classify jailbreaks and indirect prompt injections before entering model context.
   - **LlamaFirewall (AlignmentCheck)** auditing agent chain-of-thought/action alignment against original user intent to catch ASI01 goal hijacking mid-trajectory.
4. **Microsoft Presidio DLP:** Bidirectional PII/PHI/PCI recognizer & anonymizer at gateway ingress (masking sensitive identifiers before external model calls unless explicitly authorized) and egress (blocking unredacted secret/SSN/PAN leakage).

---

## 3. EU AI Act (Digital Omnibus Timeline)

| Obligation / Provision | Effective Status | Enterprise Agent Requirement |
|---|---|---|
| **Art. 5 (Prohibited AI Practices)** & **AI Literacy** | **Active Now** (effective Feb 2, 2025) | Block subliminal manipulation, social scoring, biometric categorization, and prohibited workplace/emotion inference; document staff AI literacy training. |
| **Art. 50 (Transparency Obligations)** | **Active Now / Enforced** | Clearly disclose to users that they are interacting with an AI agent (`UI banner` / `system disclosure`) and machine-mark synthetic audio/image/video/text outputs where applicable. |
| **GPAI Model Rules** | **Active** (effective Aug 2, 2025) | Maintain upstream model cards, acceptable-use compliance, and downstream provider documentation in model registry. |
| **Annex III High-Risk AI Systems** (Digital Omnibus aligned) | **December 2, 2027** | Full compliance deadline under Digital Omnibus timeline for Annex III domains (credit scoring, HR/recruiting, biometric ID, critical infrastructure, healthcare triage): QMS, Risk Management System, Technical Documentation, Human Oversight (`HITL`), Logging, Accuracy/Robustness/Cybersecurity, Conformity Assessment & CE Marking. |

---

## 4. SOC 2 / ISO 42001 WORM Audit Trail + GDPR Art. 17 Tombstone Erasure

Enterprise security standards (**SOC 2 Type II**, **ISO/IEC 42001 AIMS**) require **immutable** 1–7 year audit logs, whereas **GDPR Art. 17** grants data subjects the **Right to Erasure**. Storing raw PII inside immutable WORM logs creates an irreconcilable compliance deadlock.

### Compliant Pattern: Crypto-Shredding + Hashed-Payload WORM Tombstone
1. **Hash-Chained WORM Ledger:** Write every agent turn, RAG document ID, MCP tool invocation, and HITL receipt hash into **WORM storage** (S3 Object Lock Compliance Mode / GCP Bucket Lock) with SHA-256 hash chaining (`entry_hash = SHA256(prev_hash || canonical_event_metadata)`).
2. **Never Write Raw PII Directly to WORM:**
   - Store **salted SHA-256 / HMAC-SHA-256 payload digests** (`prompt_sha256`, `response_sha256`, `subject_pseudonym_id`) in the WORM ledger, OR encrypt the mutable payload in a separate PII vault using a **per-subject Data Encryption Key (DEK)** in KMS.
3. **GDPR Art. 17 Erasure Execution:**
   - On verified deletion request, **crypto-shred** (destroy) the subject's KMS DEK and delete the mutable PII sidecar rows (`DELETE FROM pii_audit_payloads WHERE subject_id = $1`).
   - Append an immutable **tombstone event** (`event_type: "GDPR_ART17_ERASURE_TOMBSTONE"`, `erased_subject_pseudonym`, `erasure_ticket_id`, `payload_sha256`) to the WORM chain.
   - Result: Personal data is irretrievably erased (GDPR compliant), while the SOC 2 / ISO 42001 WORM hash chain remains mathematically unbroken and auditable.

---

## 5. HIPAA Full-Chain BAA Audit Checklist

If any workload processes Protected Health Information (**PHI**), **every single hop** in the data flow MUST be covered by an executed Business Associate Agreement (BAA) and Zero Data Retention (ZDR):

- [ ] **LLM Inference Provider:** Signed HIPAA BAA + Zero Data Retention (ZDR) enabled (no prompt/completion logging or model training).
- [ ] **AI & MCP Gateway:** Self-hosted inside HIPAA-eligible VPC/cluster or vendor with signed BAA; TLS 1.3 in transit.
- [ ] **Orchestration & Checkpoints (Temporal / Postgres):** Self-hosted or vendor BAA; KMS CMK encryption at rest; PHI scrubbed or TTL-bounded in checkpoints.
- [ ] **RAG Vector Store & Object Storage:** BAA covered; KMS CMK encryption at rest; `FORCE ROW LEVEL SECURITY` / tenant isolation verified.
- [ ] **Observability & Tracing (OTel / Langfuse / Datadog):** **Presidio DLP redaction enabled BEFORE trace emission** OR tracing backend covered by signed BAA with strict RBAC and retention limits.
- [ ] **Sandbox Compute:** Ephemeral `emptyDir` wiped immediately on pod exit; KMS `tmpfs` envelope encryption; zero PHI written to unencrypted node disks.
- [ ] **WORM Audit Archive:** BAA covered, 6-year HIPAA retention policy, access logged.

---

## 6. Required Environment Variables

```env
GUARDRAILS_AGT_ENABLED=true
NEMO_GUARDRAILS_CONFIG_PATH=/etc/agent-config/rails
PROMPTGUARD_ENDPOINT=http://promptguard2.inference.svc.cluster.local:8080/classify
LLAMAFIREWALL_ALIGNMENT_CHECK=true
PRESIDIO_DLP_ENDPOINT=http://presidio-analyzer.platform.svc.cluster.local:5001
WORM_AUDIT_BUCKET_URI=s3://enterprise-worm-audit-prod
KMS_AUDIT_KEY_ARN=
GDPR_TOMBSTONE_HMAC_KEY_REF=vault:secret/data/compliance/gdpr-hmac
EU_AI_ACT_DISCLOSURE_BANNER=true
HIPAA_MODE=false
```
