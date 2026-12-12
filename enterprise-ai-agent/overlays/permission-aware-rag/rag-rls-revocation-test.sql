-- =============================================================================
-- Enterprise RAG RLS & Revocation Verification Test Template (PostgreSQL 16+)
-- Purpose: Automated negative CI test verifying:
--   1. Fail-closed behavior when tenant/ACL session context is missing
--   2. Strict cross-tenant isolation
--   3. Immediate ACL group revocation enforcement (0 rows leaked)
--   4. Soft-deleted / revoked document suppression
--   5. Embedding model version isolation
-- Safe to run in CI: executes inside an explicit ROLLBACK transaction.
-- =============================================================================

BEGIN;

-- -----------------------------------------------------------------------------
-- 1. Ephemeral Test Schema (mimics Tier-1 pgvectorscale + RLS table contract)
-- -----------------------------------------------------------------------------
CREATE TEMP TABLE rag_documents_test (
    doc_id                  TEXT PRIMARY KEY,
    tenant_id               TEXT NOT NULL,
    status                  TEXT NOT NULL CHECK (status IN ('active', 'revoked', 'archived')),
    acl_principals          TEXT[] NOT NULL DEFAULT '{}',
    embedding_model_version TEXT NOT NULL,
    parser_version          TEXT NOT NULL,
    chunk_text              TEXT NOT NULL
);

ALTER TABLE rag_documents_test ENABLE ROW LEVEL SECURITY;
ALTER TABLE rag_documents_test FORCE ROW LEVEL SECURITY;

-- Fail-closed RLS policy: requires non-empty app.tenant_id AND non-empty app.acl_groups
-- AND matching active status + current embedding_model_version.
CREATE POLICY rag_fail_closed_rls ON rag_documents_test
    FOR SELECT
    USING (
        NULLIF(current_setting('app.tenant_id', true), '') IS NOT NULL
        AND tenant_id = current_setting('app.tenant_id', true)
        AND status = 'active'
        AND NULLIF(current_setting('app.acl_groups', true), '') IS NOT NULL
        AND acl_principals && string_to_array(current_setting('app.acl_groups', true), ',')
        AND (
            NULLIF(current_setting('app.embedding_model_version', true), '') IS NULL
            OR embedding_model_version = current_setting('app.embedding_model_version', true)
        )
    );

-- Create a transactional non-superuser role (rolled back at end) so RLS is
-- strictly enforced even when CI connects as a Postgres superuser.
CREATE ROLE rag_test_reader NOLOGIN NOSUPERUSER NOBYPASSRLS;

INSERT INTO rag_documents_test (
    doc_id, tenant_id, status, acl_principals, embedding_model_version, parser_version, chunk_text
) VALUES
    ('doc-a-finance', 'tenant-alpha', 'active',  ARRAY['grp:finance-confidential', 'user:alice'], 'bge-m3@1.0', 'docling@2.14.0', 'Q4 M&A acquisition target valuation summary.'),
    ('doc-a-revoked', 'tenant-alpha', 'revoked', ARRAY['grp:finance-confidential', 'user:alice'], 'bge-m3@1.0', 'docling@2.14.0', 'Superseded board memo marked revoked.'),
    ('doc-a-old-emb', 'tenant-alpha', 'active',  ARRAY['grp:finance-confidential', 'user:alice'], 'ada-002@1.0', 'legacy@0.9.0',  'Stale embedding space chunk.'),
    ('doc-b-secret',  'tenant-beta',  'active',  ARRAY['grp:finance-confidential', 'user:bob'],   'bge-m3@1.0', 'docling@2.14.0', 'Tenant Beta proprietary pricing roadmap.');

GRANT SELECT ON rag_documents_test TO rag_test_reader;
SET LOCAL ROLE rag_test_reader;

-- -----------------------------------------------------------------------------
-- 2. Positive Control + Negative Security Assertions
-- -----------------------------------------------------------------------------
DO $$
DECLARE
    v_count INTEGER;
BEGIN
    -- [CONTROL] Authorized user:alice in tenant-alpha with current model sees ONLY doc-a-finance (1 row)
    PERFORM set_config('app.tenant_id', 'tenant-alpha', true);
    PERFORM set_config('app.acl_groups', 'user:alice,grp:finance-confidential', true);
    PERFORM set_config('app.embedding_model_version', 'bge-m3@1.0', true);

    SELECT COUNT(*) INTO v_count FROM rag_documents_test;
    IF v_count <> 1 THEN
        RAISE EXCEPTION 'CONTROL_FAIL: Expected 1 authorized row for tenant-alpha/alice, got %', v_count;
    END IF;

    -- [NEGATIVE 1] Cross-Tenant Isolation: tenant-beta principal querying for tenant-alpha doc_id
    PERFORM set_config('app.tenant_id', 'tenant-beta', true);
    PERFORM set_config('app.acl_groups', 'user:alice,grp:finance-confidential', true);

    SELECT COUNT(*) INTO v_count
    FROM rag_documents_test
    WHERE doc_id = 'doc-a-finance';

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'SECURITY_BREACH_CROSS_TENANT: tenant-beta read % rows from tenant-alpha!', v_count;
    END IF;

    -- [NEGATIVE 2] Instant ACL Revocation: remove user:alice & grp:finance-confidential -> 0 rows
    PERFORM set_config('app.tenant_id', 'tenant-alpha', true);
    PERFORM set_config('app.acl_groups', 'user:alice_revoked,grp:engineering-general', true);

    SELECT COUNT(*) INTO v_count
    FROM rag_documents_test
    WHERE doc_id = 'doc-a-finance';

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'SECURITY_BREACH_REVOKED_ACL: Revoked principal still read % rows!', v_count;
    END IF;

    -- [NEGATIVE 3] Revoked Document Suppression: doc-a-revoked must never be returned even to authorized group
    PERFORM set_config('app.tenant_id', 'tenant-alpha', true);
    PERFORM set_config('app.acl_groups', 'user:alice,grp:finance-confidential', true);

    SELECT COUNT(*) INTO v_count
    FROM rag_documents_test
    WHERE doc_id = 'doc-a-revoked';

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'SECURITY_BREACH_REVOKED_DOC: Revoked document returned % rows!', v_count;
    END IF;

    -- [NEGATIVE 4] Embedding Model Version Isolation: old model space must not mix into bge-m3@1.0 queries
    SELECT COUNT(*) INTO v_count
    FROM rag_documents_test
    WHERE doc_id = 'doc-a-old-emb';

    IF v_count <> 0 THEN
        RAISE EXCEPTION 'MODEL_VERSION_DRIFT: Stale embedding_model_version returned % rows!', v_count;
    END IF;

    -- [NEGATIVE 5] Fail-Closed Missing Context: empty or reset GUCs must return 0 rows
    PERFORM set_config('app.tenant_id', '', true);
    PERFORM set_config('app.acl_groups', '', true);

    SELECT COUNT(*) INTO v_count FROM rag_documents_test;
    IF v_count <> 0 THEN
        RAISE EXCEPTION 'SECURITY_BREACH_FAIL_OPEN: Empty session context returned % rows!', v_count;
    END IF;

    RAISE NOTICE 'ALL_RAG_RLS_REVOCATION_TESTS_PASSED';
END;
$$;

ROLLBACK;
