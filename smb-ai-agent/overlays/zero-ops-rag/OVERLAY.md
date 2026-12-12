# Overlay: Zero-Ops Knowledge & Hybrid RAG

Right-sized knowledge architecture for SMB AI agents across three operational tiers—avoiding vector databases altogether when a prompt-cached handbook suffices, and enforcing strict live-tool boundaries for volatile data.

---

## 0. Golden Rule: Never Embed Fast-Changing Operational Data

**NEVER embed fast-changing prices, business hours, live inventory, menu availability, or appointment slots in vector chunks.**

Embeddings lag behind edits and cause confident price/availability hallucinations (legal liability under *Moffatt v. Air Canada*). Always query volatile facts deterministically at runtime via live tools:
- **Prices / Services / Hours:** Query live Postgres / NocoDB / Baserow / Google Sheets API tool.
- **Inventory / Stock:** Query live Shopify Admin/Storefront API or POS SQL view.
- **Availability:** Query live Cal.com / booking API with distributed mutex.

Reserve knowledge tiers strictly for **semi-static narrative content**: policies, FAQs, service descriptions, prep/aftercare instructions, manuals, and warranty terms.

---

## 1. Tier Selector

| Tier | Corpus Size & Edit Pattern | Recommended Architecture | Ops Overhead |
|---|---|---|---|
| **Tier 1** | `< 30k` tokens (most local SMBs) | **Skip RAG.** Static prompt-cached handbook prefix | Zero DB/sync ops |
| **Tier 2** | `30k – 500k` tokens (catalogs, clinics, multi-branch) | **Supabase `pgvector` v1.0 + `tsvector` RRF** (`hybrid-rag-supabase.sql`) or **Turso `vector8()` + Tantivy** | Low (SQL-only) |
| **Tier 3** | Frequent owner edits / PDFs / DOCX / Help Center | **Docling + Firecrawl + CocoIndex** delta sync via webhooks & Drive `changes.watch` | Event-driven zero-ops |

---

## 2. Tier 1 (< 30k Tokens): Prompt-Cache Template (No Vector DB)

If the entire SMB handbook, FAQs, and policies fit under **30,000 tokens**, do **not** deploy embeddings or chunking. Place the static handbook at the **very top** of the system prompt (before any per-user context, conversation history, or dynamic timestamps) so provider prompt caching yields **~80–90% input token savings**.

### Prompt-Cache Prefix Template

```text
<STATIC_SYSTEM_PREFIX>
You are the scoped customer assistant for {{BUSINESS_NAME}}.
Rules:
1. Answer ONLY from <BUSINESS_HANDBOOK> and deterministic tool outputs.
2. NEVER invent prices, hours, or availability—always call `get_live_catalog` / `get_live_hours` / `check_slots`.
3. Refuse off-topic requests politely and escalate complaints or refunds via `escalate_to_human`.
4. Cite the matching handbook section ID when stating policies (e.g., [POL-REFUND]).

<BUSINESS_HANDBOOK version="{{HANDBOOK_VERSION}}">
[POL-CANCEL] ...
[POL-REFUND] ...
[SVC-PREP] ...
</BUSINESS_HANDBOOK>
</STATIC_SYSTEM_PREFIX>

<!-- DYNAMIC TURN CONTEXT GOES BELOW THIS LINE ONLY -->
<TURN_CONTEXT channel="{{CHANNEL}}" customer_tz="{{TIMEZONE}}" />
```

---

## 3. Tier 2 (30k–500k Tokens): Hybrid Search + Citations

### Option A: Supabase `pgvector` v1.0 + `tsvector` RRF (Default)
Deploy `overlays/zero-ops-rag/hybrid-rag-supabase.sql`. It provides:
- **Pre-filtered Hybrid Search:** Filters `tenant_id = app.tenant_id` AND `status = 'active'` *before* ranking so archived/draft policies never leak into answers.
- **Reciprocal Rank Fusion (RRF):** Combines dense cosine similarity (`pgvector` HNSW) with sparse lexical matching (`tsvector` GIN + `websearch_to_tsquery`) using `1.0 / (rrf_k + rank)`—catching exact SKU codes, medication names, and street names that pure embeddings miss.
- **Mandatory Chunk Citations:** Every returned row includes `doc_id`, `chunk_index`, `source_title`, `source_url`, and `section_heading` so the agent can cite exact sources and the owner can audit bad answers.

### Option B: Turso (`libsql`) `vector8()` + Tantivy FTS (Edge / Embedded SQLite)
For lightweight single-tenant deployments without Postgres:
- Store quantized 8-bit vectors with Turso native `F8_BLOB` (`vector8()`) + DiskANN vector index alongside Turso/Tantivy full-text search.
- Apply identical `status = 'active'` pre-filtering and `doc_id` / `chunk_index` citation columns, fusing top-K vector and FTS ranks in application code with `1 / (60 + rank)`.

---

## 4. Tier 3: Zero-Ops Event-Driven Delta Sync

When owners actively update PDFs, Google Docs, Notion pages, websites, or Shopify product descriptions:

1. **Parsing & Crawling:**
   - **Docling:** Convert uploaded PDFs, DOCX, and multi-column tables into clean heading-aware Markdown (preserving section headers for `section_heading` citations).
   - **Firecrawl:** Crawl public help centers / policy pages into clean Markdown on webhook or schedule.
2. **Incremental Delta Sync with CocoIndex:**
   - Use **CocoIndex** to track content hashes (`content_hash`) per document/chunk. Only changed or newly added chunks are re-embedded; deleted or superseded documents flip `status = 'archived'` atomically (never serve half-updated documents).
3. **Event-Driven Triggers (No Blind Hourly Re-Crawls):**
   - **Google Drive (`changes.watch`):** Subscribe to Drive push notifications on the owner's designated KB folder. **Renew the `changes.watch` channel every 12–24 hours** via cron/scheduler (Drive watch channels expire after ~24h/7d depending on resource).
   - **Notion Webhooks:** Listen for `page.content_updated` / `database.schema_updated` events (verify webhook signature, debounce 10s, trigger CocoIndex sync for that `page_id`).
   - **Shopify (`products/update`):** Verify `X-Shopify-Hmac-Sha256`, re-index only descriptive product copy/specs/care guides—**strip price and inventory fields** from embedded text so the live Shopify API remains sole truth for pricing and stock.

---

## 5. Required Environment Variables

```env
RAG_TIER=2
SUPABASE_URL=
SUPABASE_SERVICE_ROLE_KEY=
TURSO_DATABASE_URL=
TURSO_AUTH_TOKEN=
FIRECRAWL_API_KEY=
GOOGLE_DRIVE_WATCH_CHANNEL_URL=
NOTION_WEBHOOK_SECRET=
SHOPIFY_STORE_DOMAIN=
SHOPIFY_WEBHOOK_SECRET=
```
