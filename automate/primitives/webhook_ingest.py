#!/usr/bin/env python3
"""Fast webhook ingestion: raw-body HMAC-SHA256 verify, delivery-ID dedupe, queue enqueue, <200ms 202 ACK."""

from __future__ import annotations

from collections import OrderedDict
from dataclasses import dataclass
import hashlib
import hmac
import http.client
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import queue
import threading
import time
from typing import Any, Callable, Mapping

_ACK_BUDGET_MS = 200.0


def verify_hmac_sha256(raw_body: bytes, secret: str | bytes, signature_header: str) -> bool:
    """Verify HMAC-SHA256 over raw_body using constant-time comparison."""
    if not signature_header or not secret:
        return False
    secret_bytes = secret.encode("utf-8") if isinstance(secret, str) else secret
    provided = signature_header.strip()
    if provided.lower().startswith("sha256="):
        provided = provided[7:]
    expected = hmac.new(secret_bytes, raw_body, hashlib.sha256).hexdigest()
    return hmac.compare_digest(expected, provided.lower())


class BoundedDedupeStore:
    """Thread-safe in-memory TTL + LRU delivery-ID dedupe store."""

    def __init__(self, *, max_entries: int = 10_000, ttl_seconds: float = 86_400.0) -> None:
        self.max_entries = max_entries
        self.ttl_seconds = ttl_seconds
        self._seen: OrderedDict[str, float] = OrderedDict()
        self._lock = threading.Lock()

    def claim(self, delivery_id: str) -> bool:
        now = time.monotonic()
        with self._lock:
            expired = [k for k, exp in self._seen.items() if exp <= now]
            for k in expired:
                self._seen.pop(k, None)
            if delivery_id in self._seen:
                return False
            self._seen[delivery_id] = now + self.ttl_seconds
            while len(self._seen) > self.max_entries:
                self._seen.popitem(last=False)
            return True


@dataclass(frozen=True)
class WebhookEvent:
    delivery_id: str
    raw_body: bytes
    headers: dict[str, str]
    received_at: float


@dataclass(frozen=True)
class IngestResponse:
    status_code: int
    body: dict[str, Any]
    elapsed_ms: float


class WebhookIngestor:
    """Verifies raw HMAC-SHA256, deduplicates delivery IDs, and enqueues under 200ms."""

    def __init__(
        self,
        *,
        secret: str | bytes,
        work_queue: queue.Queue[WebhookEvent] | None = None,
        dedupe_store: BoundedDedupeStore | None = None,
        signature_header: str = "X-Signature-256",
        delivery_headers: tuple[str, ...] = ("X-Delivery-Id", "X-GitHub-Delivery", "X-Webhook-Id"),
        max_body_bytes: int = 1_048_576,
    ) -> None:
        self.secret = secret
        self.work_queue: queue.Queue[WebhookEvent] = work_queue or queue.Queue(maxsize=1024)
        self.dedupe_store = dedupe_store or BoundedDedupeStore()
        self.signature_header = signature_header
        self.delivery_headers = delivery_headers
        self.max_body_bytes = max_body_bytes

    def _extract_delivery_id(self, headers: Mapping[str, str], raw_body: bytes) -> str:
        lowered = {k.lower(): v for k, v in headers.items()}
        for h in self.delivery_headers:
            val = lowered.get(h.lower(), "").strip()
            if val:
                return val
        return f"sha256:{hashlib.sha256(raw_body).hexdigest()}"

    def handle(self, raw_body: bytes, headers: Mapping[str, str]) -> IngestResponse:
        start = time.perf_counter()
        if len(raw_body) > self.max_body_bytes:
            return IngestResponse(
                413,
                {"status": "payload_too_large"},
                (time.perf_counter() - start) * 1000.0,
            )

        lowered = {k.lower(): v for k, v in headers.items()}
        sig = lowered.get(self.signature_header.lower(), "")
        if not verify_hmac_sha256(raw_body, self.secret, sig):
            return IngestResponse(
                401,
                {"status": "unauthorized", "error": "invalid_signature"},
                (time.perf_counter() - start) * 1000.0,
            )

        delivery_id = self._extract_delivery_id(headers, raw_body)
        if not self.dedupe_store.claim(delivery_id):
            return IngestResponse(
                202,
                {"status": "duplicate", "delivery_id": delivery_id},
                (time.perf_counter() - start) * 1000.0,
            )

        event = WebhookEvent(
            delivery_id=delivery_id,
            raw_body=raw_body,
            headers=dict(headers),
            received_at=time.time(),
        )
        try:
            self.work_queue.put_nowait(event)
        except queue.Full:
            return IngestResponse(
                503,
                {"status": "queue_full", "delivery_id": delivery_id},
                (time.perf_counter() - start) * 1000.0,
            )

        elapsed_ms = (time.perf_counter() - start) * 1000.0
        return IngestResponse(
            202,
            {"status": "accepted", "delivery_id": delivery_id, "elapsed_ms": round(elapsed_ms, 2)},
            elapsed_ms,
        )


def make_handler(ingestor: WebhookIngestor) -> type[BaseHTTPRequestHandler]:
    """Build an HTTP handler bound to ingestor with fast 202 ACK."""

    class _WebhookHandler(BaseHTTPRequestHandler):
        def do_POST(self) -> None:  # noqa: N802
            try:
                length = int(self.headers.get("Content-Length", "0"))
            except ValueError:
                self._write_json(400, {"status": "invalid_content_length"})
                return
            if length > ingestor.max_body_bytes:
                self._write_json(413, {"status": "payload_too_large"})
                return
            raw_body = self.rfile.read(max(0, length))
            res = ingestor.handle(raw_body, dict(self.headers.items()))
            self._write_json(res.status_code, res.body)

        def _write_json(self, code: int, payload: dict[str, Any]) -> None:
            encoded = json.dumps(payload).encode("utf-8")
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(encoded)))
            self.end_headers()
            self.wfile.write(encoded)

        def log_message(self, format: str, *args: Any) -> None:  # noqa: A002
            return

    return _WebhookHandler


def run_worker_loop(
    work_queue: queue.Queue[WebhookEvent],
    processor: Callable[[WebhookEvent], None],
    stop_event: threading.Event,
) -> None:
    """Drain queued webhooks asynchronously after 202 ACK has already been sent."""
    while not stop_event.is_set():
        try:
            event = work_queue.get(timeout=0.1)
        except queue.Empty:
            continue
        try:
            processor(event)
        finally:
            work_queue.task_done()


def _run_self_test() -> None:
    secret = "test-signing-secret"
    ingestor = WebhookIngestor(secret=secret)
    server = ThreadingHTTPServer(("127.0.0.1", 0), make_handler(ingestor))
    port = server.server_address[1]
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    try:
        payload = b'{"event":"invoice.paid","id":"inv_123"}'
        sig = "sha256=" + hmac.new(secret.encode("utf-8"), payload, hashlib.sha256).hexdigest()

        conn = http.client.HTTPConnection("127.0.0.1", port, timeout=2.0)
        t0 = time.perf_counter()
        conn.request("POST", "/webhook", body=payload, headers={"X-Signature-256": sig, "X-Delivery-Id": "deliv-1"})
        resp = conn.getresponse()
        body = json.loads(resp.read().decode("utf-8"))
        rtt_ms = (time.perf_counter() - t0) * 1000.0
        assert resp.status == 202, (resp.status, body)
        assert body["status"] == "accepted", body
        assert rtt_ms < _ACK_BUDGET_MS, f"ACK took {rtt_ms:.2f}ms"

        conn.request("POST", "/webhook", body=payload, headers={"X-Signature-256": sig, "X-Delivery-Id": "deliv-1"})
        dup = conn.getresponse()
        dup_body = json.loads(dup.read().decode("utf-8"))
        assert dup.status == 202 and dup_body["status"] == "duplicate", (dup.status, dup_body)

        conn.request("POST", "/webhook", body=payload, headers={"X-Signature-256": "sha256=bad", "X-Delivery-Id": "deliv-2"})
        bad = conn.getresponse()
        bad.read()
        assert bad.status == 401, bad.status
        conn.close()
        assert ingestor.work_queue.qsize() == 1
        print(f"webhook_ingest.py self-test: PASS (ACK {rtt_ms:.2f}ms)")
    finally:
        server.shutdown()
        server.server_close()


if __name__ == "__main__":
    _run_self_test()
