---
name: enterprise-security-compliance
description: "Map agent controls to OWASP ASI01-ASI10 & AST10, break the Lethal Trifecta (CaMeL pattern), deploy ACS/NeMo Guardrails/LlamaFirewall/Presidio, and enforce EU AI Act Digital Omnibus, SOC 2/ISO 42001 WORM logs, and HIPAA BAAs."
---

# Enterprise Security & Regulatory Compliance

Enterprise agent deployments must resist prompt injection, supply-chain compromise, and data exfiltration while generating verifiable compliance evidence.

## 1. OWASP Threat Alignment (ASI01–ASI10 & AST10)

Map every agent architecture review and threat model to:
- **OWASP Top 10 for Agentic Applications (ASI01–ASI10):**
  - `ASI01` Agent Goal Hijack → input/retrieval firewalls + separated control/data planes.
  - `ASI02` Tool Misuse & Exploitation → strict schema validation + per-tool PDP (`user ∩ agent`).
  - `ASI03` Identity & Privilege Abuse → RFC 8693 `sub`+`act.sub`, zero static keys, RFC 8707 `aud`.
  - `ASI04` Agentic Supply Chain Vulnerabilities → SHA-256 digest pinning, lockfile hashes, vetted skills/MCPs.
  - `ASI05` Unexpected Code Execution → ephemeral microVM/gVisor/Kata sandboxes with zero raw secrets.
  - `ASI06` Memory & Context Poisoning → ban shared mutable memory; taint-tag & provenance-check RAG chunks.
  - `ASI07` Insecure Inter-Agent Communication → mTLS/SPIFFE + typed schema-validated message buses.
  - `ASI08` Cascading Failures → bounded `max_turns`, circuit breakers, durable saga compensation.
  - `ASI09` Human-Agent Trust Exploitation → tamper-proof out-of-band HITL (CIBA / Temporal Signals).
  - `ASI10` Rogue Agents → behavioral anomaly detection, kill switches, and pre-execution WORM audit logs.
- **OWASP Agentic Skills Top 10 (AST10):** Audit all `SKILL.md` / plugin bundles for trojanized instructions, unpinned remote fetches, prompt-injection payloads, over-privileged tool grants, and credential harvesting before admission to internal registries.

## 2. Break the Lethal Trifecta (Capability Isolation / CaMeL)

Never combine all three Lethal Trifecta capabilities inside a single unisolated agent context:
1. **Access to private/sensitive data** (internal DBs, CRM, HR/PHI, email).
2. **Exposure to untrusted external content** (web pages, inbound emails, third-party docs, untrusted MCP outputs).
3. **Ability to perform external egress or state-changing side effects** (outbound HTTP, email/Slack sends, code exec, writes).

**Required Mitigation — CaMeL Pattern & Quarantine:**
- Isolate untrusted content parsing in a **quarantined reader LLM** with zero write/egress tools; pass only schema-validated, capability-tagged values (never raw free-form instructions) to the privileged planner.
- Enforce deterministic **egress allowlists** at the sandbox/network proxy (Cilium/Istio/Envoy) so even a hijacked context cannot exfiltrate data to arbitrary URLs.

## 3. Runtime Guardrails & DLP Stack

| Layer | Approved Tooling | Purpose |
| --- | --- | --- |
| **Policy & Governance Kernel** | **Microsoft Agent Governance Toolkit (ACS)** | Capability boundaries, runtime action interception, deterministic policy hooks |
| **Dialog & Execution Rails** | **NVIDIA NeMo Guardrails** | Topical boundaries, input/output Colang rails, rail-gated tool invocation |
| **Injection & Hijack Firewall** | **Meta LlamaFirewall / PromptGuard 2** | Jailbreak, indirect prompt injection, and goal-alignment scanning on untrusted inputs |
| **PII / PHI DLP** | **Microsoft Presidio** (`data-privacy-stack/presidio`) | Entity detection, masking, and redaction before model prompts, RAG indexing, and telemetry |

*Blocklist note:* Never use Protect AI `rebuff` or `llm-guard` (deprecated/unmaintained).

## 4. Regulatory & Audit Controls

1. **EU AI Act (Digital Omnibus Alignment):**
   - **Active Now:** Article 5 prohibited AI practices bans (e.g., manipulative/exploitative systems, social scoring, prohibited biometric categorization) and Article 50 transparency & AI-interaction disclosure rules.
   - **Annex III High-Risk Deadline — December 2, 2027:** For high-risk domains (employment, credit, healthcare, critical infrastructure, law), enforce documented risk management, data governance, technical documentation, automatic event logging, and human oversight controls.
2. **SOC 2 / ISO 42001 Pre-Execution WORM Audit Logs:**
   - Emit an append-only, **hash-chained WORM** (Write-Once-Read-Many, e.g., S3 Object Lock Compliance mode / ImmuDB) receipt **before** every mutating or sensitive tool call executes.
   - Record: `prev_hash`, `timestamp`, `sub`, `act.sub`, `trace_id`, `tool_name`, `args_sha256`, `pdp_decision_id`, `hitl_approval_id`, and `entry_hash`.
3. **HIPAA Full-Chain BAA Verification:**
   - Verify active signed Business Associate Agreements (BAAs) across the **entire** chain: cloud host, LLM provider/Bedrock/Foundry/Vertex, AI/MCP gateway, Postgres/vector store, durable engine, and observability/eval vendor.
   - Combine full-chain BAAs with contractual **ZDR**, VPC PrivateLink, and Presidio PHI minimization prior to egress.
