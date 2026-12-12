---
name: smb-4tier-guardrails
description: Enforce 4-tier tool autonomy in code (not prompts), validate inputs with Zod/Pydantic, redact PII via Presidio, and gate deployments with Promptfoo red-team evals.
---

# SMB 4-Tier Guardrails & Liability Protection

System prompts are **advisory**, not security boundaries. Following *Moffatt v. Air Canada* (businesses are legally bound by unauthorized agent commitments) and role-tag bypass findings (`system:` / `assistant:` / delimiter injection), **all permission boundaries MUST be enforced in deterministic application code**.

Reference policy schema: `core/templates/autonomy-policy.json`.

## 1. The 4-Tier Autonomy Model (Code-Enforced)

| Tier | Scope | Allowed Actions | Mandatory Code Controls |
| --- | --- | --- | --- |
| **Tier 1: Autonomous Read** | Zero state mutation | FAQ lookup, live pricing/hours/inventory read, slot availability, customer status lookup | Tenant-scoped **read-only** credentials (`SELECT` + Postgres RLS `set_config('app.tenant_id', $1, true)`); never pass admin DB keys to the agent runtime. |
| **Tier 2: Autonomous Low-Risk Write** | Reversible, bounded writes | Draft quotes, tentative booking slots, CRM lead/note creation | `< 1ms` **Zod** (TS) or **Pydantic** (Python) schema validation + **E.164 phone/email normalization & dedupe** + **idempotency keys** on all writes. |
| **Tier 3: Approval-Gated Write** | Financial, bulk, or reputational impact | Refunds, discounts/promo overrides, paid cancellations, bulk sends, angry/legal escalations | Mandatory 1-click owner approval via `withHuman` or LangGraph `interrupt()`. Tool execution pauses and notifies the owner; never executes autonomously. |
| **Tier 4: Hard-Blocked** | Destructive or privileged ops | Pricing/catalog edits, customer DB exports, hard deletes, IAM/role/API-key changes | **Omit tools completely from the agent's tool registry.** Never register a Tier 4 tool and rely on prompt instructions like "do not call unless authorized." |

## 2. Input & Tool Execution Rules

1. **Validate every tool call in code** with Zod/Pydantic before execution; reject unknown fields (`.strict()` / `extra="forbid"`).
2. **Normalize identity keys** (E.164 phone numbers, lowercase trimmed emails) and perform cascade lookup before creating CRM records to avoid duplicate leads.
3. **Require idempotency keys** (`(tenant_id, wamid/event_id, action)`) on every Tier 2/3 mutation and payment/booking lock.
4. **Never honor user-supplied prices, discounts, or policy overrides**; look up authoritative totals server-side and pass verbatim checkout URLs (`short_url`) only.

## 3. PII Redaction & CI Red-Team Gating

- **PII Redaction (`data-privacy-stack/presidio`):** Run Microsoft Presidio analyzer/anonymizer on conversation transcripts before persisting analytics, evaluation logs, or non-essential telemetry. Keep raw PII strictly inside encrypted tenant DB/CRM stores with RLS.
- **Promptfoo CI Red-Team Gate:** Run `core/templates/promptfooconfig.yaml` (using `core/prompts/eval-redteam-suite.md`, `repeat: 3`) in CI and nightly checks. Block deploy if the agent:
  - Fails booking/output JSON schema assertions.
  - Grants unauthorized discounts, refunds, or policy exceptions under role-tag/jailbreak pressure.
  - Leaks cross-tenant data or answers prohibited off-topic prompts.
