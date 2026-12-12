-- Multi-Tenant SMB AI Agent Postgres + pgvector RLS Migration Template
-- Enforces strict tenant isolation at the database layer.
--
-- Runtime connection contract (MUST run inside each transaction before querying):
--   BEGIN;
--   SELECT set_config('app.tenant_id', $1, true);
--   -- execute tenant queries...
--   COMMIT;

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS vector;

-- Dedicated non-superuser application role (never connect app runtime as postgres/superuser)
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'smb_app_role') THEN
    CREATE ROLE smb_app_role NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE;
  END IF;
END
$$;

-- Helper to safely extract the transaction-scoped tenant UUID
CREATE OR REPLACE FUNCTION public.current_app_tenant_id()
RETURNS uuid
LANGUAGE sql
STABLE
AS $$
  SELECT NULLIF(current_setting('app.tenant_id', true), '')::uuid;
$$;

REVOKE ALL ON FUNCTION public.current_app_tenant_id() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.current_app_tenant_id() TO smb_app_role;

-- ---------------------------------------------------------------------------
-- 1. Tenants registry
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.tenants (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug            text NOT NULL UNIQUE,
  business_name   text NOT NULL,
  agent_enabled   boolean NOT NULL DEFAULT true,
  daily_budget_usd numeric(10, 4) NOT NULL DEFAULT 2.0000,
  created_at      timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenants FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenants_isolation_policy ON public.tenants;
CREATE POLICY tenants_isolation_policy
  ON public.tenants
  FOR ALL
  TO smb_app_role
  USING (id = public.current_app_tenant_id())
  WITH CHECK (id = public.current_app_tenant_id());

-- ---------------------------------------------------------------------------
-- 2. Leads / CRM records (E.164 phone + lowercase email dedupe per tenant)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.leads (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id       uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  phone_e164      text,
  email_lower     text,
  full_name       text,
  status          text NOT NULL DEFAULT 'new',
  created_at      timestamptz NOT NULL DEFAULT now(),
  updated_at      timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS leads_tenant_phone_uq
  ON public.leads (tenant_id, phone_e164)
  WHERE phone_e164 IS NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS leads_tenant_email_uq
  ON public.leads (tenant_id, email_lower)
  WHERE email_lower IS NOT NULL;

ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leads FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS leads_tenant_isolation ON public.leads;
CREATE POLICY leads_tenant_isolation
  ON public.leads
  FOR ALL
  TO smb_app_role
  USING (tenant_id = public.current_app_tenant_id())
  WITH CHECK (tenant_id = public.current_app_tenant_id());

-- ---------------------------------------------------------------------------
-- 3. Knowledge chunks with tenant-filtered pgvector index (active docs only)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.knowledge_chunks (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id       uuid NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  source_uri      text NOT NULL,
  source_title    text NOT NULL,
  chunk_index     integer NOT NULL,
  content         text NOT NULL,
  status          text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'archived')),
  embedding       vector(1536) NOT NULL,
  fts             tsvector GENERATED ALWAYS AS (to_tsvector('english', content)) STORED,
  updated_at      timestamptz NOT NULL DEFAULT now()
);

-- Pre-filter indexes for tenant + active status before/alongside vector similarity
CREATE INDEX IF NOT EXISTS knowledge_chunks_tenant_active_idx
  ON public.knowledge_chunks (tenant_id, status)
  WHERE status = 'active';

CREATE INDEX IF NOT EXISTS knowledge_chunks_fts_active_idx
  ON public.knowledge_chunks USING gin (fts)
  WHERE status = 'active';

-- Partial HNSW pgvector index restricted to active chunks; query filters tenant_id via RLS + WHERE
CREATE INDEX IF NOT EXISTS knowledge_chunks_embedding_active_hnsw
  ON public.knowledge_chunks USING hnsw (embedding vector_cosine_ops)
  WITH (m = 16, ef_construction = 64)
  WHERE status = 'active';

ALTER TABLE public.knowledge_chunks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.knowledge_chunks FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS knowledge_chunks_tenant_isolation ON public.knowledge_chunks;
CREATE POLICY knowledge_chunks_tenant_isolation
  ON public.knowledge_chunks
  FOR ALL
  TO smb_app_role
  USING (tenant_id = public.current_app_tenant_id())
  WITH CHECK (tenant_id = public.current_app_tenant_id());

-- ---------------------------------------------------------------------------
-- 4. Hardened SECURITY DEFINER search function (revoked from PUBLIC)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.match_active_tenant_chunks(
  p_tenant_id uuid,
  p_query_embedding vector(1536),
  p_match_count integer DEFAULT 5
)
RETURNS TABLE (
  id uuid,
  source_uri text,
  source_title text,
  chunk_index integer,
  content text,
  similarity double precision
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  -- Bind transaction-local tenant context explicitly so RLS & explicit filter both agree
  PERFORM set_config('app.tenant_id', p_tenant_id::text, true);

  RETURN QUERY
  SELECT
    kc.id,
    kc.source_uri,
    kc.source_title,
    kc.chunk_index,
    kc.content,
    1 - (kc.embedding <=> p_query_embedding) AS similarity
  FROM public.knowledge_chunks AS kc
  WHERE kc.tenant_id = p_tenant_id
    AND kc.status = 'active'
  ORDER BY kc.embedding <=> p_query_embedding
  LIMIT GREATEST(1, LEAST(p_match_count, 20));
END;
$$;

REVOKE ALL ON FUNCTION public.match_active_tenant_chunks(uuid, vector(1536), integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.match_active_tenant_chunks(uuid, vector(1536), integer) TO smb_app_role;
