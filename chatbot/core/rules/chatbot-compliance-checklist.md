# Enterprise Chatbot Compliance Checklist (SOC 2 / GDPR / HIPAA)

> Mandatory compliance controls before onboarding production enterprise tenants.

## 1. Immutable Audit Logging (SOC 2 / HIPAA)
- Record an append-only audit log entry (`audit_events` table or WORM log sink) for:
  - Every LLM tool invocation (actor, `tenant_id`, tool name, validated input hash, outcome, idempotency key)
  - Every HITL approval / rejection (approver ID, timestamp, reason)
  - Every human handoff escalation and policy refusal
  - Admin config, prompt, knowledge-base upload/delete, and RBAC/ACL changes
- Exclude raw unredacted PII/PHI secrets from application stdout logs.

## 2. GDPR Right-to-Delete Outbox & Vector Reconciliation
- **NEVER call `DELETE` on primary database rows without cascading/outbox cleanup of derived embeddings and caches.**
- Required pattern:
  1. Write deletion requests into a transactional **`deletion_outbox`** table (`tenant_id`, `document_id` / `user_id`, `requested_at`, `status`) inside the same DB transaction that marks the record deleted.
  2. Outbox worker deletes chunks from PostgreSQL/ParadeDB/Qdrant, purges Redis conversation caches, and removes gateway/object-store artifacts, then marks the outbox event `completed`.
  3. Run a **nightly vector-index reconciliation job** verifying zero orphaned vector chunks exist whose parent `document_id` or `user_id` is deleted or inactive.

## 3. Tenant Data Governance, Encryption & Retention
- Support configurable per-tenant transcript/log **retention TTL** (`30d`, `90d`, `365d`) enforced via scheduled purge jobs.
- Support optional **tenant BYOK (Bring Your Own Key)** or isolated encryption keys for regulated tenants (HIPAA/FinTech) and zero-data-retention (ZDR) flags on LLM gateway routes.
- Document subprocessor list (LLM providers, STT/TTS vendors, CRM integrations) and ensure zero training opt-out agreements are enabled at the gateway level.

## 4. Human Handoff Full-Context Contract
- When handing off to a human support agent (Chatwoot, Zendesk, Salesforce, Intercom):
  - Transfer structured conversation summary, exact user intent, retrieved chunk citations, confidence/sentiment reason, customer/order identifiers, and attempted tool calls in a single private agent note so the customer never repeats themselves.
