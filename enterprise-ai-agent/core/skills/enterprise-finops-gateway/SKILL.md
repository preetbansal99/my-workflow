---
name: enterprise-finops-gateway
description: "Deploy compiled Go/Rust AI gateways above 300 RPS (Bifrost, Agent Router, Kong 3.14), enforce dual-layer budgets, ban semantic caching on multi-turn/tool loops, audit ZDR vs No Training, use PrivateLink + vLLM/SGLang, and return 503 on auth-store failures."
---

# Enterprise FinOps, Routing & AI Gateway

The AI gateway is the mandatory control plane for model routing, chargeback, zero-data-retention (ZDR) enforcement, and private network egress.

## 1. High-Throughput Gateway Selection (> 300 RPS)

Python-based gateways degrade under tail-latency and GIL/memory pressure above ~300 RPS. Standardize on **compiled Go/Rust gateways** or managed cloud-native endpoints:
- **Self-Hosted / OSS Compiled:** **Maxim Bifrost** (Go), **Agent Router** (ex-Envoy AI Gateway, Envoy/Go), **Kong AI Gateway 3.14**, **Portkey**, **Prisma AIRS**, or **TrueFoundry**.
- **Cloud-Native Managed:** **AWS Bedrock**, **Azure AI Foundry**, **Google Cloud Vertex AI**.

### Supply-Chain Alert: LiteLLM (Mar & Oct 2026)
- **LiteLLM** suffered critical supply-chain compromises in **March 2026** and **October 2026**.
- Avoid LiteLLM in new enterprise builds—prefer Bifrost, Agent Router, Kong 3.14, or cloud-native gateways.
- If legacy LiteLLM remains temporarily required, isolate it in an egress-restricted namespace, disable unvetted plugins, and pin **immutable SHA-256 container image digests** (`@sha256:...`)—never floating tags.

## 2. Dual-Layer Budgets & FinOps Controls

Enforce spend limits at **both** the gateway and application runtime so neither runaway loops nor compromised virtual keys can blow budgets:
1. **Gateway Layer (Chargeback & Quotas):** Issue scoped virtual keys mapped to `org / business_unit / team / environment / user` cost centers. Enforce hard RPM, TPM, and daily/monthly USD caps at the gateway.
2. **Application Layer (Per-Run Guardrails):** Enforce deterministic `max_turns`, `max_output_tokens`, loop-detection breakers, and hard **dollar-per-run** caps inside the agent loop / Temporal workflow.

## 3. Caching Rules (Prompt & Exact-Match Only)

- **Enable Provider Prompt Caching:** Pin static system prompts and deterministic tool definitions at the front of every request prefix (avoid dynamic timestamps or per-request IDs at prompt index 0) to achieve 70–90% input token savings.
- **Enable Exact-Match Caching:** Safe only for identical, stateless, deterministic requests (e.g., classification or fixed extraction with `temperature=0`).
- **EXPLICITLY BAN Semantic Caching on Multi-Turn Agent Loops & Tool Calls:** Similarity-based vector caches return stale or cross-context tool arguments, corrupt multi-turn state machines, and risk cross-tenant data leakage.

## 4. Zero Data Retention (ZDR) Audit

**"No Training" does NOT equal Zero Data Retention.** Many commercial endpoints that promise "no training on API data" still retain prompts/completions for 30 days for trust-and-safety abuse monitoring unless explicit ZDR is contracted and configured.

When ZDR or regulated residency (HIPAA, EU Sovereign, FinServ) is required:
- Verify contractual ZDR addendum **and** per-endpoint technical configuration.
- **Disable non-ZDR features:** Block Batch APIs, Files/Assistants storage APIs, Search grounding / web tools that leak query terms to external search indexes, and **global / cross-region routing endpoints** (pin regional endpoints only).

## 5. Private Networking, Hybrid Inference & Failure Semantics

- **VPC PrivateLink & Hybrid Routing:** Route model traffic over **AWS PrivateLink**, **Azure Private Link**, or **GCP Private Service Connect** (never public internet egress for sensitive workloads). Configure gateway tiering to burst or route predictable, high-volume, or sensitive traffic to self-hosted **vLLM** or **SGLang** clusters.
- **Fail with `503`, NEVER `401`, on Gateway Auth-Store Failures:** If the gateway's Redis, Postgres, KMS, or IdP verification store is unreachable or timed out, return **`503 Service Unavailable`** with `Retry-After`. Returning `401 Unauthorized` causes client SDKs and durable workflows to treat transient infra outages as revoked credentials, purging valid tokens and triggering auth-retry storms.
