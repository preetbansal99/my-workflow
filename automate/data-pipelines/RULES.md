# Data Pipelines Rules

1. **PEP 723 + `uv run --locked`:** Every Python pipeline script must declare pinned dependencies in a PEP 723 `# /// script` block and run via `uv run --locked` in production schedules.
2. **CLI `--json` First:** Prefer `gws`/`gogcli`, `himalaya`, `rclone`, `duckdb`, and `obsidian` CLI `--json` outputs over MCP wrappers in batch pipelines.
3. **Idempotent `MERGE` + SHA-256 Ledger:** Hash every input record/file with SHA-256, consult the ingest ledger before processing, and load records using DuckDB `MERGE`.
4. **Freeze `dlt` Schemas:** Set `schema_contract="freeze"` (or strict column contracts) on `dlt` pipelines so upstream schema drift halts and alerts instead of corrupting warehouse tables.
5. **Validate Docling Tables:** Export Docling JSON + Markdown together and verify table row counts match between both representations before downstream ingestion.
6. **Google OAuth Production Mode:** Never deploy recurring Google API jobs under a Testing-mode OAuth consent screen (7-day refresh token expiry; 6-month inactivity deletion).
7. **`yt-dlp` Stack:** Require `yt-dlp-ejs` + Deno + PO tokens for automated YouTube media/transcript pipelines.
8. **`rclone` Directory Mount:** In containers, mount the full `/config/rclone` directory (`-v ~/.config/rclone:/config/rclone:rw`), never only the single `rclone.conf` file, so token rotation succeeds atomically.
9. **Native OS Schedulers:** Use `launchd` (`launchd-job.plist.template`) on macOS or `systemd` timers on Linux with explicit log paths and `Nice`/resource limits.
