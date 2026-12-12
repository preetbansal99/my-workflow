#!/usr/bin/env python3
"""From-scratch inference golden logit & multi-step RoPE parity gate (16+ decode positions).

Catches pos >= 1 interleaved-vs-split-half RoPE mismatches, FP16 RMSNorm/softmax drift,
unexpanded GQA [n_kv_heads] shape bugs, and missing QK-Norm on Qwen3 / Gemma 3-4.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Callable


def compare_logit_sequences(
    ref_logits_fn: Callable[[list[int]], list[float]],
    test_logits_fn: Callable[[list[int]], list[float]],
    prompt_ids: list[int],
    decode_steps: int = 16,
    max_abs_tol: float = 2e-2,
) -> dict[str, object]:
    if decode_steps < 16:
        raise ValueError("decode_steps must be >= 16 so pos >= 1 RoPE rotation drift cannot hide at pos=0.")

    tokens = list(prompt_ids)
    step_metrics: list[dict[str, float | int | bool]] = []
    worst_abs = 0.0
    mismatches = 0

    for step in range(decode_steps):
        ref_vec = ref_logits_fn(tokens)
        test_vec = test_logits_fn(tokens)
        if len(ref_vec) != len(test_vec):
            raise AssertionError(f"Step {step}: vocab size mismatch {len(ref_vec)} vs {len(test_vec)}")

        abs_diff = max(abs(a - b) for a, b in zip(ref_vec, test_vec))
        ref_top1 = max(range(len(ref_vec)), key=ref_vec.__getitem__)
        test_top1 = max(range(len(test_vec)), key=test_vec.__getitem__)
        top1_match = ref_top1 == test_top1
        worst_abs = max(worst_abs, abs_diff)
        if not top1_match:
            mismatches += 1

        step_metrics.append(
            {
                "step": step,
                "pos": len(tokens),
                "ref_top1": ref_top1,
                "test_top1": test_top1,
                "top1_match": top1_match,
                "max_abs_diff": round(abs_diff, 6),
            }
        )
        tokens.append(ref_top1)

    passed = (mismatches == 0) and (worst_abs <= max_abs_tol)
    return {
        "passed": passed,
        "decode_steps": decode_steps,
        "top1_mismatches": mismatches,
        "worst_abs_diff": round(worst_abs, 6),
        "max_abs_tol": max_abs_tol,
        "steps": step_metrics,
    }


def run_synthetic_selftest(decode_steps: int, max_abs_tol: float) -> int:
    def ref_fn(seq: list[int]) -> list[float]:
        pos = len(seq)
        return [float((pos * 3 + i) % 11) * 0.25 for i in range(8)]

    def test_fn(seq: list[int]) -> list[float]:
        pos = len(seq)
        return [float((pos * 3 + i) % 11) * 0.25 + 1e-4 for i in range(8)]

    report = compare_logit_sequences(ref_fn, test_fn, [1, 2, 3], decode_steps=decode_steps, max_abs_tol=max_abs_tol)
    print(json.dumps(report, indent=2))
    return 0 if report["passed"] else 1


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Golden logit parity gate for custom from-scratch LLM engines.")
    parser.add_argument("--steps", type=int, default=16, help="Greedy decode steps >= 16 to catch RoPE pos>=1 bugs.")
    parser.add_argument("--max-abs-tol", type=float, default=0.02, help="Max allowed logit absolute difference.")
    parser.add_argument("--synthetic", action="store_true", help="Run built-in self-test harness.")
    parser.add_argument("--ref-logits-json", type=Path, default=None, help="JSON list-of-lists reference logits per step.")
    parser.add_argument("--test-logits-json", type=Path, default=None, help="JSON list-of-lists engine logits per step.")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    if args.synthetic:
        return run_synthetic_selftest(args.steps, args.max_abs_tol)

    if args.ref_logits_json and args.test_logits_json:
        ref_seq = json.loads(args.ref_logits_json.read_text(encoding="utf-8"))
        test_seq = json.loads(args.test_logits_json.read_text(encoding="utf-8"))
        if len(ref_seq) < args.steps or len(test_seq) < args.steps:
            print(f"FAIL: Need at least {args.steps} logit steps.", file=sys.stderr)
            return 1
        report = compare_logit_sequences(
            lambda seq: ref_seq[len(seq) - 1],
            lambda seq: test_seq[len(seq) - 1],
            prompt_ids=[0],
            decode_steps=args.steps,
            max_abs_tol=args.max_abs_tol,
        )
        print(json.dumps(report, indent=2))
        return 0 if report["passed"] else 1

    print("Use --synthetic for harness self-test or supply --ref-logits-json and --test-logits-json.", file=sys.stderr)
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
