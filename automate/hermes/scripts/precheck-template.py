#!/usr/bin/env python3
"""Hermes --script pre-collector template.

Prints '[SILENT]' and exits 0 unless a state change or threshold breach occurs.
Supports '--dry-run' to inspect behavior without updating persisted state.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys
from pathlib import Path

DEFAULT_STATE_FILE = Path(
    os.environ.get("HERMES_PRECHECK_STATE", "/opt/data/hermes/state/precheck.json")
)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Deterministic Hermes --script pre-collector."
    )
    parser.add_argument(
        "--watch-file",
        type=Path,
        default=None,
        help="Optional file path to hash for change detection.",
    )
    parser.add_argument(
        "--metric",
        type=float,
        default=0.0,
        help="Numeric metric value to compare against --threshold.",
    )
    parser.add_argument(
        "--threshold",
        type=float,
        default=80.0,
        help="Alert threshold for --metric (triggers when metric >= threshold).",
    )
    parser.add_argument(
        "--state-file",
        type=Path,
        default=DEFAULT_STATE_FILE,
        help="Path to JSON state file for change detection.",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Evaluate triggers without writing state to disk.",
    )
    return parser.parse_args()


def file_digest(path: Path | None) -> str | None:
    if path is None or not path.is_file():
        return None
    return hashlib.sha256(path.read_bytes()).hexdigest()


def load_previous_digest(state_file: Path) -> str | None:
    if not state_file.is_file():
        return None
    try:
        data = json.loads(state_file.read_text(encoding="utf-8"))
        return data.get("digest")
    except (OSError, json.JSONDecodeError):
        return None


def save_digest(state_file: Path, digest: str) -> None:
    state_file.parent.mkdir(parents=True, exist_ok=True)
    state_file.write_text(
        json.dumps({"digest": digest}, indent=2) + "\n", encoding="utf-8"
    )


def main() -> int:
    args = parse_args()
    current_digest = file_digest(args.watch_file)
    previous_digest = load_previous_digest(args.state_file)

    changed = current_digest is not None and current_digest != previous_digest
    threshold_breached = args.metric >= args.threshold

    if changed and not args.dry_run and current_digest is not None:
        save_digest(args.state_file, current_digest)

    if not changed and not threshold_breached:
        print("[SILENT]")
        return 0

    payload = {
        "trigger": True,
        "dry_run": args.dry_run,
        "changed": changed,
        "threshold_breached": threshold_breached,
        "metric": args.metric,
        "threshold": args.threshold,
        "watch_file": str(args.watch_file) if args.watch_file else None,
    }
    print(json.dumps(payload))
    return 0


if __name__ == "__main__":
    sys.exit(main())
