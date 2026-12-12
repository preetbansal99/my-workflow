# Overlay: Permission-Aware Enterprise RAG

Three-tier enterprise Retrieval-Augmented Generation architecture enforcing document-level ACLs, fail-closed policy evaluation, embedding/parser versioning, zero-downtime blue/green re-indexing, and automated CI revocation verification.

---

## 1. Three-Tier Enterprise RAG Selector

| Tier | Corpus & Org Scale | Vector + Search Engine | Authorization & Grounding Stack | Operational Profile |
|---|---|---|---|---|
| **Tier 1** | `< 5M` chunks, SQL-first SaaS / internal KB | **Postgres `pgvectorscale`** (StreamingDiskANN + SBQ) + `tsvector` Hybrid RRF | Native **PostgreSQL Row-Level Security (RLS)** (`FORCE ROW LEVEL SECURITY` on `tenant_id` + `acl_principals`) | Single Postgres cluster; zero external ReBAC sync lag for row-level policies |
| **Tier 2** | `5M – 100M` chunks, multi-source SaaS (SharePoint, GDrive, Confluence, Slack, Jira) | **Onyx** or **PipesHub** connector plane + **Qdrant / Weaviate / OpenSearch** | **OpenFGA (`list-objects`)** or **SpiceDB (`CheckBulkPermissions`)** pre/post-filter authorization | Real-time permission graph sync across heterogeneous enterprise IdPs & SaaS ACLs |
| **Tier 3** | `100M+` chunks, multi-hop entity synthesis, strict zero-hallucination citations | **Milvus** (partition-key multi-tenancy + RBAC) + **LightRAG / Knowledge Graph** | Entity/edge-level ACL inheritance + **NLI Citation Verification Gate** (cross-encoder entailment check) | Dedicated GPU ingestion/NLI serving; highest auditability for legal, healthcare, and finance |

---

## 2. Mandatory Enterprise RAG Rules

### Rule 1: Fail-Closed on ACL Timeout or Missing Principal Context
- **Never** fall back to unfiltered semantic search when OpenFGA (`list-objects`), SpiceDB (`CheckBulkPermissions`), or Postgres session GUCs (`app.tenant_id`, `app.acl_groups`) time out, return an error, or are empty.
- Hard timeout budget: `150ms` for ACL resolution. On timeout or policy engine failure, return **0 chunks** and log a high-severity security telemetry event.

### Rule 2: Ban Live SQL / ERP Rows from Vector Embeddings
- **Never** embed volatile transactional records—live ERP inventory, GL ledger balances, customer account status, live pricing, SLA timers, or HR payroll rows—into vector stores.
- Embeddings lag mutations and leak stale/unauthorized state. Query volatile facts deterministically via permission-checked **MCP / API tools** (`overlays/identity-mcp-gateway/`). Reserve RAG strictly for unstructured/semi-structured documents (policies, SOPs, engineering specs, contracts, tickets, manuals).

### Rule 3: Version `embedding_model_version` + `parser_version`
- Every ingested chunk row/payload MUST store:
  - `embedding_model_version` (e.g., `text-embedding-3-large@2026-01` or `bge-m3@1.0`)
  - `parser_version` (e.g., `docling@2.14.0` or `unstructured@0.16`)
  - `content_sha256` & `ingested_at`
- **All vector queries MUST include `WHERE embedding_model_version = $current_model_version`** so mixed embedding spaces never corrupt cosine rankings during gradual migrations.

### Rule 4: Blue/Green Alias Re-Indexing
When upgrading chunking strategies, `parser_version`, or `embedding_model_version`:
1. Provision shadow index/collection (`kb_chunks_green_v2`) alongside live `kb_chunks_blue_v1`.
2. Backfill with the new parser + embedding model while dual-writing incremental CDC updates to both indexes.
3. Run automated recall, latency, and **ACL parity tests** against `kb_chunks_green_v2`.
4. Flip the collection alias / Postgres view (`kb_chunks_active`) atomically in a single metadata transaction.
5. Keep `kb_chunks_blue_v1` warm for 48 hours for instant rollback before decommission.

### Rule 5: Continuous CI & Canary Revocation Tests
- Execute `overlays/permission-aware-rag/rag-rls-revocation-test.sql` (and Tier 2/3 OpenFGA/SpiceDB equivalents) on **every CI build** touching migrations, retrieval queries, or ingestion pipelines, plus synthetic canary probes every 5 minutes in production.
- Verify that:
  1. Cross-tenant queries return **0 chunks**.
  2. Immediately after removing a user from a security group (`grp:finance-confidential`), retrieval returns **0 chunks** (without waiting for batch vector re-indexing).
  3. Revoked/tombstoned documents (`status = 'revoked'`) return **0 chunks**.
  4. Missing/reset session tenant context fails closed (**0 chunks**).

---

## 3. Tier-Specific Implementation Notes

- **Tier 1 (`pgvectorscale` + RLS):** Set `SET LOCAL app.tenant_id = ...`, `SET LOCAL app.principal_id = ...`, and `SET LOCAL app.acl_groups = ...` inside the same read-only `BEGIN ... COMMIT` transaction using parameterized `set_config(..., true)`. Never rely on `WHERE` clauses in application code alone—enforce `ALTER TABLE ... FORCE ROW LEVEL SECURITY`.
- **Tier 2 (`Onyx / PipesHub` + `OpenFGA / SpiceDB`):** For corpora where a user can read `< 10,000` documents, call OpenFGA `list-objects` and pass allowed `doc_id`s as a Qdrant/OpenSearch pre-filter. For large corpora (`> 10,000` accessible docs), retrieve `top_k * 4` candidates filtered by `tenant_id` + `acl_bucket`, then run `SpiceDB CheckBulkPermissions` (or OpenFGA BatchCheck) and discard unauthorized chunks **before** returning anything to the LLM context.
- **Tier 3 (`Milvus` + `LightRAG` + `NLI Gate`):** Propagate source document ACLs onto extracted KG nodes and edges (`allowed_principals`); a graph edge connecting two documents is traversable **only** if the principal holds read permission on *both* source documents. Before emitting the final answer, run an NLI cross-encoder verifying every cited claim is entailed (`entailment_score >= 0.80`) by the authorized chunks.

---

## 4. Required Environment Variables

```env
RAG_TIER=1
RAG_POSTGRES_URI=postgresql://rag_reader@postgres.internal:5432/enterprise_rag
RAG_EMBEDDING_MODEL_VERSION=bge-m3@1.0
RAG_PARSER_VERSION=docling@2.14.0
RAG_ACTIVE_COLLECTION_ALIAS=kb_chunks_active
OPENFGA_API_URL=https://openfga.platform.svc.cluster.local:8080
SPICEDB_GRPC_ENDPOINT=spicedb.platform.svc.cluster.local:50051
ACL_CHECK_TIMEOUT_MS=150
NLI_GATE_ENDPOINT=http://nli-verifier.inference.svc.cluster.local:8000/verify
NLI_ENTAILMENT_THRESHOLD=0.80
```
