#!/usr/bin/env -S uv run --locked
# /// script
# requires-python = ">=3.11"
# dependencies = [
#   "duckdb>=1.2.0",
# ]
# ///
"""Deterministic ETL template using DuckDB MERGE + SHA-256 ingest ledger.

Invoke in production with:
    uv run --locked job_template.py --input data/batch.json --db state/pipeline.duckdb

Validate offline without external dependencies:
    python3 job_template.py --dry-run
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path
from typing import Any

LEDGER_DDL = """
CREATE TABLE IF NOT EXISTS ingest_ledger (
    source_id VARCHAR PRIMARY KEY,
    content_sha256 VARCHAR NOT NULL,
    record_count INTEGER NOT NULL,
    ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS records (
    record_id VARCHAR PRIMARY KEY,
    source_id VARCHAR NOT NULL,
    payload_json VARCHAR NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
"""

MERGE_RECORDS_SQL = """
MERGE INTO records AS tgt
USING incoming_records AS src
ON tgt.record_id = src.record_id
WHEN MATCHED THEN UPDATE SET
    source_id = src.source_id,
    payload_json = src.payload_json,
    updated_at = CURRENT_TIMESTAMP
WHEN NOT MATCHED THEN INSERT (record_id, source_id, payload_json, updated_at)
VALUES (src.record_id, src.source_id, src.payload_json, CURRENT_TIMESTAMP);
"""

UPSERT_LEDGER_SQL = """
MERGE INTO ingest_ledger AS tgt
USING (SELECT ? AS source_id, ? AS content_sha256, ? AS record_count) AS src
ON tgt.source_id = src.source_id
WHEN MATCHED THEN UPDATE SET
    content_sha256 = src.content_sha256,
    record_count = src.record_count,
    ingested_at = CURRENT_TIMESTAMP
WHEN NOT MATCHED THEN INSERT (source_id, content_sha256, record_count, ingested_at)
VALUES (src.source_id, src.content_sha256, src.record_count, CURRENT_TIMESTAMP);
"""


def canonical_sha256(records: list[dict[str, Any]]) -> str:
    """Compute stable SHA-256 over canonicalized JSON records."""
    encoded = json.dumps(records, sort_keys=True, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def load_records(input_path: Path | None) -> list[dict[str, Any]]:
    """Load JSON array from disk or generate a deterministic synthetic payload."""
    if input_path is None:
        return [
            {"id": "rec-001", "status": "ok", "value": 42},
            {"id": "rec-002", "status": "ok", "value": 99},
        ]
    data = json.loads(input_path.read_text(encoding="utf-8"))
    if not isinstance(data, list):
        raise ValueError(f"Expected JSON array in {input_path}")
    return data


def run_pipeline(source_id: str, input_path: Path | None, db_path: Path, dry_run: bool) -> dict[str, Any]:
    """Execute SHA-256 ledger check and DuckDB MERGE upsert."""
    records = load_records(input_path)
    digest = canonical_sha256(records)

    if dry_run:
        return {
            "status": "dry-run",
            "source_id": source_id,
            "record_count": len(records),
            "content_sha256": digest,
            "db_path": str(db_path),
            "would_execute": ["LEDGER_DDL", "MERGE_RECORDS_SQL", "UPSERT_LEDGER_SQL"],
        }

    import duckdb  # Imported lazily so --dry-run runs with stdlib only

    db_path.parent.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(str(db_path))
    try:
        con.execute("BEGIN TRANSACTION")
        con.execute(LEDGER_DDL)

        existing = con.execute(
            "SELECT content_sha256 FROM ingest_ledger WHERE source_id = ?",
            [source_id],
        ).fetchone()
        if existing and existing[0] == digest:
            con.execute("ROLLBACK")
            return {
                "status": "skipped-unchanged",
                "source_id": source_id,
                "content_sha256": digest,
                "record_count": len(records),
            }

        con.execute("CREATE TEMP TABLE incoming_records (record_id VARCHAR, source_id VARCHAR, payload_json VARCHAR)")
        rows = [
            (str(r["id"]), source_id, json.dumps(r, sort_keys=True))
            for r in records
        ]
        con.executemany("INSERT INTO incoming_records VALUES (?, ?, ?)", rows)
        con.execute(MERGE_RECORDS_SQL)
        con.execute(UPSERT_LEDGER_SQL, [source_id, digest, len(records)])
        con.execute("COMMIT")
        return {
            "status": "merged",
            "source_id": source_id,
            "content_sha256": digest,
            "record_count": len(records),
        }
    except Exception:
        con.execute("ROLLBACK")
        raise
    finally:
        con.close()


def main() -> int:
    parser = argparse.ArgumentParser(description="Idempotent DuckDB MERGE + SHA-256 ingest template.")
    parser.add_argument("--source-id", default="daily-batch", help="Logical source identifier")
    parser.add_argument("--input", type=Path, default=None, help="Path to JSON array input")
    parser.add_argument("--db", type=Path, default=Path("state/pipeline.duckdb"), help="DuckDB database path")
    parser.add_argument("--dry-run", action="store_true", help="Compute SHA-256 and print plan without DB writes")
    args = parser.parse_args()

    result = run_pipeline(
        source_id=args.source_id,
        input_path=args.input,
        db_path=args.db,
        dry_run=args.dry_run,
    )
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
