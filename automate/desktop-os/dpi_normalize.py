#!/usr/bin/env python3
"""Coordinate and screenshot DPI normalization helper for desktop-os agents.

Computes the downscale factor matching Claude/vision token budgets:
    scale = min(1.0, 1568 / long_edge, math.sqrt(1_150_000 / total_pixels))

Also provides 2x Retina logical-vs-physical coordinate conversion helpers
and a CLI self-test (`--self-test` or `--synthetic`).
"""

from __future__ import annotations

import argparse
import json
import math
import sys
from dataclasses import asdict, dataclass


@dataclass(frozen=True)
class ScaleResult:
    src_width: int
    src_height: int
    scale: float
    scaled_width: int
    scaled_height: int


def compute_image_scale(width: int, height: int) -> ScaleResult:
    """Compute resize scale using exact max long-edge (1568) and megapixel (1.15M) caps."""
    if width <= 0 or height <= 0:
        raise ValueError(f"Dimensions must be positive, got {width}x{height}")

    long_edge = max(width, height)
    total_pixels = width * height
    scale = min(1.0, 1568 / long_edge, math.sqrt(1_150_000 / total_pixels))
    return ScaleResult(
        src_width=width,
        src_height=height,
        scale=scale,
        scaled_width=round(width * scale),
        scaled_height=round(height * scale),
    )


def model_to_screen_coords(
    model_x: float,
    model_y: float,
    src_width: int,
    src_height: int,
    backing_scale: float = 1.0,
) -> tuple[int, int]:
    """Map coordinates predicted on a normalized screenshot back to OS input space.

    When screenshots are captured from a 2x Retina backing buffer (`src_width=2560,
    src_height=1440`) while OS click events expect logical points (`1280x720`), pass
    `backing_scale=2.0`.
    """
    if backing_scale <= 0:
        raise ValueError(f"backing_scale must be positive, got {backing_scale}")

    res = compute_image_scale(src_width, src_height)
    physical_x = model_x / res.scale
    physical_y = model_y / res.scale
    logical_x = round(physical_x / backing_scale)
    logical_y = round(physical_y / backing_scale)
    return logical_x, logical_y


def retina_2x_to_logical(
    model_x: float,
    model_y: float,
    capture_width: int = 2560,
    capture_height: int = 1440,
) -> tuple[int, int]:
    """Convenience helper for 2x Retina captures of a locked 1280x720 logical display."""
    return model_to_screen_coords(
        model_x,
        model_y,
        src_width=capture_width,
        src_height=capture_height,
        backing_scale=2.0,
    )


def run_self_test() -> None:
    """Verify exact formula outputs and 2x Retina round-trips."""
    # Case 1: Locked 1280x720 (921,600 px <= 1,150,000 and long_edge 1280 <= 1568) -> scale == 1.0
    locked = compute_image_scale(1280, 720)
    assert math.isclose(locked.scale, 1.0, rel_tol=1e-9), locked
    assert (locked.scaled_width, locked.scaled_height) == (1280, 720)

    # Case 2: 2x Retina capture of 1280x720 -> 2560x1440 (3,686,400 px)
    retina = compute_image_scale(2560, 1440)
    expected_scale = min(1.0, 1568 / 2560, math.sqrt(1_150_000 / (2560 * 1440)))
    assert math.isclose(retina.scale, expected_scale, rel_tol=1e-12), retina
    lx, ly = retina_2x_to_logical(retina.scaled_width / 2, retina.scaled_height / 2)
    assert (lx, ly) == (640, 360), f"Expected center (640, 360), got {(lx, ly)}"

    # Case 3: 4K 3840x2160
    uhd = compute_image_scale(3840, 2160)
    assert uhd.scaled_width <= 1568
    assert uhd.scaled_width * uhd.scaled_height <= 1_160_000

    print(
        json.dumps(
            {
                "status": "ok",
                "locked_1280x720": asdict(locked),
                "retina_2560x1440": asdict(retina),
                "uhd_3840x2160": asdict(uhd),
                "retina_center_logical": [lx, ly],
            },
            indent=2,
        )
    )


def main() -> int:
    parser = argparse.ArgumentParser(description="Normalize desktop screenshot coordinates.")
    parser.add_argument("--width", type=int, default=1280, help="Source screenshot width")
    parser.add_argument("--height", type=int, default=720, help="Source screenshot height")
    parser.add_argument("--x", type=float, default=None, help="Model-predicted X coordinate")
    parser.add_argument("--y", type=float, default=None, help="Model-predicted Y coordinate")
    parser.add_argument(
        "--backing-scale",
        type=float,
        default=1.0,
        help="Display backing scale factor (e.g., 2.0 for Retina 2x)",
    )
    parser.add_argument(
        "--self-test",
        "--synthetic",
        action="store_true",
        dest="self_test",
        help="Run built-in formula and Retina coordinate self-tests",
    )
    args = parser.parse_args()

    if args.self_test:
        run_self_test()
        return 0

    res = compute_image_scale(args.width, args.height)
    payload: dict[str, object] = asdict(res)
    if args.x is not None and args.y is not None:
        sx, sy = model_to_screen_coords(
            args.x,
            args.y,
            src_width=args.width,
            src_height=args.height,
            backing_scale=args.backing_scale,
        )
        payload["screen_coords"] = {"x": sx, "y": sy, "backing_scale": args.backing_scale}
    print(json.dumps(payload, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
