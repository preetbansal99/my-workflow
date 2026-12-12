#!/usr/bin/env python3
"""Idempotency primitives: Postgres ON CONFLICT/23505, Redis SET NX EX, monotonic updated_at."""

from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timezone
import hashlib
import json
import re
import sqlite3
from typing import Any, Mapping, Protocol, runtime_checkable

_IDENT_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
_PG_UNIQUE_VIOLATION = "23505"


@runtime_checkable
class PostgresCursorProtocol(Protocol):
    def execute(self, query: str, params: tuple[Any, ...] = ()) -> Any: ...
    def fetchone(self) -> tuple[Any, ...] | None: ...


@runtime_checkable
class RedisClientProtocol(Protocol):
    def set(
        self,
        name: str,
        value: str | bytes,
        *,
        nx: bool = False,
        ex: int | None = None,
    ) -> Any: ...


def validate_identifier(name: str) -> str:
    """Reject unsafe SQL identifiers before interpolating table names."""
    if not _IDENT_RE.match(name):
        raise ValueError(f"Unsafe SQL identifier: {name!r}")
    return name


def stable_payload_hash(payload: Mapping[str, Any] | bytes | str) -> str:
    """Compute a deterministic SHA-256 hex digest for JSON-like or raw payloads."""
    if isinstance(payload, bytes):
        raw = payload
    elif isinstance(payload, str):
        raw = payload.encode("utf-8")
    else:
        raw = json.dumps(payload, sort_keys=True, separators=(",", ":"), default=str).encode("utf-8")
    return hashlib.sha256(raw).hexdigest()


def parse_utc_timestamp(value: datetime | str) -> datetime:
    """Normalize a datetime or ISO-8601 string to timezone-aware UTC."""
    if isinstance(value, str):
        dt = datetime.fromisoformat(value.replace("Z", "+00:00"))
    elif isinstance(value, datetime):
        dt = value
    else:
        raise TypeError(f"Expected datetime or ISO string, got {type(value).__name__}")
    if dt.tzinfo is None:
        return dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)


def is_monotonic_update(
    incoming_updated_at: datetime | str,
    stored_updated_at: datetime | str | None,
) -> bool:
    """Return True only when incoming_updated_at is strictly newer than stored_updated_at."""
    if stored_updated_at is None:
        return True
    return parse_utc_timestamp(incoming_updated_at) > parse_utc_timestamp(stored_updated_at)


def claim_redis_delivery(
    redis_client: RedisClientProtocol,
    delivery_id: str,
    *,
    ttl_seconds: int = 86400,
    prefix: str = "automate:idem:",
) -> bool:
    """Acquire an ephemeral Redis SET NX EX lock for delivery_id; False if already seen."""
    if not delivery_id:
        raise ValueError("delivery_id must be non-empty")
    if ttl_seconds <= 0:
        raise ValueError("ttl_seconds must be positive")
    return bool(redis_client.set(f"{prefix}{delivery_id}", "1", nx=True, ex=ttl_seconds))


def _is_unique_violation(exc: BaseException) -> bool:
    pgcode = getattr(exc, "pgcode", None) or getattr(exc, "sqlstate", None)
    if pgcode == _PG_UNIQUE_VIOLATION:
        return True
    diag = getattr(exc, "diag", None)
    return getattr(diag, "sqlstate", None) == _PG_UNIQUE_VIOLATION


def claim_postgres_idempotency(
    cursor: PostgresCursorProtocol,
    *,
    table: str,
    idempotency_key: str,
    payload_hash: str,
    updated_at: datetime | str | None = None,
) -> bool:
    """Insert an idempotency record using ON CONFLICT DO NOTHING and 23505 fallback."""
    safe_table = validate_identifier(table)
    if not idempotency_key:
        raise ValueError("idempotency_key must be non-empty")
    ts_iso = parse_utc_timestamp(updated_at).isoformat() if updated_at is not None else None
    sql = (
        f"INSERT INTO {safe_table} (idempotency_key, payload_hash, updated_at) "
        "VALUES (%s, %s, %s) ON CONFLICT (idempotency_key) DO NOTHING RETURNING idempotency_key"
    )
    try:
        cursor.execute(sql, (idempotency_key, payload_hash, ts_iso))
        row = cursor.fetchone()
        return row is not None
    except Exception as exc:
        if _is_unique_violation(exc):
            return False
        raise


@dataclass(frozen=True)
class ClaimResult:
    accepted: bool
    reason: str


class IdempotencyGuard:
    """Layered fast-path (Redis) + durable (Postgres) + monotonic timestamp guard."""

    def __init__(
        self,
        *,
        pg_cursor: PostgresCursorProtocol | None = None,
        redis_client: RedisClientProtocol | None = None,
        table: str = "automation_idempotency",
        redis_ttl_seconds: int = 86400,
    ) -> None:
        self.pg_cursor = pg_cursor
        self.redis_client = redis_client
        self.table = validate_identifier(table)
        self.redis_ttl_seconds = redis_ttl_seconds

    def claim(
        self,
        *,
        delivery_id: str,
        payload: Mapping[str, Any] | bytes | str,
        incoming_updated_at: datetime | str | None = None,
        stored_updated_at: datetime | str | None = None,
    ) -> ClaimResult:
        if incoming_updated_at is not None and not is_monotonic_update(
            incoming_updated_at, stored_updated_at
        ):
            return ClaimResult(accepted=False, reason="stale_updated_at")

        if self.redis_client is not None:
            if not claim_redis_delivery(
                self.redis_client, delivery_id, ttl_seconds=self.redis_ttl_seconds
            ):
                return ClaimResult(accepted=False, reason="redis_duplicate")

        if self.pg_cursor is not None:
            claimed = claim_postgres_idempotency(
                self.pg_cursor,
                table=self.table,
                idempotency_key=delivery_id,
                payload_hash=stable_payload_hash(payload),
                updated_at=incoming_updated_at,
            )
            if not claimed:
                return ClaimResult(accepted=False, reason="postgres_duplicate")

        return ClaimResult(accepted=True, reason="claimed")


class _PgUniqueError(Exception):
    def __init__(self) -> None:
        super().__init__("duplicate key value violates unique constraint")
        self.pgcode = _PG_UNIQUE_VIOLATION


class _InMemoryPgCursor:
    def __init__(self, raise_23505_on_dup: bool = False) -> None:
        self.conn = sqlite3.connect(":memory:")
        self.conn.execute(
            "CREATE TABLE automation_idempotency ("
            "idempotency_key TEXT PRIMARY KEY, payload_hash TEXT NOT NULL, updated_at TEXT)"
        )
        self._last: tuple[Any, ...] | None = None
        self.raise_23505_on_dup = raise_23505_on_dup

    def execute(self, query: str, params: tuple[Any, ...] = ()) -> None:
        if "ON CONFLICT" not in query:
            raise ValueError("Expected ON CONFLICT DO NOTHING query")
        key, payload_hash, updated_at = params
        try:
            self.conn.execute(
                "INSERT INTO automation_idempotency (idempotency_key, payload_hash, updated_at) "
                "VALUES (?, ?, ?)",
                (key, payload_hash, updated_at),
            )
            self._last = (key,)
        except sqlite3.IntegrityError as exc:
            if self.raise_23505_on_dup:
                raise _PgUniqueError() from exc
            self._last = None

    def fetchone(self) -> tuple[Any, ...] | None:
        return self._last


class _InMemoryRedis:
    def __init__(self) -> None:
        self.store: dict[str, tuple[str | bytes, int | None]] = {}

    def set(
        self, name: str, value: str | bytes, *, nx: bool = False, ex: int | None = None
    ) -> bool:
        if nx and name in self.store:
            return False
        self.store[name] = (value, ex)
        return True


def _run_self_test() -> None:
    redis = _InMemoryRedis()
    pg = _InMemoryPgCursor()
    guard = IdempotencyGuard(pg_cursor=pg, redis_client=redis)

    first = guard.claim(
        delivery_id="evt_001",
        payload={"order_id": 42},
        incoming_updated_at="2026-12-12T05:00:00Z",
        stored_updated_at="2026-12-12T04:00:00Z",
    )
    assert first == ClaimResult(True, "claimed"), first

    dup_redis = guard.claim(delivery_id="evt_001", payload={"order_id": 42})
    assert dup_redis == ClaimResult(False, "redis_duplicate"), dup_redis

    stale = guard.claim(
        delivery_id="evt_002",
        payload={"order_id": 42},
        incoming_updated_at="2026-12-12T03:00:00Z",
        stored_updated_at="2026-12-12T04:00:00Z",
    )
    assert stale == ClaimResult(False, "stale_updated_at"), stale

    pg_23505 = _InMemoryPgCursor(raise_23505_on_dup=True)
    assert claim_postgres_idempotency(
        pg_23505, table="automation_idempotency", idempotency_key="k1", payload_hash="abc"
    ) is True
    assert claim_postgres_idempotency(
        pg_23505, table="automation_idempotency", idempotency_key="k1", payload_hash="abc"
    ) is False
    print("idempotency.py self-test: PASS")


if __name__ == "__main__":
    _run_self_test()
