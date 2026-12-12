-- Zero-Ops Hybrid RAG Schema & RRF Search for Supabase / PostgreSQL (pgvector v1.0+)
-- Enforces:
--   1. Mandatory status = 'active' pre-filter (archived/draft docs never surface)
--   2. Transaction-scoped tenant isolation via app.tenant_id RLS
--   3. Dense (pgvector cosine) + Sparse (tsvector GIN) Reciprocal Rank Fusion (RRF)
--   4. Verifiable chunk citations (doc_id, chunk_index, source_title, source_url, section_heading)

CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Parent Documents Table
CREATE TABLE IF NOT EXISTS rag_documents (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       TEXT NOT NULL,
    external_id     TEXT NOT NULL,
    source_type     TEXT NOT NULL CHECK (source_type IN ('handbook', 'gdrive', 'notion', 'firecrawl', 'shopify_copy', 'pdf')),
    source_title    TEXT NOT NULL,
    source_url      TEXT,
    status          TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'draft', 'archived')),
    content_hash    TEXT NOT NULL,
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (tenant_id, source_type, external_id)
);

CREATE INDEX IF NOT EXISTS idx_rag_documents_tenant_status
    ON rag_documents (tenant_id, status);

-- 2. Chunks Table (1536-dim default; adjust dimension to match chosen embedding model)
CREATE TABLE IF NOT EXISTS rag_chunks (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id        TEXT NOT NULL,
    doc_id           UUID NOT NULL REFERENCES rag_documents (id) ON DELETE CASCADE,
    chunk_index      INTEGER NOT NULL CHECK (chunk_index >= 0),
    section_heading  TEXT,
    content          TEXT NOT NULL,
    content_hash     TEXT NOT NULL,
    status           TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'draft', 'archived')),
    embedding        vector(1536) NOT NULL,
    fts              tsvector GENERATED ALWAYS AS (
        to_tsvector('english', coalesce(section_heading, '') || ' ' || content)
    ) STORED,
    metadata         JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (doc_id, chunk_index)
);

-- Pre-filter and retrieval indexes
CREATE INDEX IF NOT EXISTS idx_rag_chunks_tenant_status
    ON rag_chunks (tenant_id, status);

CREATE INDEX IF NOT EXISTS idx_rag_chunks_fts_gin
    ON rag_chunks USING GIN (fts);

CREATE INDEX IF NOT EXISTS idx_rag_chunks_embedding_hnsw
    ON rag_chunks USING hnsw (embedding vector_cosine_ops)
    WITH (m = 16, ef_construction = 64);

-- 3. Strict Row-Level Security (transaction-scoped app.tenant_id)
ALTER TABLE rag_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE rag_documents FORCE ROW LEVEL SECURITY;

ALTER TABLE rag_chunks ENABLE ROW LEVEL SECURITY;
ALTER TABLE rag_chunks FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rag_documents_tenant_isolation ON rag_documents;
CREATE POLICY rag_documents_tenant_isolation ON rag_documents
    USING (tenant_id = current_setting('app.tenant_id', true))
    WITH CHECK (tenant_id = current_setting('app.tenant_id', true));

DROP POLICY IF EXISTS rag_chunks_tenant_isolation ON rag_chunks;
CREATE POLICY rag_chunks_tenant_isolation ON rag_chunks
    USING (tenant_id = current_setting('app.tenant_id', true))
    WITH CHECK (tenant_id = current_setting('app.tenant_id', true));

-- 4. Hybrid RRF Search Function with Mandatory status = 'active' Pre-Filter & Chunk Citations
CREATE OR REPLACE FUNCTION match_rag_chunks_rrf(
    query_text       TEXT,
    query_embedding  vector(1536),
    match_count      INTEGER DEFAULT 6,
    full_text_weight DOUBLE PRECISION DEFAULT 1.0,
    semantic_weight  DOUBLE PRECISION DEFAULT 1.0,
    rrf_k            INTEGER DEFAULT 60
)
RETURNS TABLE (
    chunk_id         UUID,
    doc_id           UUID,
    chunk_index      INTEGER,
    source_type      TEXT,
    source_title     TEXT,
    source_url       TEXT,
    section_heading  TEXT,
    content          TEXT,
    rrf_score        DOUBLE PRECISION
)
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
WITH active_scope AS (
    SELECT
        c.id,
        c.doc_id,
        c.chunk_index,
        d.source_type,
        d.source_title,
        d.source_url,
        c.section_heading,
        c.content,
        c.embedding,
        c.fts
    FROM rag_chunks c
    INNER JOIN rag_documents d
        ON d.id = c.doc_id
       AND d.tenant_id = c.tenant_id
    WHERE c.tenant_id = current_setting('app.tenant_id', true)
      AND c.status = 'active'
      AND d.status = 'active'
),
semantic_hits AS (
    SELECT
        id,
        ROW_NUMBER() OVER (ORDER BY embedding <=> query_embedding ASC) AS rank_ix
    FROM active_scope
    ORDER BY embedding <=> query_embedding ASC
    LIMIT GREATEST(match_count * 4, 20)
),
keyword_hits AS (
    SELECT
        id,
        ROW_NUMBER() OVER (
            ORDER BY ts_rank_cd(fts, websearch_to_tsquery('english', query_text)) DESC
        ) AS rank_ix
    FROM active_scope
    WHERE query_text IS NOT NULL
      AND length(trim(query_text)) > 0
      AND fts @@ websearch_to_tsquery('english', query_text)
    ORDER BY ts_rank_cd(fts, websearch_to_tsquery('english', query_text)) DESC
    LIMIT GREATEST(match_count * 4, 20)
),
fused AS (
    SELECT
        COALESCE(s.id, k.id) AS id,
        COALESCE(semantic_weight / (rrf_k + s.rank_ix), 0.0)
        + COALESCE(full_text_weight / (rrf_k + k.rank_ix), 0.0) AS score
    FROM semantic_hits s
    FULL OUTER JOIN keyword_hits k
        ON s.id = k.id
)
SELECT
    a.id AS chunk_id,
    a.doc_id,
    a.chunk_index,
    a.source_type,
    a.source_title,
    a.source_url,
    a.section_heading,
    a.content,
    f.score AS rrf_score
FROM fused f
INNER JOIN active_scope a
    ON a.id = f.id
ORDER BY f.score DESC
LIMIT match_count;
$$;

REVOKE ALL ON FUNCTION match_rag_chunks_rrf(TEXT, vector(1536), INTEGER, DOUBLE PRECISION, DOUBLE PRECISION, INTEGER) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION match_rag_chunks_rrf(TEXT, vector(1536), INTEGER, DOUBLE PRECISION, DOUBLE PRECISION, INTEGER) TO authenticated, service_role;
