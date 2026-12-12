#!/usr/bin/env python3
"""Circuit breaker primitive: per-run USD budget cap and 3x normalized identical tool-call loop killer."""

from __future__ import annotations

from collections import Counter, deque
from dataclasses import dataclass, field
import hashlib
import json
from typing import Any, Mapping


class CircuitBreakerTripped(RuntimeError):
    """Base error raised when an automation circuit breaker trips."""


class BudgetExceededError(CircuitBreakerTripped):
    """Raised when cumulative run cost exceeds max_usd_per_run."""


class ToolLoopDetectedError(CircuitBreakerTripped):
    """Raised when normalized identical tool calls reach loop_repeat_limit."""


class MaxCallsExceededError(CircuitBreakerTripped):
    """Raised when total tool calls exceed max_total_calls."""


_DEFAULT_VOLATILE_KEYS = frozenset({"timestamp", "ts", "request_id", "trace_id", "nonce", "span_id"})


def _strip_volatile(value: Any, volatile_keys: frozenset[str]) -> Any:
    if isinstance(value, Mapping):
        return {
            str(k): _strip_volatile(v, volatile_keys)
            for k, v in sorted(value.items(), key=lambda kv: str(kv[0]))
            if str(k) not in volatile_keys
        }
    if isinstance(value, list):
        return [_strip_volatile(item, volatile_keys) for item in value]
    if isinstance(value, str):
        return " ".join(value.split())
    return value


def normalize_tool_call(
    tool_name: str,
    args: Mapping[str, Any] | None = None,
    *,
    volatile_keys: frozenset[str] = _DEFAULT_VOLATILE_KEYS,
) -> str:
    """Compute a stable SHA-256 fingerprint for a normalized tool call."""
    canonical = {
        "tool": tool_name.strip().lower(),
        "args": _strip_volatile(dict(args or {}), volatile_keys),
    }
    encoded = json.dumps(canonical, sort_keys=True, separators=(",", ":"), default=str).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


@dataclass
class CircuitBreakerConfig:
    max_usd_per_run: float = 0.50
    loop_repeat_limit: int = 3
    max_total_calls: int = 50
    loop_window_size: int = 12
    volatile_keys: frozenset[str] = field(default=_DEFAULT_VOLATILE_KEYS)

    def __post_init__(self) -> None:
        if self.max_usd_per_run < 0:
            raise ValueError("max_usd_per_run must be >= 0")
        if self.loop_repeat_limit < 2:
            raise ValueError("loop_repeat_limit must be >= 2")
        if self.max_total_calls < 1:
            raise ValueError("max_total_calls must be >= 1")


class RunCircuitBreaker:
    """Enforces per-run USD caps and kills 3x repeated normalized tool calls."""

    def __init__(self, config: CircuitBreakerConfig | None = None) -> None:
        self.config = config or CircuitBreakerConfig()
        self.spent_usd: float = 0.0
        self.total_calls: int = 0
        self._window: deque[str] = deque(maxlen=self.config.loop_window_size)

    def record_cost(self, usd_delta: float) -> float:
        if usd_delta < 0:
            raise ValueError("usd_delta cannot be negative")
        projected = self.spent_usd + usd_delta
        if projected > self.config.max_usd_per_run + 1e-12:
            raise BudgetExceededError(
                f"Run USD cap exceeded: projected ${projected:.4f} > max ${self.config.max_usd_per_run:.4f}"
            )
        self.spent_usd = projected
        return self.spent_usd

    def check_and_record_call(
        self,
        tool_name: str,
        args: Mapping[str, Any] | None = None,
        *,
        estimated_usd: float = 0.0,
    ) -> str:
        if self.total_calls + 1 > self.config.max_total_calls:
            raise MaxCallsExceededError(
                f"Total tool calls exceeded limit ({self.config.max_total_calls})"
            )

        self.record_cost(estimated_usd)
        fp = normalize_tool_call(tool_name, args, volatile_keys=self.config.volatile_keys)
        self._window.append(fp)
        self.total_calls += 1

        counts = Counter(self._window)
        if counts[fp] >= self.config.loop_repeat_limit:
            raise ToolLoopDetectedError(
                f"Loop killed: tool={tool_name!r} repeated {counts[fp]}x "
                f"(limit={self.config.loop_repeat_limit})"
            )
        return fp


def _run_self_test() -> None:
    cb = RunCircuitBreaker(CircuitBreakerConfig(max_usd_per_run=0.25, loop_repeat_limit=3))
    cb.check_and_record_call("fetch_issue", {"id": 1, "timestamp": "t1"}, estimated_usd=0.05)
    cb.check_and_record_call("fetch_issue", {"id": 2, "timestamp": "t2"}, estimated_usd=0.05)

    # Identical normalized calls (different whitespace / volatile keys) trip at 3rd call.
    cb.check_and_record_call("fetch_issue", {"id": 9, "request_id": "a"}, estimated_usd=0.02)
    cb.check_and_record_call(" FETCH_ISSUE ", {"id": 9, "request_id": "b"}, estimated_usd=0.02)
    try:
        cb.check_and_record_call("fetch_issue", {"id": 9, "request_id": "c"}, estimated_usd=0.02)
        raise AssertionError("Expected ToolLoopDetectedError on 3rd identical call")
    except ToolLoopDetectedError:
        pass

    cb2 = RunCircuitBreaker(CircuitBreakerConfig(max_usd_per_run=0.10))
    cb2.record_cost(0.08)
    try:
        cb2.record_cost(0.05)
        raise AssertionError("Expected BudgetExceededError")
    except BudgetExceededError:
        pass
    print("circuit_breaker.py self-test: PASS")


if __name__ == "__main__":
    _run_self_test()
