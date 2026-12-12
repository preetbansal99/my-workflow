#!/usr/bin/env bash
set -euo pipefail

# Healthchecks.io liveness wrapper:
# - Pings <HC_PING_URL>/start before execution
# - Runs EXIT trap to ping success (<HC_PING_URL>${HC_SUCCESS_SUFFIX:-}) or <HC_PING_URL>/fail
# - Enforces a "green-but-empty" check hook so silent zero-output/zero-row runs fail loudly

HC_PING_URL="${HC_PING_URL:-}"
HC_TIMEOUT_SEC="${HC_TIMEOUT_SEC:-10}"
HC_CHECK_CMD="${HC_CHECK_CMD:-}"
HC_REQUIRE_NONEMPTY="${HC_REQUIRE_NONEMPTY:-0}"
HC_SUCCESS_SUFFIX="${HC_SUCCESS_SUFFIX:-}" # Standard Healthchecks.io uses base URL; set "/success" for custom relays
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage:
  heartbeat.sh [OPTIONS] -- <command...>

Options:
  --ping-url <url>      Healthchecks.io ping URL (or set HC_PING_URL)
  --check-cmd <cmd>     Green-but-empty validation command run after exit 0 (or set HC_CHECK_CMD)
  --require-nonempty    Fail if wrapped command produces zero stdout bytes
  --success-suffix <s>  Optional suffix for success ping (default: ""; e.g. "/success" or "/0")
  --dry-run             Print Healthchecks pings and command without executing side effects
  -h, --help            Show help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ping-url)
      HC_PING_URL="${2:-}"
      shift 2
      ;;
    --check-cmd)
      HC_CHECK_CMD="${2:-}"
      shift 2
      ;;
    --require-nonempty)
      HC_REQUIRE_NONEMPTY=1
      shift
      ;;
    --success-suffix)
      HC_SUCCESS_SUFFIX="${2:-}"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    *)
      echo "Unknown option: $1 (use -- before command)" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ $# -lt 1 ]]; then
  echo "Error: missing wrapped command after --" >&2
  usage >&2
  exit 2
fi

ping_hc() {
  local suffix="$1"
  local body="${2:-}"
  if [[ -z "$HC_PING_URL" ]]; then
    return 0
  fi
  local url="${HC_PING_URL%/}${suffix}"
  if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] ping $url"
    return 0
  fi
  if [[ -n "$body" ]]; then
    curl -fsS -m "$HC_TIMEOUT_SEC" --retry 3 --data-raw "$body" "$url" >/dev/null || true
  else
    curl -fsS -m "$HC_TIMEOUT_SEC" --retry 3 "$url" >/dev/null || true
  fi
}

RUN_COMPLETED=false
RUN_FAILED=true
OUT_LOG="$(mktemp)"

cleanup() {
  local rc=$?
  if [[ "$RUN_COMPLETED" != true || $rc -ne 0 || "$RUN_FAILED" == true ]]; then
    local tail_msg=""
    if [[ -s "$OUT_LOG" ]]; then
      tail_msg="$(tail -c 4096 "$OUT_LOG" || true)"
    fi
    ping_hc "/fail" "$tail_msg"
  else
    ping_hc "$HC_SUCCESS_SUFFIX"
  fi
  rm -f "$OUT_LOG"
}
trap cleanup EXIT

if [[ "$DRY_RUN" == true ]]; then
  ping_hc "/start"
  echo "[DRY-RUN] exec: $*"
  if [[ -n "$HC_CHECK_CMD" ]]; then
    echo "[DRY-RUN] check-cmd: $HC_CHECK_CMD"
  fi
  RUN_COMPLETED=true
  RUN_FAILED=false
  ping_hc "$HC_SUCCESS_SUFFIX"
  trap - EXIT
  rm -f "$OUT_LOG"
  exit 0
fi

ping_hc "/start"

set +e
"$@" | tee "$OUT_LOG"
CMD_RC=${PIPESTATUS[0]}
set -e

if [[ $CMD_RC -ne 0 ]]; then
  echo "heartbeat.sh: wrapped command failed with exit code $CMD_RC" >&2
  RUN_COMPLETED=true
  RUN_FAILED=true
  exit "$CMD_RC"
fi

# Green-but-empty guard: fail if stdout is empty when required
if [[ "$HC_REQUIRE_NONEMPTY" == "1" && ! -s "$OUT_LOG" ]]; then
  echo "heartbeat.sh: green-but-empty failure (command exited 0 with empty stdout)" >&2
  RUN_COMPLETED=true
  RUN_FAILED=true
  exit 1
fi

# Green-but-empty hook: run custom check command (e.g. row count > 0)
if [[ -n "$HC_CHECK_CMD" ]]; then
  if ! bash -c "$HC_CHECK_CMD"; then
    echo "heartbeat.sh: green-but-empty check-cmd failed: $HC_CHECK_CMD" >&2
    RUN_COMPLETED=true
    RUN_FAILED=true
    exit 1
  fi
fi

RUN_COMPLETED=true
RUN_FAILED=false
