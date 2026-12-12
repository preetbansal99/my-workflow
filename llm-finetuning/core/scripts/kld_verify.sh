#!/usr/bin/env bash
set -euo pipefail

# Kullback-Leibler Divergence (KLD) quantization verification gate via llama.cpp llama-perplexity.
# Compares quantized GGUF output logits against FP16/BF16 reference GGUF on a domain calibration corpus.

FP16_MODEL=""
QUANT_MODEL=""
CORPUS=""
KLD_FILE=""
MAX_MEAN_KLD="0.05"
MAX_P99_KLD="0.01"
CHUNKS="64"
CTX="512"
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: kld_verify.sh --fp16 <fp16.gguf> --quant <quant.gguf> --corpus <domain_calib.txt> [options]

Options:
  --kld-file <path>       Baseline logits file path (default: <fp16>.kld)
  --max-mean-kld <float>  Maximum allowed mean KLD (default: 0.05)
  --max-p99-kld <float>   Maximum allowed 99th percentile KLD (default: 0.01)
  --chunks <int>          Number of corpus chunks to evaluate (default: 64)
  --ctx <int>             Context window size per chunk (default: 512)
  --dry-run               Print commands without executing llama-perplexity
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --fp16) FP16_MODEL="$2"; shift 2 ;;
    --quant) QUANT_MODEL="$2"; shift 2 ;;
    --corpus) CORPUS="$2"; shift 2 ;;
    --kld-file) KLD_FILE="$2"; shift 2 ;;
    --max-mean-kld) MAX_MEAN_KLD="$2"; shift 2 ;;
    --max-p99-kld) MAX_P99_KLD="$2"; shift 2 ;;
    --chunks) CHUNKS="$2"; shift 2 ;;
    --ctx) CTX="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

if [[ -z "$FP16_MODEL" || -z "$QUANT_MODEL" || -z "$CORPUS" ]]; then
  echo "ERROR: --fp16, --quant, and --corpus are required." >&2
  usage
  exit 2
fi

KLD_FILE="${KLD_FILE:-${FP16_MODEL}.kld}"

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[DRY-RUN] 1) llama-perplexity -m \"$FP16_MODEL\" -f \"$CORPUS\" -c \"$CTX\" --chunks \"$CHUNKS\" --kl-divergence-base \"$KLD_FILE\""
  echo "[DRY-RUN] 2) llama-perplexity -m \"$QUANT_MODEL\" -f \"$CORPUS\" -c \"$CTX\" --chunks \"$CHUNKS\" --kl-divergence-base \"$KLD_FILE\" --kl-divergence"
  exit 0
fi

command -v llama-perplexity >/dev/null 2>&1 || {
  echo "ERROR: llama-perplexity not found on PATH. Install llama.cpp tools first." >&2
  exit 2
}

[[ -f "$FP16_MODEL" ]] || { echo "ERROR: Missing FP16/BF16 model: $FP16_MODEL" >&2; exit 2; }
[[ -f "$QUANT_MODEL" ]] || { echo "ERROR: Missing quantized model: $QUANT_MODEL" >&2; exit 2; }
[[ -f "$CORPUS" ]] || { echo "ERROR: Missing calibration corpus: $CORPUS" >&2; exit 2; }

if [[ ! -f "$KLD_FILE" ]]; then
  echo "Capturing FP16/BF16 reference logits -> $KLD_FILE ..."
  llama-perplexity -m "$FP16_MODEL" -f "$CORPUS" -c "$CTX" --chunks "$CHUNKS" --kl-divergence-base "$KLD_FILE"
fi

echo "Evaluating KLD of quantized model vs baseline ..."
LOG_OUT="$(llama-perplexity -m "$QUANT_MODEL" -f "$CORPUS" -c "$CTX" --chunks "$CHUNKS" --kl-divergence-base "$KLD_FILE" --kl-divergence 2>&1 | tee /dev/stderr)"

python3 - "$LOG_OUT" "$MAX_MEAN_KLD" "$MAX_P99_KLD" <<'PY'
import re
import sys

log_text, max_mean_s, max_p99_s = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])
mean_match = re.search(r"Mean\s+KLD:\s*([0-9eE.+-]+)", log_text)
p99_match = re.search(r"99%\s+percentile:\s*([0-9eE.+-]+)", log_text) or re.search(r"99\.0+%\s*:\s*([0-9eE.+-]+)", log_text)

if not mean_match:
    print("FAIL: Could not parse 'Mean KLD' from llama-perplexity output.", file=sys.stderr)
    sys.exit(1)

mean_kld = float(mean_match.group(1))
p99_kld = float(p99_match.group(1)) if p99_match else None

print(f"Parsed KLD -> mean={mean_kld:.6f} (max {max_mean_s}), p99={p99_kld if p99_kld is not None else 'n/a'} (max {max_p99_s})")
if mean_kld > max_mean_s:
    print(f"FAIL: Mean KLD {mean_kld:.6f} exceeds limit {max_mean_s}", file=sys.stderr)
    sys.exit(1)
if p99_kld is not None and p99_kld > max_p99_s:
    print(f"FAIL: 99% KLD {p99_kld:.6f} exceeds limit {max_p99_s}", file=sys.stderr)
    sys.exit(1)
print("PASS: KLD quantization gate succeeded.")
PY
