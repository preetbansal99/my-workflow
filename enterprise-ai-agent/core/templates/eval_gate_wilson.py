#!/usr/bin/env python3
"""Enterprise Agent Evaluation Gate using the Wilson Score Lower Bound.

Computes the one-sided / two-sided 95% confidence interval lower bound (default z=1.96)
for binomial pass/fail evaluation outcomes so small sample sizes or lucky single runs
cannot clear production quality gates.
"""

from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path
from typing import Any

DEFAULT_Z = 1.96
DEFAULT_MIN_FLOOR = 0.85


def wilson_lower_bound(passed: int, total: int, z: float = DEFAULT_Z) -> float:
    """Return the Wilson score confidence interval lower bound in [0.0, 1.0]."""
    if total <= 0:
        raise ValueError(f"total must be > 0, got {total}")
    if passed < 0 or passed > total:
        raise ValueError(f"passed ({passed}) must be between 0 and total ({total})")
    if z <= 0:
        raise ValueError(f"z must be > 0, got {z}")

    p_hat = passed / total
    z2 = z * z
    denom = 1.0 + (z2 / total)
    center = p_hat + (z2 / (2.0 * total))
    margin = z * math.sqrt((p_hat * (1.0 - p_hat) / total) + (z2 / (4.0 * total * total)))
    return max(0.0, (center - margin) / denom)


def extract_counts_from_report(payload: Any) -> tuple[int, int]:
    """Extract (passed, total) from Promptfoo, DeepEval, Inspect AI, or generic JSON."""
    if not isinstance(payload, dict):
        raise ValueError("JSON report root must be an object")

    # 1. Generic {"passed": int, "total": int}
    if "passed" in payload and "total" in payload:
        return int(payload["passed"]), int(payload["total"])

    # 2. Promptfoo: {"results": {"stats": {"successes": int, "failures": int, "errors": int}}}
    results = payload.get("results")
    if isinstance(results, dict):
        stats = results.get("stats")
        if isinstance(stats, dict) and "successes" in stats:
            successes = int(stats.get("successes", 0))
            failures = int(stats.get("failures", 0))
            errors = int(stats.get("errors", 0))
            total = successes + failures + errors
            if total > 0:
                return successes, total

        # Promptfoo results.results list
        nested = results.get("results")
        if isinstance(nested, list) and nested:
            passed = sum(1 for item in nested if isinstance(item, dict) and item.get("success") is True)
            return passed, len(nested)

    # 3. Top-level stats {"stats": {"successes": ..., "failures": ...}}
    stats = payload.get("stats")
    if isinstance(stats, dict) and "successes" in stats:
        successes = int(stats.get("successes", 0))
        failures = int(stats.get("failures", 0))
        errors = int(stats.get("errors", 0))
        return successes, successes + failures + errors

    # 4. List of case outcomes under "cases" or "results" or "testCases"
    for key in ("cases", "results", "testCases", "samples"):
        items = payload.get(key)
        if isinstance(items, list) and items:
            passed = 0
            for item in items:
                if not isinstance(item, dict):
                    continue
                if item.get("passed") is True or item.get("success") is True:
                    passed += 1
            return passed, len(items)

    raise ValueError(
        "Unable to extract (passed, total) from report JSON; expected "
        "{passed, total}, Promptfoo results.stats, or list of case outcomes."
    )


def run_synthetic_checks() -> int:
    """Run deterministic synthetic validation scenarios for the Wilson eval gate."""
    cases = [
        # (name, passed, total, min_floor, expected_pass)
        ("high_volume_pass", 96, 100, 0.85, True),       # p_hat=0.96 -> lower ~0.9016 >= 0.85
        ("small_sample_lucky_fail", 9, 10, 0.85, False), # p_hat=0.90 but n=10 -> lower ~0.5958 < 0.85
        ("marginal_fail", 86, 100, 0.85, False),         # p_hat=0.86 -> lower ~0.7786 < 0.85
        ("pass_k_consistency_pass", 48, 50, 0.85, True), # p_hat=0.96, n=50 -> lower ~0.8654 >= 0.85
    ]

    all_ok = True
    print("Running Wilson 95% CI synthetic gate checks (z=1.96):")
    for name, passed, total, floor, expected_pass in cases:
        lower = wilson_lower_bound(passed, total, z=DEFAULT_Z)
        actual_pass = lower >= floor
        status = "OK" if actual_pass == expected_pass else "MISMATCH"
        if actual_pass != expected_pass:
            all_ok = False
        print(
            f"  [{status}] {name}: {passed}/{total} "
            f"(p={passed/total:.3f}, wilson_95_lower={lower:.4f}, floor={floor:.2f}, "
            f"gate={'PASS' if actual_pass else 'FAIL'}, expected={'PASS' if expected_pass else 'FAIL'})"
        )

    # Also verify Promptfoo-shaped report extraction
    synthetic_report = {
        "results": {
            "stats": {"successes": 48, "failures": 2, "errors": 0}
        }
    }
    r_passed, r_total = extract_counts_from_report(synthetic_report)
    r_lower = wilson_lower_bound(r_passed, r_total, z=DEFAULT_Z)
    if (r_passed, r_total) != (48, 50) or r_lower < 0.85:
        all_ok = False
        print("  [MISMATCH] synthetic_report_parse failed")
    else:
        print(f"  [OK] synthetic_report_parse: {r_passed}/{r_total} -> wilson_95_lower={r_lower:.4f}")

    return 0 if all_ok else 1


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Gate agent evaluations using Wilson 95%% CI lower bound (z=1.96)."
    )
    parser.add_argument(
        "--min-floor",
        type=float,
        default=DEFAULT_MIN_FLOOR,
        help=f"Minimum acceptable Wilson lower bound in (0, 1] (default: {DEFAULT_MIN_FLOOR}).",
    )
    parser.add_argument("--passed", type=int, help="Number of passing evaluation cases.")
    parser.add_argument("--total", type=int, help="Total number of evaluation cases.")
    parser.add_argument(
        "--report",
        type=Path,
        help="Path to JSON evaluation report (Promptfoo, DeepEval, Inspect AI, or {passed,total}).",
    )
    parser.add_argument(
        "--z",
        type=float,
        default=DEFAULT_Z,
        help=f"Z-score for confidence interval (default: {DEFAULT_Z} for 95%% CI).",
    )
    parser.add_argument(
        "--synthetic",
        action="store_true",
        help="Run built-in synthetic test scenarios and exit.",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)

    if args.synthetic:
        return run_synthetic_checks()

    if not (0.0 < args.min_floor <= 1.0):
        print(f"ERROR: --min-floor must be in (0, 1], got {args.min_floor}", file=sys.stderr)
        return 2

    if args.report is not None:
        if args.passed is not None or args.total is not None:
            print("ERROR: --report cannot be combined with --passed/--total", file=sys.stderr)
            return 2
        try:
            payload = json.loads(args.report.read_text(encoding="utf-8"))
            passed, total = extract_counts_from_report(payload)
        except (OSError, json.JSONDecodeError, ValueError) as exc:
            print(f"ERROR: Failed to parse report '{args.report}': {exc}", file=sys.stderr)
            return 2
    elif args.passed is not None and args.total is not None:
        passed, total = args.passed, args.total
    else:
        print("ERROR: Provide either --report <path>, --passed & --total, or --synthetic.", file=sys.stderr)
        return 2

    try:
        lower = wilson_lower_bound(passed, total, z=args.z)
    except ValueError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

    p_hat = passed / total
    passed_gate = lower >= args.min_floor
    summary = {
        "passed": passed,
        "total": total,
        "raw_pass_rate": round(p_hat, 6),
        "z": args.z,
        "wilson_lower_bound": round(lower, 6),
        "min_floor": args.min_floor,
        "verdict": "PASS" if passed_gate else "FAIL",
    }
    print(json.dumps(summary, indent=2))
    return 0 if passed_gate else 1


if __name__ == "__main__":
    sys.exit(main())
