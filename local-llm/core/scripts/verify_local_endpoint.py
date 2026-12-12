#!/usr/bin/env python3
"""Zero-dependency OpenAI-compatible local endpoint smoke verifier (stdlib urllib only)."""

from __future__ import annotations

import argparse
import json
import sys
import time
import urllib.error
import urllib.request
from typing import Any


LEAKED_SPECIAL_TOKENS = (
    "<|im_end|>",
    "<|eot_id|>",
    "<|endoftext|>",
    "<|end_of_text|>",
    "<|return|>",
)


def post_chat(base_url: str, api_key: str, payload: dict[str, Any], timeout: float) -> tuple[dict[str, Any], float, float]:
    url = base_url.rstrip("/") + "/chat/completions"
    if not url.endswith("/v1/chat/completions") and "/v1/" not in base_url:
        url = base_url.rstrip("/") + "/v1/chat/completions"
    body = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        url,
        data=body,
        headers={
            "Content-Type": "application/json",
            "Authorization": f"Bearer {api_key}",
        },
        method="POST",
    )
    t0 = time.perf_counter()
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        if payload.get("stream"):
            ttft_ms = None
            chunks: list[dict[str, Any]] = []
            for raw_line in resp:
                line = raw_line.decode("utf-8", errors="replace").strip()
                if not line.startswith("data: "):
                    continue
                data_str = line[6:].strip()
                if data_str == "[DONE]":
                    break
                if ttft_ms is None:
                    ttft_ms = (time.perf_counter() - t0) * 1000.0
                try:
                    chunks.append(json.loads(data_str))
                except json.JSONDecodeError:
                    pass
            total_ms = (time.perf_counter() - t0) * 1000.0
            return {"chunks": chunks}, (ttft_ms or total_ms), total_ms

        raw = resp.read().decode("utf-8")
        total_ms = (time.perf_counter() - t0) * 1000.0
        return json.loads(raw), total_ms, total_ms


def check_basic_reply(base_url: str, model: str, api_key: str, timeout: float) -> None:
    payload = {
        "model": model,
        "messages": [
            {"role": "system", "content": "Reply in at most 5 words."},
            {"role": "user", "content": "Say hello cleanly."},
        ],
        "temperature": 0.0,
        "max_tokens": 32,
    }
    res, _, elapsed_ms = post_chat(base_url, api_key, payload, timeout)
    choices = res.get("choices") or []
    if not choices:
        raise AssertionError("Endpoint returned empty choices list")
    choice = choices[0]
    finish_reason = choice.get("finish_reason")
    content = (choice.get("message") or {}).get("content") or ""
    if finish_reason != "stop":
        raise AssertionError(f"Expected finish_reason=='stop', got {finish_reason!r} (content={content!r})")
    for tok in LEAKED_SPECIAL_TOKENS:
        if tok in content:
            raise AssertionError(f"Detected leaked special token {tok!r} in assistant reply: {content!r}")
    print(f"PASS [basic_reply]: finish_reason=stop latency={elapsed_ms:.1f}ms content={content.strip()!r}")


def check_tool_call(base_url: str, model: str, api_key: str, timeout: float) -> None:
    payload = {
        "model": model,
        "messages": [
            {"role": "system", "content": "Always call get_weather when asked about weather."},
            {"role": "user", "content": "Check weather for Tokyo in celsius."},
        ],
        "tools": [
            {
                "type": "function",
                "function": {
                    "name": "get_weather",
                    "description": "Fetch current city weather.",
                    "parameters": {
                        "type": "object",
                        "properties": {
                            "city": {"type": "string"},
                            "unit": {"type": "string", "enum": ["celsius", "fahrenheit"]},
                        },
                        "required": ["city", "unit"],
                    },
                },
            }
        ],
        "tool_choice": "auto",
        "temperature": 0.0,
        "max_tokens": 128,
    }
    res, _, elapsed_ms = post_chat(base_url, api_key, payload, timeout)
    choice = (res.get("choices") or [{}])[0]
    msg = choice.get("message") or {}
    tool_calls = msg.get("tool_calls") or []
    if not tool_calls:
        raise AssertionError(f"Model did not emit tool_calls (finish_reason={choice.get('finish_reason')!r}, content={msg.get('content')!r})")
    fn = (tool_calls[0] or {}).get("function") or {}
    args_raw = fn.get("arguments")
    parsed = json.loads(args_raw) if isinstance(args_raw, str) else args_raw
    if not isinstance(parsed, dict) or "city" not in parsed:
        raise AssertionError(f"Invalid parsed tool arguments: {parsed!r}")
    print(f"PASS [tool_calling]: fn={fn.get('name')} args={json.dumps(parsed)} latency={elapsed_ms:.1f}ms")


def check_cold_vs_warm_ttft(base_url: str, model: str, api_key: str, timeout: float) -> None:
    shared_prefix = "System policy rule line.\n" * 120
    def make_payload(suffix: str) -> dict[str, Any]:
        return {
            "model": model,
            "messages": [
                {"role": "system", "content": shared_prefix},
                {"role": "user", "content": suffix},
            ],
            "temperature": 0.0,
            "max_tokens": 16,
            "stream": True,
        }

    _, cold_ttft, _ = post_chat(base_url, api_key, make_payload("Respond with OK A."), timeout)
    _, warm_ttft, _ = post_chat(base_url, api_key, make_payload("Respond with OK B."), timeout)
    ratio = (cold_ttft / warm_ttft) if warm_ttft > 0 else 1.0
    print(f"PASS [ttft_cache]: cold_ttft={cold_ttft:.1f}ms warm_ttft={warm_ttft:.1f}ms speedup={ratio:.2f}x")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Verify local OpenAI-compatible endpoint (stop, tool-calls, TTFT).")
    parser.add_argument("--base-url", default="http://127.0.0.1:8080/v1", help="Local endpoint base URL.")
    parser.add_argument("--model", required=True, help="Served model name/alias.")
    parser.add_argument("--api-key", default="local-dev", help="Dummy API key header.")
    parser.add_argument("--timeout", type=float, default=60.0, help="Request timeout in seconds.")
    parser.add_argument("--skip-tools", action="store_true", help="Skip tool-call validation.")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    try:
        check_basic_reply(args.base_url, args.model, args.api_key, args.timeout)
        if not args.skip_tools:
            check_tool_call(args.base_url, args.model, args.api_key, args.timeout)
        check_cold_vs_warm_ttft(args.base_url, args.model, args.api_key, args.timeout)
        return 0
    except urllib.error.URLError as exc:
        print(f"FAIL: Could not reach {args.base_url}: {exc}", file=sys.stderr)
        return 2
    except AssertionError as exc:
        print(f"FAIL: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
