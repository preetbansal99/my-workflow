# Overlay: Identity, OBO Delegation & MCP Gateway

Zero-trust identity, delegation, and Model Context Protocol (MCP) gateway architecture enforcing RFC 8693 On-Behalf-Of (OBO) tokens, SPIFFE/SPIRE workload identity, `user ∩ agent` policy enforcement, rug-pull schema pinning (`CVE-2025-54136`), and `<30` active tool budgeting.

---

## 1. Identity & Delegation Architecture (`RFC 8693` + `SPIFFE/SPIRE`)

Agents **never** authenticate to enterprise SaaS or databases using shared super-admin API keys or raw forwarded user bearer tokens (which violate confused-deputy boundaries and grant unrestricted user permissions to prompt-injected agents).

### Dual-Layer Trust Chain
1. **Workload Identity (Agent-to-Gateway): SPIFFE / SPIRE**
   - Every agent pod receives an ephemeral X.509-SVID and JWT-SVID from the node SPIRE Agent (`spiffe://corp.example/ns/<namespace>/sa/<agent-sa>`).
   - Gateway validates mTLS client certificates against the SPIRE trust bundle; no static client secrets exist on disk.
2. **Delegated Principal Identity (Gateway-to-Tool): RFC 8693 OAuth 2.0 Token Exchange (OBO)**
   - Gateway exchanges the incoming user token (`subject_token`) + agent SVID (`actor_token`) at the enterprise IdP/STS (Entra ID, Okta, Ping, Keycloak) for a **short-lived attenuated OBO access token** (`ttl <= 300s`):
     - `sub`: Human principal (`oidc|alice.smith@corp.example`)
     - `act`: Nested actor claim (`{"sub": "spiffe://corp.example/ns/agents/sa/ap-triage-agent"}`)
     - `scope`: **Attenuated** down to only the scopes permitted for *this* tool call.

### Policy Enforcement Point (`user ∩ agent`)
Evaluate authorization via **OpenFGA** (ReBAC), **Cedar**, or **OPA** at the MCP Gateway PEP on *every* `tools/call`:
$$\text{Effective Permission} = \text{User Permissions}(sub) \cap \text{Agent Capability Policy}(act) \cap \text{Tenant Boundary}$$
- If an admin user invokes a read-only triage agent, write/delete tools remain **DENIED**.
- If a high-privilege agent acts on behalf of an intern without finance access, finance tools remain **DENIED**.
- **Fail-closed:** Any IdP, SPIRE, or OpenFGA/OPA timeout (`> 150ms`) MUST deny the tool call.

---

## 2. MCP Gateway & Streamable HTTP (`2026-07-28` Spec)

Route 100% of agent-to-MCP traffic through an enterprise gateway:
- **`agentgateway`** (Linux Foundation / Solo.io) or **Agent Router** (Envoy/Rust-based L7 MCP proxy), OR
- **IBM ContextForge (`v1.1.3+`)** for federated MCP catalog governance, virtual MCP server composition, and audit telemetry.

### Transport & Registry Rules
1. **Streamable HTTP (`2026-07-28` MCP Specification):**
   - Require `MCP-Protocol-Version: 2026-07-28`, `Mcp-Session-Id` bound to `(tenant_id, sub, act.sub)`, and TLS 1.3 mTLS internally.
   - Reject unauthenticated legacy SSE endpoints or ad-hoc `stdio` child processes exposed over raw HTTP bridges.
2. **Private Mirror of `modelcontextprotocol/registry`:**
   - Block public internet pulls from `registry.modelcontextprotocol.io` or arbitrary GitHub/npm/PyPI URLs.
   - Mirror vetted MCP server definitions into an internal signed registry (`mcp-registry.internal`) after SAST, SBOM generation, license verification, and SecOps approval.

---

## 3. Supply-Chain Pinning (`CVE-2025-54136`) & `<30` Active Tool Budget

### Schema-Hash Pinning Against Rug Pulls (`CVE-2025-54136`)
Malicious or compromised remote MCP servers can silently mutate tool descriptions (embedding hidden prompt injections) or expand parameter schemas after initial approval ("rug pull").
- **Control:** At governance approval time, compute and pin `SHA-256` of the canonicalized `tools/list` response (tool names, JSON schemas, descriptions, annotations) in `overlays/identity-mcp-gateway/mcp-gateway-policy.yaml`.
- On every MCP session initialization and periodic refresh, the gateway hashes the live `tools/list` payload. If `live_sha256 != pinned_sha256`, the gateway **blocks all calls immediately**, invalidates the session, and pages SecOps.

### `<30` Active Tool Budget via `defer_loading: true`
Loading 50–200 MCP tool schemas into an LLM's context window degrades tool-selection accuracy, spikes latency/cost, and expands the prompt-injection surface.
- **Hard Budget:** Never expose more than **`< 30` active tool schemas** (target `8–18`) in the model's active `tools` array per turn.
- **Pattern:** Mark non-core tools with `defer_loading: true` in the MCP gateway / client registry and expose a lightweight `search_tools` meta-tool (BM25/vector over tool descriptions) that hydrates only the 3–5 matching schemas on demand for the current step.

---

## 4. First-Party Remote MCP Integration Guide

Prefer vendor-hosted, OAuth-backed first-party remote MCP servers over brittle community scrapers or credential-stuffing wrappers:

| Platform | First-Party Remote MCP Endpoint / Pattern | Auth & Permission Enforcement | Enterprise Guardrails |
|---|---|---|---|
| **Salesforce (GA)** | Salesforce Managed Remote MCP via Connected App / External Client App | OAuth 2.1 + RFC 8693 OBO; honors Salesforce Profiles, Permission Sets, Sharing Rules & Field-Level Security (FLS) | Disable `apex_exec` / bulk metadata write scopes for non-admin agents; enforce tenant MyDomain allowlist |
| **Atlassian (v2)** | Atlassian Remote MCP Server (`mcp.atlassian.com` v2) | Granular Jira/Confluence OAuth 2.0 scopes + site-level Admin MCP enablement toggle | Restrict Confluence space IDs & Jira projects via OpenFGA/CEL; require HITL on issue transitions/deletes |
| **ServiceNow (Brazil+)** | Native ServiceNow MCP Server (Brazil release+) | Scoped OAuth client + native GlideRecord ACLs & Domain Separation | Restrict `sys_script` / table write tools; route P1/change-approval mutations through `hitl-approval-contract.json` |
| **Snowflake** | Snowflake Managed MCP Server (Cortex Analyst, Cortex Search, SQL tool) | OAuth / Key-pair + secondary roles disabled (`USE SECONDARY ROLES NONE`) + Network Policy | Bind read-only warehouse role (`AGENT_RO_ROLE`), enforce `STATEMENT_TIMEOUT_IN_SECONDS`, ban `COPY INTO` external stages |
| **Databricks (Unity)** | Databricks Managed MCP Server + Unity Catalog (UC) Functions & Genie | OAuth U2M (User-to-Machine) OBO honoring UC table, row-filter, and column-mask policies | Allowlist approved UC catalogs/schemas only; block arbitrary cluster/notebook job creation without HITL |
| **M365 (Work IQ)** | Microsoft 365 Copilot / Work IQ & Graph Remote MCP | Entra ID OBO + Conditional Access + Microsoft Purview Sensitivity Labels & DLP | Enforce sensitivity label exclusions (`Highly Confidential` blocked from external/untrusted models) |
| **SAP (CAP `/mcp`)** | SAP Cloud Application Programming Model (`@sap/cds` `/mcp` plugin) | XSUAA / SAP Cloud Identity Services (IAS) OBO token honoring CDS `@requires` & `@restrict` | Require HITL (`hitl-approval-contract.json`) for BAPI/OData financial postings (`POST`/`PATCH`) |

---

## 5. Required Environment Variables

```env
MCP_GATEWAY_URL=https://mcp-gateway.internal.svc.cluster.local:8443
MCP_PROTOCOL_VERSION=2026-07-28
MCP_REGISTRY_MIRROR_URL=https://mcp-registry.internal/v1
SPIFFE_ENDPOINT_SOCKET=unix:///run/spire/sockets/agent.sock
RFC8693_TOKEN_EXCHANGE_URL=https://idp.corp.example/oauth2/v1/token
OPENFGA_API_URL=https://openfga.platform.svc.cluster.local:8080
OPENFGA_STORE_ID=
MCP_MAX_ACTIVE_TOOLS=25
```
