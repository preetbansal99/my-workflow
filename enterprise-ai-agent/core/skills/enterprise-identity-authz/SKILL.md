---
name: enterprise-identity-authz
description: "Enforce dual-principal delegation (RFC 8693 sub + act.sub, SPIFFE/SPIRE, Entra Agent ID, Okta Token Vault + XAA), zero token passthrough (RFC 8707 aud), user ∩ agent PDP checks, CIMD over DCR, and tamper-proof out-of-band HITL."
---

# Enterprise Identity, Delegation & Authorization

Agents must never act as anonymous superusers or hold shared credentials. Every action requires cryptographic provenance of **who delegated the task** (`sub`) and **which workload executed it** (`act.sub`), enforced fail-closed at every tool boundary.

## 1. Ban Static Keys & Enforce Dual-Principal Delegation

- **Hard Ban:** Static API keys, long-lived bearer tokens, and shared admin service accounts in agent runtimes or MCP servers are prohibited.
- **Dual-Principal Token Exchange (OAuth 2.0 RFC 8693):** Exchange the caller's token at the gateway/STS for a short-lived, scope-attenuated delegation token containing:
  - `sub`: Authenticated human principal (or originating batch identity).
  - `act.sub`: Cryptographically attested agent workload identity.
- **Workload Identity Providers:**
  - **Kubernetes / Hybrid:** **SPIFFE / SPIRE** SVIDs (X.509 or JWT) attested per pod/sandbox.
  - **Enterprise IdP Native:** **Microsoft Entra Agent ID** or **Okta Token Vault + Cross-App Access (XAA)** for SaaS/MCP delegation.

## 2. Zero Token Passthrough & Strict Claim Validation

Never forward an upstream user access token verbatim to downstream APIs or MCP servers ("token passthrough" breaks audience isolation and enables confused-deputy attacks).

On **every** token exchange and resource-server/MCP boundary, validate:
1. **`iss`**: Exact match against trusted authorization server / SPIFFE trust domain.
2. **`aud` (RFC 8707 Resource Indicators)**: Token audience MUST bind strictly to the target downstream service/MCP server URI.
3. **`exp` / `nbf` / `jti`**: Short TTL (e.g., 60–300s), clock-skew bounded, replay-checked for high-risk ops.
4. **`scope` / claims**: Downscoped strictly to the minimum required for the current sub-task.

## 3. Effective-Permission Intersection (`user ∩ agent`) & Fail-Closed PDP

An agent's effective authority is strictly the **intersection** of what the human is permitted to do and what the agent workload is allowlisted to perform:

`effective_permissions = permissions(sub) ∩ policy_envelope(act.sub)`

- **Per-Tool-Call External PDP:** Before executing *any* tool call, invoke an external Policy Decision Point—**OpenFGA** (ReBAC), **AWS Cedar**, **OPA** (Rego), **Cerbos**, or **Permit.io**—passing `(sub, act.sub, tool_name, resource_id, context)`.
- **Fail-Closed Default:** Any PDP timeout, network error, missing claim, or schema mismatch MUST deny execution (`DENY`), log a structured denial event, and never fall back to allow.

## 4. Client Registration & MCP Protocol Auth

- **CIMD over Open DCR:** Require **Client ID Metadata Documents (CIMD)** (`https://...` verifiable metadata URLs + cryptographic client assertions) instead of open Dynamic Client Registration (DCR), which exposes MCP/OAuth servers to unverified client sprawl and redirect URI spoofing.
- **Protocol Requirement:** Use **MCP Streamable HTTP (`2025-11-25` / `2026-07-28`)** with OAuth 2.1 + PKCE + RFC 8707 `resource` binding. Deprecated HTTP+SSE (`2024-11-05`) and uncontainerized host `stdio` MCP servers are banned in production.

## 5. Tamper-Proof Out-of-Band HITL Approvals

Never treat in-band chat messages ("Yes, go ahead") or LLM-generated confirmation flags as authorization for sensitive writes, financial transfers, or destructive actions.

Use **out-of-band, cryptographically bound Human-in-the-Loop (HITL)** mechanisms:
- **OpenID CIBA** (Client-Initiated Backchannel Authentication) push approval to the human's registered authenticator, binding the exact action hash (`binding_message` / structured authorization details).
- **Temporal Signals / Updates** signed or authenticated via IdP session callback from an external approval UI.
- **`withHuman` / durable interrupt gates** tied to an immutable action payload hash (`sha256(tool_name + canonical_args + sub + act.sub)`), rejecting execution if arguments mutate after approval.
