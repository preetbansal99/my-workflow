#!/usr/bin/env bash
set -euo pipefail

# bootstrap-finetune.sh — Install modular LLM Fine-Tuning workflow kit into any target project (zero symlinks).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TARGET=""
ADD_SFT=0
ADD_RL=0
ADD_MLX=0
ADD_CLOUD=0
ADD_PROD=0
ADD_BRIDGES=0
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: bootstrap-finetune.sh <target-project-dir> [options]

Always installs core/ (AGENTS.llm-finetuning.md, 5 rules, 3 gate scripts, core skills, MCP template).

Options:
  --sft       Install data-sft/ overlay (Axolotl, Unsloth + TRL, LLaMA-Factory, PEFT, Curator)
  --rl        Install rl-alignment/ overlay (Dr. GRPO/DAPO, verl, prime-verifiers, SimPO, OpenRLHF)
  --mlx       Install apple-mlx/ overlay (Apple Silicon mlx-lm / mlx-lm-lora)
  --cloud     Install cloud-gpu/ overlay (SkyPilot Spot, Modal, RunPod, hf jobs, FSDP2, DeepSpeed)
  --prod      Install eval-quant-serve/ overlay (Promptfoo 4-Gate, DeepEval, lm-eval, GGUF, vLLM, SGLang, TRT-LLM)
  --bridges   Install bridges/ overlay (chatbot/, harness/, backend/ bridges + Langfuse/Phoenix/OTel)
  --all       Install all 6 optional overlays
  --dry-run   Print planned copies without writing files
  -h, --help  Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --sft) ADD_SFT=1; shift ;;
    --rl) ADD_RL=1; shift ;;
    --mlx) ADD_MLX=1; shift ;;
    --cloud) ADD_CLOUD=1; shift ;;
    --prod) ADD_PROD=1; shift ;;
    --bridges) ADD_BRIDGES=1; shift ;;
    --all)
      ADD_SFT=1; ADD_RL=1; ADD_MLX=1; ADD_CLOUD=1; ADD_PROD=1; ADD_BRIDGES=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*)
      echo "Unknown option: $1" >&2; usage; exit 2 ;;
    *)
      if [[ -n "$TARGET" ]]; then
        echo "Unexpected extra argument: $1" >&2; usage; exit 2
      fi
      TARGET="$1"; shift ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  echo "ERROR: <target-project-dir> is required." >&2
  usage
  exit 2
fi

run_copy_dir() {
  local src="$1"
  local dst="$2"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[DRY-RUN] rsync -aL $src/ -> $dst/"
  else
    mkdir -p "$dst"
    rsync -aL --exclude='.DS_Store' "$src/" "$dst/"
  fi
}

run_copy_file() {
  local src="$1"
  local dst="$2"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[DRY-RUN] cp -RL $src -> $dst"
  else
    mkdir -p "$(dirname "$dst")"
    cp -RL "$src" "$dst"
  fi
}

AGENTS_DIR="$TARGET/.agents"
echo "Target workspace: $TARGET (dry-run=$DRY_RUN)"

# 1. Core installation (always included)
run_copy_file "$SCRIPT_DIR/core/AGENTS.llm-finetuning.md" "$AGENTS_DIR/AGENTS.llm-finetuning.md"
run_copy_dir "$SCRIPT_DIR/core/rules" "$AGENTS_DIR/rules/llm-finetuning"
run_copy_dir "$SCRIPT_DIR/core/skills" "$AGENTS_DIR/skills"
run_copy_dir "$SCRIPT_DIR/core/scripts" "$AGENTS_DIR/scripts"
run_copy_dir "$SCRIPT_DIR/core/templates" "$AGENTS_DIR/templates/llm-finetuning"

if [[ ! -f "$TARGET/PROJECT_BRAIN.md" ]]; then
  run_copy_file "$SCRIPT_DIR/PROJECT_BRAIN.llm-finetuning.template.md" "$TARGET/PROJECT_BRAIN.md"
else
  echo "Preserving existing $TARGET/PROJECT_BRAIN.md"
fi

# 2. Optional overlays
install_overlay() {
  local name="$1"
  local enabled="$2"
  [[ "$enabled" -eq 1 ]] || return 0
  echo "Installing overlay: $name"
  if [[ -d "$SCRIPT_DIR/$name/skills" ]]; then
    run_copy_dir "$SCRIPT_DIR/$name/skills" "$AGENTS_DIR/skills"
  fi
  if [[ -d "$SCRIPT_DIR/$name/templates" ]]; then
    run_copy_dir "$SCRIPT_DIR/$name/templates" "$AGENTS_DIR/templates/llm-finetuning/$name"
  fi
  for doc in "$SCRIPT_DIR/$name"/BRIDGE_*.md; do
    if [[ -f "$doc" ]]; then
      run_copy_file "$doc" "$AGENTS_DIR/bridges/$(basename "$doc")"
    fi
  done
}

install_overlay "data-sft" "$ADD_SFT"
install_overlay "rl-alignment" "$ADD_RL"
install_overlay "apple-mlx" "$ADD_MLX"
install_overlay "cloud-gpu" "$ADD_CLOUD"
install_overlay "eval-quant-serve" "$ADD_PROD"
install_overlay "bridges" "$ADD_BRIDGES"

if [[ "$DRY_RUN" -eq 0 ]]; then
  chmod +x "$AGENTS_DIR/scripts/"*.sh "$AGENTS_DIR/scripts/"*.py 2>/dev/null || true
  if [[ -d "$AGENTS_DIR/templates/llm-finetuning/eval-quant-serve" ]]; then
    chmod +x "$AGENTS_DIR/templates/llm-finetuning/eval-quant-serve/"*.sh 2>/dev/null || true
  fi
  echo "Done. Installed LLM Fine-Tuning workflow kit into $AGENTS_DIR (0 symlinks)."
else
  echo "Dry-run complete. No files were written."
fi
