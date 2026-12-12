#!/usr/bin/env bash
# Wire OpenCode to a local Ollama-served model and launch it.
# Usage: launch-opencode.sh <model>   e.g. launch-opencode.sh qwen3-coder
#
# Unlike Claude Code (which speaks Ollama's Anthropic endpoint via env vars),
# OpenCode speaks Ollama's OpenAI-compatible endpoint via a provider block in
# opencode.json. This script writes that block (idempotently) and starts OpenCode.
#
# The one-command alternative maintained by Ollama is:  ollama launch opencode
set -euo pipefail

export PATH="$HOME/.local/ollama/bin:$PATH"
MODEL="${1:?usage: launch-opencode.sh <model>}"
URL="http://localhost:11434"
CFG_DIR="$HOME/.config/opencode"
CFG="$CFG_DIR/opencode.json"

# Ensure the Ollama daemon is up.
if ! curl -s "$URL/api/version" >/dev/null 2>&1; then
  echo "[opencode] starting ollama serve ..."
  nohup ollama serve > "$HOME/.local/ollama/serve.log" 2>&1 &
  for _ in $(seq 1 20); do curl -s "$URL/api/version" >/dev/null 2>&1 && break; sleep 1; done
fi

# Confirm the model is actually pulled (selection fails silently otherwise).
if ! ollama list 2>/dev/null | awk '{print $1}' | grep -qx "$MODEL"; then
  echo "[opencode] WARNING: model '$MODEL' is not pulled. Run: ollama pull $MODEL  (or make-model.sh)"
fi

mkdir -p "$CFG_DIR"
# Write a minimal, valid provider block. Note the REQUIRED /v1 suffix and the
# OpenAI-compatible package — this is NOT the Anthropic endpoint Claude Code uses.
cat > "$CFG" <<EOF
{
  "\$schema": "https://opencode.ai/config.json",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama (local)",
      "options": { "baseURL": "$URL/v1" },
      "models": { "$MODEL": { "name": "$MODEL (local)" } }
    }
  },
  "model": "ollama/$MODEL"
}
EOF
echo "[opencode] wrote $CFG  (provider=ollama, model=ollama/$MODEL, baseURL=$URL/v1)"

command -v opencode >/dev/null || { echo "ERROR: opencode not installed. See opencode.ai/docs."; exit 1; }
exec opencode
