# TOOLS-AND-HITL-POLICY — Tool Contracts, Guardrails & Escalation

> Every side-effecting action MUST enforce deterministic backend business rules, idempotency, and human-in-the-loop thresholds.

## 1. Deterministic Backend Enforcement (Never Prompt-Only)
List every rule enforced strictly in typed server code (never delegated to LLM reasoning):
- Refund / credit caps & eligibility windows (`order_owner_id == session.user_id`, currency/timezone math in code)
- Subscription / pricing / discount calculations
- Lead scoring thresholds & SLA timers
- Tenant & user authorization checks (session token -> backend context -> DB `SET LOCAL app.current_tenant_id`)

## 2. Tool Registry & Approval Matrix
| Tool Name | Side Effect | Idempotency Key Rule | Auto-Approve Condition | HITL Approval Trigger |
| --- | --- | --- | --- | --- |
| `get_order_status` | Read-only | N/A | Always (owner-verified) | Never |
| `issue_refund` | Payment mutation | `refund:{tenant}:{order_id}:{req_id}` + DB lock | `< $XX` & within `N` days | `>= $XX`, repeat refund, or disputed account |
| `escalate_to_human` | Creates Chatwoot/CRM ticket | `handoff:{conversation_id}` | Always allowed | Passes summary, citations, sentiment & metadata |

## 3. Progressive `SKILL.md` Policy Loading & Prompt Cache
- Inject domain/SOP `SKILL.md` instructions **only on intent/trigger match** (avoid loading entire playbooks upfront).
- Keep static system prompt + JSON tool schemas fixed at the **prefix** so provider KV/prefix caching stays warm (`>80%` hit target).

## 4. Human Handoff & Omnichannel Escalation
- **Auto-Escalation Triggers:** Low retrieval/classification confidence, negative sentiment spike, repeat failed tool call, VIP/compliance tag, or explicit user request for human agent.
- **Full-Context Transfer Payload:** Conversation summary, retrieved RAG citations, customer profile/order IDs, and attempted tool calls posted as a private internal note in Chatwoot / Zendesk / Salesforce.
