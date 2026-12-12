#!/usr/bin/env bash
# Stateless scheduled agent runner with:
#  - Deterministic pre-flight check (HEARTBEAT_OK short-circuit before LLM invocation)
#  - Two-layer budget: OS `timeout` + agent `--max-turns`
#  - No `--resume` / `--continue` (prevents quadratic token burn)
#  - Optional anthropics/sandbox-runtime (`srt`) wrapper when available
#  - Single-instance lock via flock (or mkdir fallback on macOS)

set -euo pipefail

AGENT_BIN="${AGENT_BIN:-claude}"
MAX_TURNS="${MAX_TURNS:-5}"
OS_TIMEOUT_SEC="${OS_TIMEOUT_SEC:-180}"
STATE_DIR="${STATE_DIR:-/tmp/personal-agent-state}"
PENDING_FILE="${PENDING_FILE:-${STATE_DIR}/pending.json}"
PROMPT_FILE="${PROMPT_FILE:-${STATE_DIR}/prompt.txt}"
USE_SRT="${USE_SRT:-auto}" # auto | true | false

mkdir -p "${STATE_DIR}"

# 1. Single-instance lock (portable fallback if flock is unavailable)
LOCK_DIR="${STATE_DIR}/job.lock"
if ! mkdir "${LOCK_DIR}" 2>/dev/null; then
  echo "HEARTBEAT_SKIP: previous run still active"
  exit 0
fi
cleanup() { rmdir "${LOCK_DIR}" 2>/dev/null || true; }
trap cleanup EXIT

# 2. Zero-token deterministic pre-flight gate
if [[ ! -s "${PENDING_FILE}" ]]; then
  echo "HEARTBEAT_OK"
  exit 0
fi

if [[ "${DRY_RUN:-0}" == "1" ]]; then
  echo "DRY_RUN: would execute ${AGENT_BIN} with timeout=${OS_TIMEOUT_SEC}s --max-turns ${MAX_TURNS} (stateless)"
  exit 0
fi

PROMPT_TEXT="Inspect ${PENDING_FILE}. Process actionable items using allowlisted tools only. If nothing requires action, reply exactly HEARTBEAT_OK."
if [[ -s "${PROMPT_FILE}" ]]; then
  PROMPT_TEXT="$(cat "${PROMPT_FILE}")"
fi

# 3. Build stateless agent command (never pass --resume or --continue)
CMD=("${AGENT_BIN}" "-p" "--max-turns" "${MAX_TURNS}" "${PROMPT_TEXT}")

if [[ "${USE_SRT}" == "true" ]] || { [[ "${USE_SRT}" == "auto" ]] && command -v srt >/dev/null 2>&1; }; then
  CMD=("srt" "${CMD[@]}")
fi

# 4. Enforce OS wall-clock timeout around agent execution
TIMEOUT_BIN="timeout"
if ! command -v timeout >/dev/null 2>&1 && command -v gtimeout >/dev/null 2>&1; then
  TIMEOUT_BIN="gtimeout"
fi

OUTPUT="$("${TIMEOUT_BIN}" "${OS_TIMEOUT_SEC}" "${CMD[@]}")"
printf '%s\n' "${OUTPUT}"

# 5. Short-circuit downstream notifications on HEARTBEAT_OK
if [[ "${OUTPUT}" == *"HEARTBEAT_OK"* ]]; then
  exit 0
fi
