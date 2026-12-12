#!/usr/bin/env bash
set -euo pipefail

# hardware_probe.sh — Probe Apple Silicon RAM / wired memory cap or NVIDIA VRAM + installed local LLM tools.

JSON_ONLY=0
if [[ "${1:-}" == "--json" ]]; then
  JSON_ONLY=1
elif [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'EOF'
Usage: hardware_probe.sh [--json]

Probes Apple Silicon unified memory & iogpu.wired_limit_mb (leaving 4-8 GB OS headroom)
or NVIDIA GPU VRAM via nvidia-smi, and detects installed local LLM binaries/tools.
EOF
  exit 0
fi

OS_NAME="$(uname -s)"
ARCH="$(uname -m)"

has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

TOOL_LLMFIT="no"; has_cmd llmfit && TOOL_LLMFIT="yes"
TOOL_UVX="no"; has_cmd uvx && TOOL_UVX="yes"
TOOL_GGUF_PARSER="no"; has_cmd gguf-parser-go && TOOL_GGUF_PARSER="yes"
TOOL_LLAMA_SERVER="no"; has_cmd llama-server && TOOL_LLAMA_SERVER="yes"
TOOL_OMLX="no"; has_cmd omlx && TOOL_OMLX="yes"
TOOL_VLLM_MLX="no"; has_cmd vllm-mlx && TOOL_VLLM_MLX="yes"
TOOL_OLLAMA="no"; has_cmd ollama && TOOL_OLLAMA="yes"

CHIP="unknown"
TOTAL_RAM_GB="0"
TOTAL_RAM_MB="0"
WIRED_LIMIT_MB="n/a"
SAFE_WIRED_CEILING_MB="n/a"
GPU_INFO="none"

if [[ "$OS_NAME" == "Darwin" ]]; then
  CHIP="$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo "Apple Silicon")"
  MEM_BYTES="$(sysctl -n hw.memsize 2>/dev/null || echo 0)"
  TOTAL_RAM_MB="$(( MEM_BYTES / 1024 / 1024 ))"
  TOTAL_RAM_GB="$(( MEM_BYTES / 1024 / 1024 / 1024 ))"
  WIRED_LIMIT_MB="$(sysctl -n iogpu.wired_limit_mb 2>/dev/null || echo "unset")"
  # Leave at least 6144 MB (6 GB; within 4-8 GB reserve) for macOS WindowServer & system daemons
  RESERVE_MB=6144
  if (( TOTAL_RAM_MB <= 16384 )); then
    RESERVE_MB=5120
  elif (( TOTAL_RAM_MB >= 98304 )); then
    RESERVE_MB=8192
  fi
  if (( TOTAL_RAM_MB > RESERVE_MB )); then
    SAFE_WIRED_CEILING_MB="$(( TOTAL_RAM_MB - RESERVE_MB ))"
  fi
  GPU_INFO="$CHIP (Unified ${TOTAL_RAM_GB} GB)"
else
  if [[ -r /proc/meminfo ]]; then
    MEM_KB="$(awk '/MemTotal:/ {print $2}' /proc/meminfo)"
    TOTAL_RAM_MB="$(( MEM_KB / 1024 ))"
    TOTAL_RAM_GB="$(( MEM_KB / 1024 / 1024 ))"
  fi
  if has_cmd nvidia-smi; then
    GPU_INFO="$(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2>/dev/null | tr '\n' '; ' | sed 's/; $//')"
  fi
fi

if [[ "$JSON_ONLY" -eq 1 ]]; then
  python3 - "$OS_NAME" "$ARCH" "$GPU_INFO" "$TOTAL_RAM_MB" "$WIRED_LIMIT_MB" "$SAFE_WIRED_CEILING_MB" \
    "$TOOL_LLMFIT" "$TOOL_UVX" "$TOOL_GGUF_PARSER" "$TOOL_LLAMA_SERVER" "$TOOL_OMLX" "$TOOL_VLLM_MLX" "$TOOL_OLLAMA" <<'PY'
import json, sys
print(json.dumps({
    "os": sys.argv[1],
    "arch": sys.argv[2],
    "accelerator": sys.argv[3],
    "total_ram_mb": int(sys.argv[4]),
    "iogpu_wired_limit_mb": sys.argv[5],
    "safe_wired_ceiling_mb": sys.argv[6],
    "tools": {
        "llmfit": sys.argv[7] == "yes",
        "uvx_for_hf_mem": sys.argv[8] == "yes",
        "gguf-parser-go": sys.argv[9] == "yes",
        "llama-server": sys.argv[10] == "yes",
        "omlx": sys.argv[11] == "yes",
        "vllm-mlx": sys.argv[12] == "yes",
        "ollama": sys.argv[13] == "yes",
    },
}, indent=2))
PY
  exit 0
fi

cat <<EOF
=== Local LLM Hardware Probe ===
OS / Arch          : $OS_NAME / $ARCH
Accelerator        : $GPU_INFO
System RAM         : ${TOTAL_RAM_GB} GB (${TOTAL_RAM_MB} MB)
iogpu.wired_limit  : $WIRED_LIMIT_MB MB (safe ceiling: $SAFE_WIRED_CEILING_MB MB; leaves 4-8 GB for macOS)

=== Available Local Tooling ===
llmfit             : $TOOL_LLMFIT
uvx (hf-mem)       : $TOOL_UVX
gguf-parser-go     : $TOOL_GGUF_PARSER
llama-server       : $TOOL_LLAMA_SERVER
omlx               : $TOOL_OMLX
vllm-mlx           : $TOOL_VLLM_MLX
ollama             : $TOOL_OLLAMA
EOF

if [[ "$TOOL_LLMFIT" == "yes" ]]; then
  echo ""
  echo "=== llmfit summary ==="
  llmfit --json 2>/dev/null | head -n 40 || true
fi
