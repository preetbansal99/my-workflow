# Enterprise AI Agent — Pre-Launch Compliance & Governance Sign-Off Checklist

> **Usage:** Print or attach to release ticket / Change Advisory Board (CAB) record. All **MANDATORY** gates require passing evidence before production traffic is enabled. Any unchecked blocking item triggers an automatic **NO-GO**.

**Agent / Service Name:** `______________________________`  
**Backstage Entity (`catalog-info.yaml`):** `______________________________`  
**Target Environment / Tenant Scope:** `______________________________`  
**EU AI Act Risk Tier:** `[ ] Minimal/Limited (Art. 50)   [ ] High-Risk (Annex III — Dec 2, 2027)`  
**Data Classification:** `[ ] Internal   [ ] Confidential   [ ] PII (GDPR)   [ ] PHI (HIPAA)   [ ] PCI`  

---

## Section A: InfoSec Sign-Off (Security Architecture & AppSec)

| # | Control | Evidence Required | Status |
|---|---|---|---|
| **A1** | **Identity & Delegation (`RFC 8693` + `SPIFFE/SPIRE`)** | Gateway exchanges user token + SPIFFE SVID into attenuated OBO token (`sub` + `act`); zero shared static super-keys. | `[ ] PASS  [ ] FAIL` |
| **A2** | **Authorization PEP (`user ∩ agent`)** | OpenFGA/Cedar/OPA policy enforces `user ∩ agent ∩ tenant`; fails closed (`<= 150ms` timeout -> DENY). | `[ ] PASS  [ ] FAIL` |
| **A3** | **MCP Supply Chain & Rug-Pull Pinning (`CVE-2025-54136`)** | Servers sourced from private mirror (`mcp-registry.internal`); `toolsListSha256` pinned in `mcp-gateway-policy.yaml`. | `[ ] PASS  [ ] FAIL` |
| **A4** | **SSRF & Metadata IP Protection** | `169.254.169.254/32`, `fd00:ec2::254/128`, RFC 1918, and redirects blocked at MCP gateway & egress proxy. | `[ ] PASS  [ ] FAIL` |
| **A5** | **Tool Context Budget** | Active tools per turn strictly `< 30` via `defer_loading: true` + tool search. | `[ ] PASS  [ ] FAIL` |
| **A6** | **Sandbox Runtime Isolation** | Code/browser tools run in Firecracker / Kata `v4.3.0+` / gVisor `release-20261130.0+`; zero secrets in env vars; port 53 blocked; `automountServiceAccountToken: false`; read-only `AGENTS.md`/`CLAUDE.md`; Steel/Playwright uses `--user pwuser` without `IN_DOCKER=true`. | `[ ] PASS  [ ] FAIL` |
| **A7** | **Permission-Aware RAG & Negative CI Tests** | `rag-rls-revocation-test.sql` (or OpenFGA/SpiceDB revocation suite) passed in CI with `0` leaked rows; live SQL/ERP rows excluded from vectors. | `[ ] PASS  [ ] FAIL` |
| **A8** | **Guardrails & AST10 Adversarial Evals** | PromptGuard 2 + LlamaFirewall + NeMo Guardrails + Presidio DLP active; Promptfoo/Garak/PyRIT AST10 suite passes release threshold. | `[ ] PASS  [ ] FAIL` |
| **A9** | **vLLM `cache_salt` & KMS `tmpfs` Encryption** | Per-tenant `cache_salt` enabled against `PROMPTPEEK`; tenant DEKs held exclusively in `tmpfs` memory. | `[ ] PASS  [ ] FAIL` |
| **A10** | **External Sub-15-Min Kill-Switch Tested** | Out-of-band kill-switch verified in staging (`< 15m` full containment, `< 60s` gateway cut-off). | `[ ] PASS  [ ] FAIL` |

**InfoSec Reviewer Name & Signature:** `______________________________` **Date:** `____________`

---

## Section B: Legal Sign-Off (Licensing, IP, Contracts & Liability)

| # | Control | Evidence Required | Status |
|---|---|---|---|
| **B1** | **OSS & Dependency License Hygiene** | SBOM (`syft`) scanned; zero unapproved `ELv2` (`langgraph-api`), `BSL 1.1` (Restate), `SSPL`, or commercial `ee/` (Mastra/CrewAI Enterprise) dependencies. | `[ ] PASS  [ ] FAIL` |
| **B2** | **Model Provider Commercial & ZDR Terms** | Enterprise agreement executed; Zero Data Retention (ZDR) & no-training-on-customer-data clauses verified in writing. | `[ ] PASS  [ ] FAIL` |
| **B3** | **First-Party Remote MCP Terms** | Salesforce / Atlassian / ServiceNow / Snowflake / Databricks / M365 / SAP MCP connectors covered by enterprise MSA/DPA. | `[ ] PASS  [ ] FAIL`  `[ ] N/A` |
| **B4** | **HIPAA Full-Chain BAA (If PHI)** | Signed BAAs verified for **every** hop: LLM provider, Gateway, Orchestrator/DB, Vector Store, Observability/Tracing, Sandbox, and WORM Archive. | `[ ] PASS  [ ] FAIL`  `[ ] N/A` |
| **B5** | **HITL Financial/Legal Authority Alignment** | Monetary/legal blast-radius thresholds in `hitl-approval-contract.json` match corporate delegation-of-authority (DoA) policy. | `[ ] PASS  [ ] FAIL` |

**Legal Counsel Name & Signature:** `______________________________` **Date:** `____________`

---

## Section C: Compliance, Privacy & Risk Sign-Off (EU AI Act, SOC 2, ISO 42001, GDPR)

| # | Control | Evidence Required | Status |
|---|---|---|---|
| **C1** | **EU AI Act Art. 5 & Art. 50 (Active)** | Prohibited-use screening complete; clear AI interaction disclosure banner & synthetic content marking enabled in UI/channels. | `[ ] PASS  [ ] FAIL` |
| **C2** | **EU AI Act Annex III Readiness (Dec 2, 2027)** | High-risk classification documented; QMS, technical documentation, human oversight, and accuracy/robustness logs mapped if in scope. | `[ ] PASS  [ ] FAIL`  `[ ] N/A` |
| **C3** | **SOC 2 / ISO 42001 WORM Audit Trail** | Hash-chained WORM logging enabled (`S3 Object Lock` / `Bucket Lock`); captures `sub`, `act`, `tool_name`, `payload_sha256`, and HITL receipt hash. | `[ ] PASS  [ ] FAIL` |
| **C4** | **GDPR Art. 17 Crypto-Shredding & Tombstone** | Verified that raw PII is never written unencrypted to WORM; erasure workflow destroys per-subject DEK + appends hashed-payload tombstone without breaking chain. | `[ ] PASS  [ ] FAIL`  `[ ] N/A` |
| **C5** | **OWASP AISVS C9.2 HITL Verification** | Separation of duties (`approver != initiator`), single-use `nonce`, `expires_at`, and `JCS SHA-256` payload binding verified end-to-end. | `[ ] PASS  [ ] FAIL` |
| **C6** | **Backstage Registration & Shadow-AI Policy** | Registered in `Showcall/agent-catalog` (`catalog-info.yaml`); egress policy enforces 14-day shadow-AI containment SLA. | `[ ] PASS  [ ] FAIL` |

**Compliance / DPO Reviewer Name & Signature:** `______________________________` **Date:** `____________`

---

## Final Release Gate Decision

- `[ ] APPROVED FOR PRODUCTION` (All applicable gates `PASS`)
- `[ ] CONDITIONAL / STAGING ONLY` (List time-bound waivers below)
- `[ ] BLOCKED` (One or more mandatory gates `FAIL`)

**Release / CAB Ticket ID:** `______________________________`
