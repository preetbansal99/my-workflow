# Rule 01: PostgreSQL 17–19, Multi-Tenant RLS & Zero-Downtime Migrations

> Default database standard for all backend services. Keep every migration safe under live production traffic and enforce tenant isolation in the database engine itself.

## 1. PostgreSQL 17–19 Schema & Indexing Defaults
- **Primary Keys:** Use native PostgreSQL **`uuidv7()`** (time-ordered UUIDv7, eliminating B-tree random-insert page splits) with `DEFAULT uuidv7()`.
- **Mandatory Tenant Column:** Every multi-tenant table MUST declare `tenant_id uuid NOT NULL REFERENCES tenants(id)`.
- **Index Discipline:**
  - Put `tenant_id` first (or use composite `(tenant_id, ...)` indexes) on OLTP queries.
  - Use **partial indexes** (`WHERE deleted_at IS NULL`), **covering indexes** (`INCLUDE (...)`), and **`BRIN`** indexes on large append-only event/audit tables.

## 2. Multi-Tenant Row-Level Security (Mandatory)
1. Enable BOTH flags on every tenant-scoped table:
   ```sql
   ALTER TABLE <table_name> ENABLE ROW LEVEL SECURITY;
   ALTER TABLE <table_name> FORCE ROW LEVEL SECURITY;
   ```
2. Run application queries under a **non-owner, non-superuser, non-`BYPASSRLS` database role** (never let the web API connect as `postgres` or table owner).
3. Enforce **`WITH (security_invoker = true)`** on PostgreSQL views so views inherit caller RLS policies cleanly.
4. Set tenant context strictly inside an explicit transaction using **`SET LOCAL app.current_tenant_id = '<uuid>'`**—NEVER use session-level `SET` under PgBouncer transaction pooling.
5. **Two-Tenant CI Isolation Gate:** Every PR adding or altering tenant tables/policies MUST run automated integration tests inserting fixtures for `tenant_a` and `tenant_b` and proving cross-tenant read/update/delete returns empty/denied.

## 3. Zero-Downtime DDL & Linting
- Prefix schema migrations with explicit timeouts so locks never queue production reads:
  ```sql
  SET lock_timeout = '2s';
  SET statement_timeout = '30s';
  ```
- Create/drop indexes solely via **`CREATE INDEX CONCURRENTLY`** / **`DROP INDEX CONCURRENTLY`**.
- Breaking column renames or type changes MUST follow **expand-and-contract** phases (`pgroll` or **Atlas** migration linting) rather than in-place destructive DDL.
- Lint every SQL migration with **`squawk`** (`ci/squawk.toml`) in local checks and CI.

## 4. Backups, PITR & Verified Restore Drills
- Configure **Point-in-Time Recovery (PITR)** via **`pgBackRest`** (Postgres) or **`Litestream`** (SQLite services), paired with periodic encrypted logical snapshots uploaded to a **separate immutable object-storage bucket** (different credentials/account boundary).
- Run and verify periodic restore drills into an isolated container/staging cluster; an untested backup does not count as backup coverage.
