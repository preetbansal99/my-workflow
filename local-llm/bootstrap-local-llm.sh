#!/usr/bin/env bash
set -euo pipefail

# bootstrap-local-llm.sh — Install modular Local LLM workflow kit into any target project (zero symlinks).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TARGET=""
USE_RUNTIMES=false
USE_SDKS=false
USE_AGENTS=false
USE_RAG=false
USE_VOICE=false
USE_SCRATCH=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage:
  ./bootstrap-local-llm.sh <target-project-dir> [--all | --runtimes --sdks --agents --rag --voice --scratch] [--dry-run]

Always installs core/ (AGENTS.md, 5 rules, core skills, verification scripts, MCP template) and PROJECT_BRAIN.md if missing.

Overlays:
  --runtimes   Runtimes & Sizing (llama-server, llama-swap, oMLX/vllm-mlx, Ollama coding defaults, vLLM bench)
  --sdks       Embedded SDKs (Sidecar vs Embedded matrix, mlx-swift-lm, Transformers.js v4)
  --agents     Tool Calling & Coding Agents (Claude Code / OpenCode local configs, add-llama-cpp, cli-anything-ollama)
  --rag        Offline RAG (hybrid FTS5+vector RRF script, qmd, knowledge-rag pack)
  --voice      Multimodal & Voice (Pipecat/WebRTC AEC3/Moonshine v2/Kokoro-82M spec, mlx-vlm, moonshine-voice)
  --scratch    From-Scratch Inference Engines (golden_logit_gate.py, inference-optimisation, tensorfold-zig)
  --all        Enable all 6 overlays above
  --dry-run    Print planned copy operations without modifying the target directory
  -h, --help   Show help
EOF
}

if [[ $# -lt 1 ]]; then
  usage >&2
  exit 1
fi

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      USE_RUNTIMES=true
      USE_SDKS=true
      USE_AGENTS=true
      USE_RAG=true
      USE_VOICE=true
      USE_SCRATCH=true
      shift
      ;;
    --runtimes) USE_RUNTIMES=true; shift ;;
    --sdks) USE_SDKS=true; shift ;;
    --agents) USE_AGENTS=true; shift ;;
    --rag) USE_RAG=true; shift ;;
    --voice) USE_VOICE=true; shift ;;
    --scratch) USE_SCRATCH=true; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    -*)
      echo "Error: Unknown flag '$1'" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [[ -z "$TARGET" ]]; then
        TARGET="$1"
        shift
      else
        echo "Error: Unexpected positional argument '$1'" >&2
        usage >&2
        exit 1
      fi
      ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  echo "Error: <target-project-dir> is required." >&2
  usage >&2
  exit 1
fi

CORE_DIR="$SCRIPT_DIR/core"

run_cmd() {
  if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] $*"
  else
    "$@"
  fi
}

copy_dir_contents() {
  local src_dir="$1"
  local dst_dir="$2"
  if [[ -d "$src_dir" ]]; then
    run_cmd mkdir -p "$dst_dir"
    local item
    for item in "$src_dir"/*; do
      if [[ ! -e "$item" ]]; then
        continue
      fi
      case "$(basename "$item")" in
        __pycache__|*.pyc|.DS_Store) continue ;;
      esac
      if [[ "$DRY_RUN" == true ]]; then
        echo "[DRY-RUN] cp -RL \"$item\" \"$dst_dir/\""
      else
        cp -RL "$item" "$dst_dir/"
      fi
    done
  fi
}

seed_if_missing() {
  local src_file="$1"
  local dst_file="$2"
  if [[ -e "$dst_file" ]]; then
    echo "[KEEP] Existing file preserved: $dst_file"
  else
    run_cmd mkdir -p "$(dirname "$dst_file")"
    run_cmd cp -RL "$src_file" "$dst_file"
  fi
}

echo "=== Local LLM Implementations Bootstrap ==="
echo "Kit Root : $SCRIPT_DIR"
echo "Target   : $TARGET"
echo "Overlays : runtimes=$USE_RUNTIMES sdks=$USE_SDKS agents=$USE_AGENTS rag=$USE_RAG voice=$USE_VOICE scratch=$USE_SCRATCH"
echo "Dry Run  : $DRY_RUN"
echo ""

# 1. Core structure & physical copies
run_cmd mkdir -p "$TARGET/.agents/rules" "$TARGET/.agents/skills" "$TARGET/.agents/scripts" "$TARGET/scripts" "$TARGET/templates"
copy_dir_contents "$CORE_DIR/rules" "$TARGET/.agents/rules"
copy_dir_contents "$CORE_DIR/skills" "$TARGET/.agents/skills"
copy_dir_contents "$CORE_DIR/scripts" "$TARGET/.agents/scripts"
copy_dir_contents "$CORE_DIR/scripts" "$TARGET/scripts"
copy_dir_contents "$CORE_DIR/templates" "$TARGET/templates"

seed_if_missing "$CORE_DIR/AGENTS.local-llm.md" "$TARGET/.agents/AGENTS.md"
seed_if_missing "$SCRIPT_DIR/PROJECT_BRAIN.local-llm.template.md" "$TARGET/PROJECT_BRAIN.md"

# 2. Optional overlays
install_overlay() {
  local folder="$1"
  local enabled="$2"
  if [[ "$enabled" != true ]]; then
    return 0
  fi
  echo "Installing overlay: $folder"
  copy_dir_contents "$SCRIPT_DIR/$folder/skills" "$TARGET/.agents/skills"
  copy_dir_contents "$SCRIPT_DIR/$folder/templates" "$TARGET/templates/$folder"
}

install_overlay "runtimes-sizing" "$USE_RUNTIMES"
install_overlay "embedded-sdks" "$USE_SDKS"
install_overlay "tool-calling-agents" "$USE_AGENTS"
install_overlay "offline-rag" "$USE_RAG"
install_overlay "multimodal-voice" "$USE_VOICE"
install_overlay "from-scratch" "$USE_SCRATCH"

if [[ "$DRY_RUN" == false ]]; then
  for f in "$TARGET/.agents/scripts/"*.sh "$TARGET/.agents/scripts/"*.py "$TARGET/scripts/"*.sh "$TARGET/scripts/"*.py; do
    if [[ -f "$f" ]]; then
      chmod +x "$f"
    fi
  done
  if [[ -f "$TARGET/templates/runtimes-sizing/llama-server-coding.sh" ]]; then
    chmod +x "$TARGET/templates/runtimes-sizing/llama-server-coding.sh"
  fi
  echo "Done. Installed Local LLM workflow kit into $TARGET (0 symlinks)."
else
  echo "Dry-run complete. No files were written."
fi
