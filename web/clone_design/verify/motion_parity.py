#!/usr/bin/env python3
"""Immutable video-vs-video motion parity comparator (FFmpeg SSIM + PyTorch LPIPS).

Supports:
  - Mode A (user-ref): Compare candidate recording against a user-supplied reference video.
  - Mode B (auto-ref): Compare candidate recording against an auto-recorded reference capture.
"""

from __future__ import annotations

import argparse
import importlib.util
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any

DEFAULT_SSIM_THRESHOLD = 0.90
DEFAULT_LPIPS_THRESHOLD = 0.12
DEFAULT_FPS = 5.0
DEFAULT_NET = "alex"


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        prog="motion_parity.py",
        description="Compare reference vs candidate motion videos via FFmpeg SSIM (>= 0.90) and PyTorch LPIPS (<= 0.12).",
    )
    parser.add_argument(
        "--ref",
        type=Path,
        help="Path to reference video (Mode A user video or Mode B auto-recorded reference video).",
    )
    parser.add_argument(
        "--cand",
        type=Path,
        help="Path to candidate video captured during Motion Mode.",
    )
    parser.add_argument(
        "--mode",
        choices=["auto", "user-ref", "auto-ref"],
        default="auto",
        help="Reference source mode: 'user-ref' (Mode A), 'auto-ref' (Mode B), or 'auto' (default).",
    )
    parser.add_argument(
        "--fps",
        type=float,
        default=DEFAULT_FPS,
        help=f"Sampling FPS for frame extraction & alignment (default: {DEFAULT_FPS}).",
    )
    parser.add_argument(
        "--ssim-threshold",
        type=float,
        default=DEFAULT_SSIM_THRESHOLD,
        help=f"Minimum required FFmpeg SSIM score (default: {DEFAULT_SSIM_THRESHOLD}).",
    )
    parser.add_argument(
        "--lpips-threshold",
        type=float,
        default=DEFAULT_LPIPS_THRESHOLD,
        help=f"Maximum allowed mean LPIPS distance (default: {DEFAULT_LPIPS_THRESHOLD}).",
    )
    parser.add_argument(
        "--lpips-net",
        choices=["alex", "vgg", "squeeze"],
        default=DEFAULT_NET,
        help=f"LPIPS backbone network (default: {DEFAULT_NET}).",
    )
    parser.add_argument(
        "--work-dir",
        type=Path,
        default=None,
        help="Optional working directory for extracted frames (uses temporary directory if omitted).",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Validate configuration, inspect available tools/packages, and emit the planned pipeline as JSON without running FFmpeg/LPIPS.",
    )
    return parser.parse_args(argv)


def check_dependencies() -> dict[str, bool]:
    return {
        "ffmpeg": shutil.which("ffmpeg") is not None,
        "ffprobe": shutil.which("ffprobe") is not None,
        "torch": importlib.util.find_spec("torch") is not None,
        "lpips": importlib.util.find_spec("lpips") is not None,
        "PIL": importlib.util.find_spec("PIL") is not None,
    }


def probe_video_dimensions(video_path: Path) -> tuple[int, int]:
    cmd = [
        "ffprobe",
        "-v",
        "error",
        "-select_streams",
        "v:0",
        "-show_entries",
        "stream=width,height",
        "-of",
        "json",
        str(video_path),
    ]
    proc = subprocess.run(cmd, capture_output=True, text=True, check=True)
    data = json.loads(proc.stdout)
    streams = data.get("streams", [])
    if not streams:
        raise RuntimeError(f"No video stream found in {video_path}")
    return int(streams[0]["width"]), int(streams[0]["height"])


def compute_ffmpeg_ssim(ref_path: Path, cand_path: Path, fps: float, width: int, height: int) -> float:
    filtergraph = (
        f"[0:v]fps={fps},scale={width}:{height}:flags=bicubic,format=yuv420p,setpts=PTS-STARTPTS[cand];"
        f"[1:v]fps={fps},scale={width}:{height}:flags=bicubic,format=yuv420p,setpts=PTS-STARTPTS[ref];"
        f"[cand][ref]ssim"
    )
    cmd = [
        "ffmpeg",
        "-hide_banner",
        "-i",
        str(cand_path),
        "-i",
        str(ref_path),
        "-lavfi",
        filtergraph,
        "-f",
        "null",
        "-",
    ]
    proc = subprocess.run(cmd, capture_output=True, text=True, check=True)
    match = re.search(r"SSIM\s+.*?All:([0-9]*\.?[0-9]+)", proc.stderr)
    if not match:
        raise RuntimeError(f"Could not parse FFmpeg SSIM score from stderr:\n{proc.stderr[-600:]}")
    return float(match.group(1))


def extract_frames(video_path: Path, out_dir: Path, fps: float, width: int, height: int) -> list[Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    pattern = str(out_dir / "frame_%05d.png")
    cmd = [
        "ffmpeg",
        "-hide_banner",
        "-loglevel",
        "error",
        "-i",
        str(video_path),
        "-vf",
        f"fps={fps},scale={width}:{height}:flags=bicubic",
        pattern,
    ]
    subprocess.run(cmd, check=True)
    return sorted(out_dir.glob("frame_*.png"))


def compute_lpips(ref_frames: list[Path], cand_frames: list[Path], net: str) -> dict[str, Any]:
    import lpips  # type: ignore[import-untyped]
    import torch  # type: ignore[import-untyped]
    from PIL import Image  # type: ignore[import-untyped]

    pair_count = min(len(ref_frames), len(cand_frames))
    if pair_count == 0:
        raise RuntimeError("No frames extracted for LPIPS comparison.")

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    loss_fn = lpips.LPIPS(net=net).to(device)
    loss_fn.eval()

    def to_tensor(path: Path) -> Any:
        with Image.open(path) as img:
            rgb = img.convert("RGB")
            raw = torch.ByteTensor(torch.ByteStorage.from_buffer(rgb.tobytes()))
            tensor = raw.view(rgb.height, rgb.width, 3).permute(2, 0, 1).float()
            return (tensor / 127.5 - 1.0).unsqueeze(0).to(device)

    scores: list[float] = []
    with torch.no_grad():
        for ref_path, cand_path in zip(ref_frames[:pair_count], cand_frames[:pair_count]):
            dist = loss_fn(to_tensor(ref_path), to_tensor(cand_path))
            scores.append(float(dist.item()))

    mean_score = sum(scores) / len(scores)
    return {
        "frameCount": pair_count,
        "refFramesTotal": len(ref_frames),
        "candFramesTotal": len(cand_frames),
        "lpipsMean": round(mean_score, 4),
        "lpipsMax": round(max(scores), 4),
        "lpipsMin": round(min(scores), 4),
    }


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    deps = check_dependencies()

    if args.fps <= 0:
        print("Error: --fps must be > 0.", file=sys.stderr)
        return 2

    if args.dry_run:
        payload = {
            "dryRun": True,
            "mode": args.mode,
            "ref": str(args.ref) if args.ref else None,
            "cand": str(args.cand) if args.cand else None,
            "refExists": args.ref.is_file() if args.ref else None,
            "candExists": args.cand.is_file() if args.cand else None,
            "fps": args.fps,
            "lpipsNet": args.lpips_net,
            "thresholds": {
                "ssimMin": args.ssim_threshold,
                "lpipsMax": args.lpips_threshold,
            },
            "dependencies": deps,
        }
        print(json.dumps(payload, indent=2))
        return 0

    if not args.ref or not args.cand:
        print("Error: --ref and --cand are required unless --dry-run is set.", file=sys.stderr)
        return 2

    if not args.ref.is_file():
        print(f"Error: Reference video not found: {args.ref}", file=sys.stderr)
        return 2

    if not args.cand.is_file():
        print(f"Error: Candidate video not found: {args.cand}", file=sys.stderr)
        return 2

    missing = [name for name, ok in deps.items() if not ok]
    if missing:
        print(f"Error: Missing required runtime dependencies: {', '.join(missing)}", file=sys.stderr)
        return 2

    try:
        ref_w, ref_h = probe_video_dimensions(args.ref)
        ssim_score = compute_ffmpeg_ssim(args.ref, args.cand, args.fps, ref_w, ref_h)

        if args.work_dir:
            args.work_dir.mkdir(parents=True, exist_ok=True)
            ref_dir = args.work_dir / "ref_frames"
            cand_dir = args.work_dir / "cand_frames"
            ref_frames = extract_frames(args.ref, ref_dir, args.fps, ref_w, ref_h)
            cand_frames = extract_frames(args.cand, cand_dir, args.fps, ref_w, ref_h)
            lpips_stats = compute_lpips(ref_frames, cand_frames, args.lpips_net)
        else:
            with tempfile.TemporaryDirectory(prefix="motion_parity_") as tmp:
                tmp_path = Path(tmp)
                ref_frames = extract_frames(args.ref, tmp_path / "ref_frames", args.fps, ref_w, ref_h)
                cand_frames = extract_frames(args.cand, tmp_path / "cand_frames", args.fps, ref_w, ref_h)
                lpips_stats = compute_lpips(ref_frames, cand_frames, args.lpips_net)
    except Exception as exc:  # noqa: BLE001
        print(f"Error running motion parity comparison: {exc}", file=sys.stderr)
        return 2

    ssim_rounded = round(ssim_score, 4)
    ssim_passed = ssim_rounded >= args.ssim_threshold
    lpips_passed = lpips_stats["lpipsMean"] <= args.lpips_threshold
    passed = ssim_passed and lpips_passed

    report = {
        "passed": passed,
        "mode": args.mode,
        "ref": str(args.ref),
        "cand": str(args.cand),
        "dimensions": {"width": ref_w, "height": ref_h},
        "fps": args.fps,
        "lpipsNet": args.lpips_net,
        "thresholds": {
            "ssimMin": args.ssim_threshold,
            "lpipsMax": args.lpips_threshold,
        },
        "metrics": {
            "ssim": ssim_rounded,
            "ssimPassed": ssim_passed,
            **lpips_stats,
            "lpipsPassed": lpips_passed,
        },
    }
    print(json.dumps(report, indent=2))
    return 0 if passed else 1


if __name__ == "__main__":
    os.environ.setdefault("PYTHONUNBUFFERED", "1")
    sys.exit(main())
