# Overlay: Agency Multi-Client Hosting, Dashboards & Operations

Operational blueprint for agencies deploying and managing SMB AI agents across **1–15 bespoke clients** or **15+ vertical SaaS/white-label clients** without runaway ops burden or cross-tenant data leaks.

---

## 1. Tenancy Split Architecture

| Client Count | Tenancy Model | Infrastructure & Cost Isolation | Workflow Engine Rule |
|---|---|---|---|
| **1 – 15 clients** (Custom SMB builds) | **Isolated Single-Tenant** | Dedicated **Coolify** stack per client on **Hetzner CX33** + `core/templates/docker-compose.coolify.yml` | Bespoke TS/Python app or `activepieces/activepieces` (MIT) |
| **15+ clients** (Vertical niche) | **Multi-Tenant Shared Control Plane** | Shared Postgres with strict **RLS** (`core/templates/rls-tenant-migration.sql`) + per-tenant **OpenRouter** or **Maxim Bifrost** keys | `activepieces/activepieces` (MIT) **only** — NEVER resell n8n or Dify multi-tenant |

### 1–15 Clients: Isolated Single-Tenant Stack
- **Compute:** Deploy each client as an isolated Coolify project/stack on **Hetzner CX33** (predictable fixed EUR/USD cost, hard container memory/CPU limits, zero noisy-neighbor blast radius).
- **Separate-Node Monitoring:** Host **Uptime Kuma v2** on a *separate* monitoring node (never on the same VPS it monitors) with push heartbeats for worker queues, webhook endpoints, and `debug_token` health checks.
- **Off-Box Backups:** Schedule encrypted daily `pg_dump` backups shipped off-box to S3-compatible object storage (Cloudflare R2, Backblaze B2, or Hetzner Object Storage) with monthly restore verification.

### 15+ Clients: Multi-Tenant Vertical Platform
- **Postgres RLS Isolation:** Use `core/templates/rls-tenant-migration.sql` so every DB query runs inside a transaction after `SELECT set_config('app.tenant_id', $1, true)` with `FORCE ROW LEVEL SECURITY` and `WITH CHECK` policies.
- **Per-Tenant LLM Keys & Caps:** Issue one **OpenRouter** API key per tenant (`limit_reset: "daily"`, hard USD cap) or route through self-hosted **Maxim Bifrost** with per-tenant virtual keys, budgets, and fallback rules so one tenant's traffic spike never drains another's quota.

---

## 2. Owner Dashboard Options

Never give business owners raw JSON files, database consoles, or system-prompt editors. Pick one owner-facing surface matching their workflow:

| Dashboard Option | Best For | Key Guardrails |
|---|---|---|
| **Chatwoot (v4.19+)** | Omnichannel WhatsApp/Web/Email inbox & live takeover | `pending` -> `open` + `needs-human` pause; private internal notes |
| **NocoDB / Baserow** | Owner-editable hours, services, prices, FAQ tables | Lock header schema/types; enforce empty-row guard (`rows.length === 0` aborts sync) |
| **Directus** | Multi-location SMBs needing role-based approvals & audit trails | Read-only billing views + explicit Tier 3 approval collections |
| **Openlivery** | Local food, courier, and delivery SMBs | Deterministic order/dispatch state separate from AI chat turns |
| **Voysse** | Voice-heavy SMBs needing call recordings, transcripts & missed-call triage | Pairs with `voice-receptionist` overlay; enforces DNC/TCPA flags |

---

## 3. Daily Owner Digest Template

Send once daily at business close (e.g., `19:30` local time) via WhatsApp template, email, or Slack—giving the owner complete visibility and 1-click confidence:

```text
Daily AI Receptionist Summary — {{BUSINESS_NAME}} ({{DATE}})

• Leads Captured: {{NEW_LEADS_COUNT}} (Deduplicated: {{DEDUPED_COUNT}})
• Bookings Confirmed: {{BOOKINGS_CONFIRMED}} ({{BOOKINGS_CANCELLED}} cancelled)
• Human Escalations (needs-human): {{ESCALATIONS_COUNT}}
• Payment Links Paid: {{PAYMENTS_COUNT}} ({{PAYMENTS_TOTAL_FORMATTED}})
• AI Spend Today: ${{SPEND_TODAY_USD}} / ${{DAILY_CAP_USD}} cap
• Bot Status: {{AGENT_ENABLED_STATUS}} (Reply "PAUSE AI" or toggle dashboard switch anytime)

Open escalations requiring callback:
{{ESCALATION_LINKS_OR_NONE}}
```

---

## 4. Handoff & Commercial Boundaries

Use `overlays/agency-multi-client/handoff-checklist.md` before declaring go-live. It enforces client asset ownership (Meta Business Portfolio, WABA, Domain, Stripe/Razorpay, Google Production OAuth), dual kill-switch testing, and the strict boundary between the **30-day bug-fix warranty** and **ongoing monthly retainer**.

---

## 5. Required Environment Variables

```env
COOLIFY_API_URL=
COOLIFY_API_TOKEN=
UPTIME_KUMA_PUSH_URL=
BACKUP_S3_BUCKET=
BACKUP_S3_ENDPOINT=
BACKUP_S3_ACCESS_KEY_ID=
BACKUP_S3_SECRET_ACCESS_KEY=
BIFROST_BASE_URL=
OWNER_DIGEST_CHANNEL=whatsapp
OWNER_DIGEST_TARGET=
```
