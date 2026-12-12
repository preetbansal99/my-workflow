#!/usr/bin/env python3
"""Retry + DLQ primitive: sdk_max_retries=0 enforcement, jittered 429/5xx backoff, JSONL & SQLite DLQ."""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import random
import sqlite3
import tempfile
import time
from typing import Any, Callable, Mapping, TypeVar
import urllib.error
import uuid

T = TypeVar("T")

TRANSIENT_STATUS_CODES = frozenset({429, 500, 502, 503, 504})


class TransientHttpError(RuntimeError):
    """Lightweight HTTP error carrying status_code and optional retry_after."""

    def __init__(self, status_code: int, message: str = "", retry_after: float | None = None) -> None:
        super().__init__(message or f"HTTP {status_code}")
        self.status_code = status_code
        self.retry_after = retry_after


def enforce_zero_sdk_retries(client_kwargs: Mapping[str, Any] | None = None) -> dict[str, Any]:
    """Ensure underlying SDK clients have max_retries=0 so retries are never duplicated."""
    opts = dict(client_kwargs or {})
    for key in ("max_retries", "retries"):
        if key in opts and opts[key] != 0:
            raise ValueError(f"sdk_max_retries=0 policy violated: {key}={opts[key]!r}")
    opts["max_retries"] = 0
    return opts


@dataclass(frozen=True)
class RetryConfig:
    max_attempts: int = 4
    base_delay_s: float = 0.5
    max_delay_s: float = 30.0
    jitter_ratio: float = 0.25
    sdk_max_retries: int = 0

    def __post_init__(self) -> None:
        if self.sdk_max_retries != 0:
            raise ValueError("sdk_max_retries must be 0")
        if self.max_attempts < 1:
            raise ValueError("max_attempts must be >= 1")
        if self.base_delay_s < 0 or self.max_delay_s < 0:
            raise ValueError("delays must be non-negative")


def extract_status_code(exc: BaseException) -> int | None:
    if isinstance(exc, urllib.error.HTTPError):
        return exc.code
    for attr in ("status_code", "status"):
        val = getattr(exc, attr, None)
        if isinstance(val, int):
            return val
    return None


def extract_retry_after(exc: BaseException) -> float | None:
    val = getattr(exc, "retry_after", None)
    if isinstance(val, (int, float)) and val >= 0:
        return float(val)
    headers = getattr(exc, "headers", None)
    if headers is not None:
        raw = headers.get("Retry-After") if hasattr(headers, "get") else None
        if raw is not None:
            try:
                return max(0.0, float(raw))
            except ValueError:
                return None
    return None


def is_transient_error(exc: BaseException) -> bool:
    code = extract_status_code(exc)
    if code is not None:
        return code in TRANSIENT_STATUS_CODES
    return isinstance(exc, (TimeoutError, ConnectionError))


def compute_backoff(attempt: int, config: RetryConfig, exc: BaseException | None = None) -> float:
    retry_after = extract_retry_after(exc) if exc is not None else None
    exp_delay = min(config.max_delay_s, config.base_delay_s * (2 ** max(0, attempt - 1)))
    base = max(exp_delay, retry_after) if retry_after is not None else exp_delay
    base = min(base, config.max_delay_s)
    jitter = base * config.jitter_ratio * random.random()  # noqa: S311
    return min(config.max_delay_s, base + jitter)


@dataclass(frozen=True)
class DLQEntry:
    id: str
    operation: str
    payload: Any
    error_type: str
    error_message: str
    status_code: int | None
    attempts: int
    created_at: str = field(default_factory=lambda: datetime.now(timezone.utc).isoformat())
    status: str = "pending"


class DurableDLQ:
    """Writes dead-lettered automation failures to JSONL and/or SQLite."""

    def __init__(
        self,
        *,
        jsonl_path: str | Path | None = None,
        sqlite_path: str | Path | None = None,
    ) -> None:
        if jsonl_path is None and sqlite_path is None:
            raise ValueError("Provide at least one of jsonl_path or sqlite_path")
        self.jsonl_path = Path(jsonl_path) if jsonl_path is not None else None
        self.sqlite_path = Path(sqlite_path) if sqlite_path is not None else None
        if self.jsonl_path is not None:
            self.jsonl_path.parent.mkdir(parents=True, exist_ok=True)
        if self.sqlite_path is not None:
            self.sqlite_path.parent.mkdir(parents=True, exist_ok=True)
            with self._connect() as conn:
                conn.execute("PRAGMA journal_mode=WAL;")
                conn.execute(
                    """
                    CREATE TABLE IF NOT EXISTS dlq_events (
                        id TEXT PRIMARY KEY,
                        operation TEXT NOT NULL,
                        payload_json TEXT NOT NULL,
                        error_type TEXT NOT NULL,
                        error_message TEXT NOT NULL,
                        status_code INTEGER,
                        attempts INTEGER NOT NULL,
                        created_at TEXT NOT NULL,
                        status TEXT NOT NULL DEFAULT 'pending'
                    )
                    """
                )
                conn.execute("CREATE INDEX IF NOT EXISTS idx_dlq_status ON dlq_events(status, created_at)")

    def _connect(self) -> sqlite3.Connection:
        assert self.sqlite_path is not None
        return sqlite3.connect(self.sqlite_path, timeout=5.0)

    def write(self, entry: DLQEntry) -> DLQEntry:
        record = {
            "id": entry.id,
            "operation": entry.operation,
            "payload": entry.payload,
            "error_type": entry.error_type,
            "error_message": entry.error_message,
            "status_code": entry.status_code,
            "attempts": entry.attempts,
            "created_at": entry.created_at,
            "status": entry.status,
        }
        if self.jsonl_path is not None:
            with self.jsonl_path.open("a", encoding="utf-8") as fh:
                fh.write(json.dumps(record, sort_keys=True, default=str) + "\n")
                fh.flush()
                os.fsync(fh.fileno())
        if self.sqlite_path is not None:
            with self._connect() as conn:
                conn.execute(
                    """
                    INSERT INTO dlq_events
                    (id, operation, payload_json, error_type, error_message, status_code, attempts, created_at, status)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                    (
                        entry.id,
                        entry.operation,
                        json.dumps(entry.payload, sort_keys=True, default=str),
                        entry.error_type,
                        entry.error_message,
                        entry.status_code,
                        entry.attempts,
                        entry.created_at,
                        entry.status,
                    ),
                )
        return entry

    def list_pending(self, limit: int = 100) -> list[dict[str, Any]]:
        if self.sqlite_path is not None:
            with self._connect() as conn:
                rows = conn.execute(
                    "SELECT id, operation, payload_json, error_type, error_message, status_code, attempts, created_at "
                    "FROM dlq_events WHERE status = 'pending' ORDER BY created_at ASC LIMIT ?",
                    (limit,),
                ).fetchall()
            return [
                {
                    "id": r[0],
                    "operation": r[1],
                    "payload": json.loads(r[2]),
                    "error_type": r[3],
                    "error_message": r[4],
                    "status_code": r[5],
                    "attempts": r[6],
                    "created_at": r[7],
                }
                for r in rows
            ]
        assert self.jsonl_path is not None
        if not self.jsonl_path.exists():
            return []
        with self.jsonl_path.open("r", encoding="utf-8") as fh:
            return [json.loads(line) for line in fh if line.strip()][:limit]

    def mark_replayed(self, entry_id: str) -> None:
        if self.sqlite_path is None:
            return
        with self._connect() as conn:
            conn.execute("UPDATE dlq_events SET status = 'replayed' WHERE id = ?", (entry_id,))


def call_with_retry_dlq(
    fn: Callable[[], T],
    *,
    operation: str,
    payload: Any,
    dlq: DurableDLQ,
    config: RetryConfig | None = None,
    sleep_fn: Callable[[float], None] = time.sleep,
) -> T:
    """Invoke fn() with sdk_max_retries=0 policy, backoff on 429/5xx, and DLQ on terminal failure."""
    cfg = config or RetryConfig()
    last_exc: BaseException | None = None
    for attempt in range(1, cfg.max_attempts + 1):
        try:
            return fn()
        except Exception as exc:
            last_exc = exc
            if not is_transient_error(exc) or attempt >= cfg.max_attempts:
                dlq.write(
                    DLQEntry(
                        id=str(uuid.uuid4()),
                        operation=operation,
                        payload=payload,
                        error_type=type(exc).__name__,
                        error_message=str(exc),
                        status_code=extract_status_code(exc),
                        attempts=attempt,
                    )
                )
                raise
            sleep_fn(compute_backoff(attempt, cfg, exc))
    assert last_exc is not None
    raise last_exc


def _run_self_test() -> None:
    assert enforce_zero_sdk_retries({"timeout": 5}) == {"timeout": 5, "max_retries": 0}
    try:
        enforce_zero_sdk_retries({"max_retries": 2})
        raise AssertionError("Expected ValueError for non-zero max_retries")
    except ValueError:
        pass

    with tempfile.TemporaryDirectory() as tmp:
        dlq = DurableDLQ(
            jsonl_path=Path(tmp) / "dlq.jsonl",
            sqlite_path=Path(tmp) / "dlq.sqlite",
        )
        cfg = RetryConfig(max_attempts=3, base_delay_s=0.01, max_delay_s=0.05)

        attempts = {"n": 0}

        def flaky() -> str:
            attempts["n"] += 1
            if attempts["n"] < 3:
                raise TransientHttpError(429, "rate limited", retry_after=0.01)
            return "ok"

        assert call_with_retry_dlq(flaky, operation="sync_lead", payload={"id": 1}, dlq=dlq, config=cfg, sleep_fn=lambda _: None) == "ok"
        assert attempts["n"] == 3
        assert dlq.list_pending() == []

        def permanent_fail() -> None:
            raise TransientHttpError(400, "bad payload")

        try:
            call_with_retry_dlq(permanent_fail, operation="sync_lead", payload={"id": 2}, dlq=dlq, config=cfg, sleep_fn=lambda _: None)
            raise AssertionError("Expected permanent failure")
        except TransientHttpError:
            pass

        pending = dlq.list_pending()
        assert len(pending) == 1 and pending[0]["attempts"] == 1 and pending[0]["status_code"] == 400
        dlq.mark_replayed(pending[0]["id"])
        assert dlq.list_pending() == []
        assert (Path(tmp) / "dlq.jsonl").read_text(encoding="utf-8").strip() != ""
    print("retry_dlq.py self-test: PASS")


if __name__ == "__main__":
    _run_self_test()
