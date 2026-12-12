#!/usr/bin/env bash
set -euo pipefail

# Local coding launch script for ggml-org/llama.cpp llama-server (loopback-only, q8_0 KV cache, Jinja tools)

MODEL_PATH="${MODEL_PATH:?Set MODEL_PATH=/path/to/model-Q4_K_M.gguf}"
HOST="127.0.0.1"
PORT="${PORT:-8080}"
CTX_SIZE="${CTX_SIZE:-32768}"
CACHE_RAM_MB="${CACHE_RAM_MB:-2048}"

exec llama-server \
  -m "$MODEL_PATH" \
  --host "$HOST" \
  --port "$PORT" \
  --jinja \
  -fa on \
  -np 1 \
  -ctk q8_0 \
  -ctv q8_0 \
  --cache-ram "$CACHE_RAM_MB" \
  -c "$CTX_SIZE"
