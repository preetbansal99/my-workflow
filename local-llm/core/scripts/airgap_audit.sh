#!/usr/bin/env bash
set -euo pipefail

# airgap_audit.sh — Export 2026 offline & telemetry kill-switches and execute inside a networkless sandbox.

PRINT_ONLY=0
NO_SANDBOX=0

usage() {
  cat <<'EOF'
Usage: airgap_audit.sh [--print-env] [--no-sandbox] -- <command> [args...]

Exports HF_HUB_OFFLINE=1, TRANSFORMERS_OFFLINE=1, and all telemetry kill-switches BEFORE running <command>.
On macOS, wraps <command> with `sandbox-exec -n no-internet` by default.
On Linux, uses `airgap-check --run` if installed.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --print-env) PRINT_ONLY=1; shift ;;
    --no-sandbox) NO_SANDBOX=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    *) echo "Unknown option before '--': $1" >&2; usage; exit 2 ;;
  esac
done

export HF_HUB_OFFLINE=1
export TRANSFORMERS_OFFLINE=1
export HF_HUB_DISABLE_TELEMETRY=1
export DO_NOT_TRACK=1
export VLLM_NO_USAGE_STATS=1
export GRADIO_ANALYTICS_ENABLED=False
export ANONYMIZED_TELEMETRY=False
export CHROMA_TELEMETRY_IMPL=none
export LITELLM_LOCAL_MODEL_COST_MAP=True
export PROMPTFOO_DISABLE_TELEMETRY=1
export PROMPTFOO_DISABLE_UPDATE=1

if [[ "$PRINT_ONLY" -eq 1 || $# -eq 0 ]]; then
  cat <<EOF
HF_HUB_OFFLINE=$HF_HUB_OFFLINE
TRANSFORMERS_OFFLINE=$TRANSFORMERS_OFFLINE
HF_HUB_DISABLE_TELEMETRY=$HF_HUB_DISABLE_TELEMETRY
DO_NOT_TRACK=$DO_NOT_TRACK
VLLM_NO_USAGE_STATS=$VLLM_NO_USAGE_STATS
GRADIO_ANALYTICS_ENABLED=$GRADIO_ANALYTICS_ENABLED
ANONYMIZED_TELEMETRY=$ANONYMIZED_TELEMETRY
CHROMA_TELEMETRY_IMPL=$CHROMA_TELEMETRY_IMPL
LITELLM_LOCAL_MODEL_COST_MAP=$LITELLM_LOCAL_MODEL_COST_MAP
PROMPTFOO_DISABLE_TELEMETRY=$PROMPTFOO_DISABLE_TELEMETRY
PROMPTFOO_DISABLE_UPDATE=$PROMPTFOO_DISABLE_UPDATE
EOF
  exit 0
fi

if [[ "$NO_SANDBOX" -eq 1 ]]; then
  exec "$@"
fi

if [[ "$(uname -s)" == "Darwin" ]] && command -v sandbox-exec >/dev/null 2>&1; then
  exec sandbox-exec -n no-internet "$@"
elif command -v airgap-check >/dev/null 2>&1; then
  exec airgap-check --run "$@"
else
  echo "WARN: Neither sandbox-exec nor airgap-check available; running with offline kill-switches only." >&2
  exec "$@"
fi
