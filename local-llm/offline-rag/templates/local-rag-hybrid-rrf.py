#!/usr/bin/env python3
"""Offline Hybrid RAG with SQLite FTS5 BM25 + cosine dense vectors fused via Reciprocal Rank Fusion (RRF).

In production, pair with CPU-pinned fastembed / Qwen3-Embedding-0.6B ONNX and Docling/Marker parsing,
keeping Metal/CUDA VRAM completely uncontested for your local LLM/VLM.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import sqlite3
from pathlib import Path
from typing import Iterable


def deterministic_cpu_embed(text: str, dims: int = 64) -> list[float]:
    """Lightweight stdlib fallback embedding; swap with fastembed CPU ONNX in production."""
    vec = [0.0] * dims
    for token in text.lower().split():
        digest = hashlib.blake2b(token.encode("utf-8"), digest_size=8).digest()
        bucket = int.from_bytes(digest[:4], "little") % dims
        sign = 1.0 if (digest[4] & 1) == 0 else -1.0
        vec[bucket] += sign
    norm = math.sqrt(sum(v * v for v in vec)) or 1.0
    return [v / norm for v in vec]


def cosine_sim(a: list[float], b: list[float]) -> float:
    return sum(x * y for x, y in zip(a, b))


def rrf_fuse(ranked_lists: Iterable[list[int]], k: int = 60) -> list[tuple[int, float]]:
    scores: dict[int, float] = {}
    for ranked in ranked_lists:
        for rank, doc_id in enumerate(ranked, start=1):
            scores[doc_id] = scores.get(doc_id, 0.0) + 1.0 / (k + rank)
    return sorted(scores.items(), key=lambda item: item[1], reverse=True)


def init_db(db_path: Path) -> sqlite3.Connection:
    conn = sqlite3.connect(db_path)
    conn.execute("CREATE TABLE IF NOT EXISTS chunks (id INTEGER PRIMARY KEY, source TEXT, content TEXT, embedding TEXT)")
    conn.execute("CREATE VIRTUAL TABLE IF NOT EXISTS chunks_fts USING fts5(content, content='chunks', content_rowid='id')")
    return conn


def index_documents(conn: sqlite3.Connection, docs: list[tuple[str, str]]) -> None:
    for source, content in docs:
        emb = json.dumps(deterministic_cpu_embed(content))
        cur = conn.execute(
            "INSERT INTO chunks (source, content, embedding) VALUES (?, ?, ?)",
            (source, content, emb),
        )
        conn.execute("INSERT INTO chunks_fts(rowid, content) VALUES (?, ?)", (cur.lastrowid, content))
    conn.commit()


def hybrid_search(conn: sqlite3.Connection, query: str, top_k: int = 5) -> list[dict[str, object]]:
    fts_terms = " OR ".join(f'"{t}"' for t in query.split() if t.isalnum())
    bm25_ids: list[int] = []
    if fts_terms:
        bm25_ids = [
            row[0]
            for row in conn.execute(
                "SELECT rowid FROM chunks_fts WHERE chunks_fts MATCH ? ORDER BY bm25(chunks_fts) LIMIT ?",
                (fts_terms, top_k * 4),
            )
        ]

    q_vec = deterministic_cpu_embed(query)
    dense_scored: list[tuple[int, float]] = []
    rows_by_id: dict[int, tuple[str, str]] = {}
    for doc_id, source, content, emb_json in conn.execute("SELECT id, source, content, embedding FROM chunks"):
        rows_by_id[doc_id] = (source, content)
        dense_scored.append((doc_id, cosine_sim(q_vec, json.loads(emb_json))))
    dense_scored.sort(key=lambda item: item[1], reverse=True)
    dense_ids = [doc_id for doc_id, _ in dense_scored[: top_k * 4]]

    fused = rrf_fuse([bm25_ids, dense_ids])[:top_k]
    return [
        {"id": doc_id, "rrf_score": round(score, 6), "source": rows_by_id[doc_id][0], "content": rows_by_id[doc_id][1]}
        for doc_id, score in fused
        if doc_id in rows_by_id
    ]


def main() -> int:
    parser = argparse.ArgumentParser(description="Demo offline SQLite FTS5 + vector RRF hybrid search.")
    parser.add_argument("--db", type=Path, default=Path(":memory:"), help="SQLite index path (default in-memory demo).")
    parser.add_argument("--query", default="llama server q8_0 kv cache", help="Search query.")
    args = parser.parse_args()

    conn = init_db(args.db)
    if conn.execute("SELECT COUNT(*) FROM chunks").fetchone()[0] == 0:
        index_documents(
            conn,
            [
                ("runtime.md", "Run llama-server with --jinja -fa on -np 1 -ctk q8_0 -ctv q8_0."),
                ("airgap.md", "Export HF_HUB_OFFLINE=1 and DO_NOT_TRACK=1 before importing packages."),
                ("voice.md", "Put WebRTC AEC3 before Silero VAD and run Moonshine v2 STT on CPU."),
            ],
        )
    print(json.dumps(hybrid_search(conn, args.query), indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
