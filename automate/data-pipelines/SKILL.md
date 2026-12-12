---
name: data-pipelines
description: Deterministic data, document, media, and sync pipelines using PEP 723 uv inline scripts (uv run --locked), CLI --json tools over MCP, DuckDB MERGE with SHA-256 ingest ledgers, dlt frozen schema_contract, Docling validation, Google OAuth Production mode, yt-dlp PO tokens, and launchd/systemd timers.
---

# Data Pipelines & Sync Skill

Keep data ingestion deterministic, idempotent, and free of LLM token overhead. Prefer native CLI tools emitting `--json` piped into `uv`-managed Python/DuckDB scripts scheduled via `launchd` or `systemd`.

## Tooling & Script Standards

- **PEP 723 Inline Scripts (`uv run --locked`):** Declare dependencies directly in `# /// script` headers (`job_template.py`) and invoke with `uv run --locked` (or `uv run --frozen` with lockfile) so scheduled jobs never suffer ambient dependency drift.
- **CLI `--json` Over MCP:** Use lean CLI binaries outputting JSON instead of attaching bulky MCP servers to data jobs:
  - Google Workspace / Gmail / Drive: `gws` or `gogcli` (`--json`)
  - Email (IMAP/SMTP): `himalaya` (`--output json`)
  - Object/Cloud Sync: `rclone` (`--json` / `--use-json-log`)
  - Local Analytics/ETL: `duckdb` (`-json`)
  - Knowledge Base: `obsidian` CLI / direct Markdown filesystem ops

## Idempotency, Schema & Extraction Guarantees

1. **DuckDB `MERGE` + SHA-256 Ingest Ledger:**
   - Compute a deterministic SHA-256 content hash for every source file/payload before loading.
   - Maintain an `ingest_ledger (source_id, content_sha256, status, ingested_at)` table; skip unchanged hashes and upsert deltas with DuckDB `MERGE` so retries are 100% idempotent.
2. **`dlt` Frozen `schema_contract`:**
   - Configure `dlt` resources with `schema_contract="freeze"` (or explicit column/data-type `freeze` rules) so upstream API/CSV schema mutations fail loudly instead of silently coercing or dropping columns.
3. **Docling JSON + Markdown Table Row-Count Validation:**
   - Export both JSON and Markdown from Docling; programmatically assert that every extracted table's Markdown row count matches the structured JSON `table.data.grid` row count before committing downstream.

## External Integrations & Auth Pitfalls

- **Google OAuth Production Mode:** Always publish internal/personal automation OAuth apps to **Production** mode (with restricted test/internal scope boundaries as appropriate). Apps left in **Testing** mode silently expire refresh tokens every **7 days** and unverified inactive tokens/clients face **6-month** revocation/deletion.
- **`yt-dlp` YouTube Reliability:** Pair `yt-dlp` with **`yt-dlp-ejs`**, **Deno** runtime for JS challenge solving, and **PO (Proof of Origin) tokens** to avoid bot/403 blocks.
- **`rclone` Container Mounts:** Mount the **entire `/config/rclone` directory** (not just `rclone.conf` as a single file) so OAuth token refreshes can atomically write temp files and rename `rclone.conf` without `EBUSY` / read-only errors.

## Scheduling

- Schedule via native OS timers: **`launchd`** (`launchd-job.plist.template`) on macOS or **`systemd`** timers on Linux. Never wrap deterministic ETL pipelines in LLM polling loops.
