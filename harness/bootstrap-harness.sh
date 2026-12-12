#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TARGET=""
USE_CODING=false
USE_GATEWAY=false
USE_MEMORY=false
USE_DOMAINS=false
USE_SANDBOX=false
USE_EVALS=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage:
  ./bootstrap-harness.sh <target-project-dir> [--all | --coding --gateway --memory --domains --sandbox --evals] [--dry-run]

Overlays:
  --coding     Coding Engine (fork matrix, worktrees, superpowers/TDD skills)
  --gateway    Personal Gateway (24/7 daemon, HEARTBEAT, CRON_JOBS, HAND.toml, gateway-daemon-builder)
  --memory     Memory & Dynamic Tool Finder (14 context engineering, find-skills, mcp-discover, harness-evolve skills)
  --domains    Domain Packs (isolated subagent router + Marketing, SEO, Sales, Research, Browser skills)
  --sandbox    Sandbox & UI Control Plane (OWASP/LLM security, mcp-sentinel, Restate durability, MCP template)
  --evals      Evals & Self-Improvement (Promptfoo, skill-eval, GEPA optimizer, agent-evaluation, program.harness.md)
  --all        Enable all overlays above
  --dry-run    Print planned operations without modifying the target directory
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
      USE_CODING=true
      USE_GATEWAY=true
      USE_MEMORY=true
      USE_DOMAINS=true
      USE_SANDBOX=true
      USE_EVALS=true
      shift
      ;;
    --coding) USE_CODING=true; shift ;;
    --gateway) USE_GATEWAY=true; shift ;;
    --memory) USE_MEMORY=true; shift ;;
    --domains) USE_DOMAINS=true; shift ;;
    --sandbox) USE_SANDBOX=true; shift ;;
    --evals) USE_EVALS=true; shift ;;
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
      [[ -e "$item" ]] || continue
      if [[ "$DRY_RUN" == true ]]; then
        echo "[DRY-RUN] cp -R \"$item\" \"$dst_dir/\""
      else
        cp -R "$item" "$dst_dir/"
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
    run_cmd cp "$src_file" "$dst_file"
  fi
}

copy_overlay_specs() {
  local overlay_dir="$1"
  local f
  for f in "$overlay_dir"/*_SPEC.md; do
    [[ -e "$f" ]] || continue
    run_cmd cp "$f" "$TARGET/.agents/references/"
  done
}

echo "=== Harness Engineering Bootstrap ==="
echo "Kit Root : $SCRIPT_DIR"
echo "Target   : $TARGET"
echo "Overlays : coding=$USE_CODING gateway=$USE_GATEWAY memory=$USE_MEMORY domains=$USE_DOMAINS sandbox=$USE_SANDBOX evals=$USE_EVALS"
echo "Dry Run  : $DRY_RUN"
echo ""

# 1. Core structure & physical copies
run_cmd mkdir -p "$TARGET/.agents/rules" "$TARGET/.agents/references" "$TARGET/.agents/skills" "$TARGET/.harness"
copy_dir_contents "$CORE_DIR/rules" "$TARGET/.agents/rules"
copy_dir_contents "$CORE_DIR/references" "$TARGET/.agents/references"
copy_dir_contents "$CORE_DIR/skills" "$TARGET/.agents/skills"

# Scaffold AGENTS.md, PROJECT_BRAIN.md, .harness/checkpoints.yml
seed_if_missing "$CORE_DIR/AGENTS.harness.md" "$TARGET/.agents/AGENTS.md"
seed_if_missing "$SCRIPT_DIR/PROJECT_BRAIN.harness.template.md" "$TARGET/PROJECT_BRAIN.md"
seed_if_missing "$CORE_DIR/checkpoints.template.yml" "$TARGET/.harness/checkpoints.yml"

# 2. Optional overlays
if [[ "$USE_CODING" == true ]]; then
  copy_dir_contents "$SCRIPT_DIR/coding-engine/skills" "$TARGET/.agents/skills"
  copy_overlay_specs "$SCRIPT_DIR/coding-engine"
fi

if [[ "$USE_GATEWAY" == true ]]; then
  copy_dir_contents "$SCRIPT_DIR/personal-gateway/skills" "$TARGET/.agents/skills"
  copy_overlay_specs "$SCRIPT_DIR/personal-gateway"
  seed_if_missing "$SCRIPT_DIR/personal-gateway/HEARTBEAT.template.md" "$TARGET/.harness/HEARTBEAT.md"
  seed_if_missing "$SCRIPT_DIR/personal-gateway/CRON_JOBS.template.yaml" "$TARGET/.harness/CRON_JOBS.yaml"
  seed_if_missing "$SCRIPT_DIR/personal-gateway/HAND.template.toml" "$TARGET/.harness/HAND.toml"
fi

if [[ "$USE_MEMORY" == true ]]; then
  copy_dir_contents "$SCRIPT_DIR/memory-tools/skills" "$TARGET/.agents/skills"
  copy_overlay_specs "$SCRIPT_DIR/memory-tools"
fi

if [[ "$USE_DOMAINS" == true ]]; then
  copy_dir_contents "$SCRIPT_DIR/domain-packs/skills" "$TARGET/.agents/skills"
  copy_overlay_specs "$SCRIPT_DIR/domain-packs"
fi

if [[ "$USE_SANDBOX" == true ]]; then
  copy_dir_contents "$SCRIPT_DIR/sandbox-ui/skills" "$TARGET/.agents/skills"
  copy_overlay_specs "$SCRIPT_DIR/sandbox-ui"
  seed_if_missing "$SCRIPT_DIR/sandbox-ui/mcp-servers.harness.template.json" "$TARGET/.agents/mcp-servers.template.json"
fi

if [[ "$USE_EVALS" == true ]]; then
  copy_dir_contents "$SCRIPT_DIR/evals-self-improve/skills" "$TARGET/.agents/skills"
  copy_overlay_specs "$SCRIPT_DIR/evals-self-improve"
  seed_if_missing "$SCRIPT_DIR/evals-self-improve/program.harness.template.md" "$TARGET/.harness/program.harness.md"
fi

echo ""
echo "Done."
