# KNOWLEDGE-INGESTION-SPEC — Enterprise RAG & Freshness Pipeline

> Define sources, PII scrubbing, chunking, indexing, freshness/effective-date rules, and right-to-delete reconciliation.

## 1. Source Connectors & Incremental Sync
- **Connectors:** Docs/PDF/DOCX (`Docling`), Web/Docs crawl (`Firecrawl`), Help Center / Notion / Confluence / CRM KB
- **Delta Sync Engine:** `CocoIndex` (content-hash delta sync — skip unchanged docs, re-index only modified/added documents, soft-delete removed sources)

## 2. Pre-Chunking PII Redaction & Normalization
- **Mandatory Ordering:** Parse (`Docling` / HTML cleaner) -> **Run Microsoft Presidio PII redaction BEFORE chunking** -> Chunk -> Embed.
- **PII Entities & Policy:** `<PERSON, EMAIL_ADDRESS, PHONE_NUMBER, CREDIT_CARD, GOVERNMENT_ID, ...>` (mask, tokenize, or drop; never leak across chunk boundaries)

## 3. Chunking, Hybrid Retrieval & Reranking
- **Chunk Strategy:** Structure-aware headings/sections (preserve parent document title, URL, section breadcrumb, and table structure)
- **Required Metadata Schema per Chunk:**
  - `tenant_id` (UUID, required)
  - `document_id`, `source_uri`, `acl_principals`
  - `effective_date`, `version`, `is_active` (boolean)
- **Retrieval Pipeline:**
  1. Pre-filter `tenant_id` + `is_active = true` + ACLs + current `effective_date`
  2. Hybrid retrieval: BM25 (`ParadeDB` / sparse) + dense embeddings fused with **Reciprocal Rank Fusion (RRF)**
  3. Cross-encoder rerank (`AnswerDotAI/rerankers` / Cohere / BGE reranker)

## 4. Citations, Grounding & Right-to-Delete Outbox
- **Inline Citations:** Every factual claim must map to retrieved chunk IDs/URLs; validate grounding with span checks (`LettuceDetect`)
- **Delete Outbox & Reconciliation:** Source deletion writes to transactional `deletion_outbox` table + nightly reconciliation sweep comparing Postgres chunks against vector index IDs
