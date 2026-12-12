#!/usr/bin/env bash
set -euo pipefail

# Production multi-LoRA vLLM server with prefix caching and quantized base weights (FP8 / NVFP4).
# Never use archived text-generation-inference (TGI).

BASE_MODEL="${BASE_MODEL:-Qwen/Qwen3-8B}"
QUANTIZATION="${QUANTIZATION:-fp8}"
PORT="${PORT:-8000}"
HOST="${HOST:-0.0.0.0}"
MAX_MODEL_LEN="${MAX_MODEL_LEN:-16384}"
LORA_MODULES="${LORA_MODULES:-support-router=./outputs/support-adapter sql-analyst=./outputs/sql-adapter}"
TOOL_PARSER="${TOOL_PARSER:-hermes}"

exec vllm serve "$BASE_MODEL" \
  --host "$HOST" \
  --port "$PORT" \
  --quantization "$QUANTIZATION" \
  --enable-prefix-caching \
  --enable-lora \
  --max-loras 8 \
  --max-lora-rank 64 \
  --max-model-len "$MAX_MODEL_LEN" \
  --enable-auto-tool-choice \
  --tool-call-parser "$TOOL_PARSER" \
  --lora-modules $LORA_MODULES
