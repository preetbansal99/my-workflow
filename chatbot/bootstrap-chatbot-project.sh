#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TARGET=""
STACK=""
ENABLE_OMNICHANNEL=false
ENABLE_VOICE=false
ENABLE_EVALS=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage:
  ./bootstrap-chatbot-project.sh --target /path/to/project --stack <ts-saas|python-enterprise> [--omnichannel] [--voice] [--evals] [--all] [--dry-run]

Options:
  --target <dir>     Target repository directory (required)
  --stack <name>     Primary backend/frontend stack: ts-saas | python-enterprise (required)
  --omnichannel      Add Web Widget / WhatsApp / Slack / Teams / Email / Chatwoot / CRM overlay
  --voice            Add LiveKit Agents + SIP / Pipecat / Twilio real-time voice overlay
  --evals            Add Promptfoo / DeepEval / Scenario / Garak / Langfuse + CI eval gate
  --all              Enable --omnichannel, --voice, and --evals
  --dry-run          Print planned operations without writing or modifying files
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET="${2:-}"
      shift 2
      ;;
    --stack)
      STACK="${2:-}"
      shift 2
      ;;
    --omnichannel)
      ENABLE_OMNICHANNEL=true
      shift
      ;;
    --voice)
      ENABLE_VOICE=true
      shift
      ;;
    --evals)
      ENABLE_EVALS=true
      shift
      ;;
    --all)
      ENABLE_OMNICHANNEL=true
      ENABLE_VOICE=true
      ENABLE_EVALS=true
      shift
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$TARGET" || -z "$STACK" ]]; then
  echo "Error: --target and --stack are required." >&2
  usage >&2
  exit 1
fi

case "$STACK" in
  ts-saas|python-enterprise) ;;
  *)
    echo "Error: Invalid --stack '$STACK'. Must be ts-saas or python-enterprise." >&2
    exit 1
    ;;
esac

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

echo "=== Enterprise Chatbot Workflow Bootstrap ==="
echo "Kit Root    : $SCRIPT_DIR"
echo "Target      : $TARGET"
echo "Stack       : $STACK"
echo "Omnichannel : $ENABLE_OMNICHANNEL"
echo "Voice       : $ENABLE_VOICE"
echo "Evals/Sec   : $ENABLE_EVALS"
echo "Dry Run     : $DRY_RUN"
echo ""

# 1. Base .agents layout (zero symlinks)
run_cmd mkdir -p "$TARGET/.agents/rules" "$TARGET/.agents/agents" "$TARGET/.agents/skills" "$TARGET/.agents/specs" "$TARGET/.agents/templates"

# 2. Physical copies of core
copy_dir_contents "$CORE_DIR/rules" "$TARGET/.agents/rules"
copy_dir_contents "$CORE_DIR/specs" "$TARGET/.agents/specs"
copy_dir_contents "$CORE_DIR/agents" "$TARGET/.agents/agents"
copy_dir_contents "$CORE_DIR/skills" "$TARGET/.agents/skills"
copy_dir_contents "$CORE_DIR/templates" "$TARGET/.agents/templates"

# 3. Physical copies of primary stack overlay
copy_dir_contents "$SCRIPT_DIR/$STACK/skills" "$TARGET/.agents/skills"
copy_dir_contents "$SCRIPT_DIR/$STACK/agents" "$TARGET/.agents/agents"
copy_dir_contents "$SCRIPT_DIR/$STACK/templates" "$TARGET/.agents/templates"

# 4. Selected feature overlays
AGENTS_SOURCES=("$CORE_DIR/AGENTS.md" "$SCRIPT_DIR/$STACK/AGENTS.$STACK.md")
MCP_SOURCES=()

if [[ "$ENABLE_OMNICHANNEL" == true ]]; then
  copy_dir_contents "$SCRIPT_DIR/omnichannel-handoff/skills" "$TARGET/.agents/skills"
  AGENTS_SOURCES+=("$SCRIPT_DIR/omnichannel-handoff/AGENTS.omnichannel.md")
  MCP_SOURCES+=("$SCRIPT_DIR/omnichannel-handoff/mcp.omnichannel.template.json")
fi

if [[ "$ENABLE_VOICE" == true ]]; then
  copy_dir_contents "$SCRIPT_DIR/voice/skills" "$TARGET/.agents/skills"
  AGENTS_SOURCES+=("$SCRIPT_DIR/voice/AGENTS.voice.md")
  MCP_SOURCES+=("$SCRIPT_DIR/voice/mcp.voice.template.json")
fi

if [[ "$ENABLE_EVALS" == true ]]; then
  copy_dir_contents "$SCRIPT_DIR/evals-security/skills" "$TARGET/.agents/skills"
  AGENTS_SOURCES+=("$SCRIPT_DIR/evals-security/AGENTS.evals-security.md")
  MCP_SOURCES+=("$SCRIPT_DIR/evals-security/mcp.observability.template.json")
fi

# 5. Merge AGENTS.md + seed CLAUDE.md -> @.agents/AGENTS.md
AGENTS_OUT="$TARGET/.agents/AGENTS.md"
if [[ "$DRY_RUN" == true ]]; then
  echo "[DRY-RUN] Concatenate into $AGENTS_OUT:"
  for f in "${AGENTS_SOURCES[@]}"; do
    echo "          + $f"
  done
  if [[ ! -e "$TARGET/CLAUDE.md" ]]; then
    echo "[DRY-RUN] Write $TARGET/CLAUDE.md -> @.agents/AGENTS.md"
  else
    echo "[KEEP] Existing CLAUDE.md preserved"
  fi
else
  : > "$AGENTS_OUT"
  for f in "${AGENTS_SOURCES[@]}"; do
    cat "$f" >> "$AGENTS_OUT"
    printf '\n' >> "$AGENTS_OUT"
  done
  echo "[WRITE] Merged AGENTS.md -> $AGENTS_OUT"
  if [[ ! -e "$TARGET/CLAUDE.md" ]]; then
    printf '@.agents/AGENTS.md\n' > "$TARGET/CLAUDE.md"
    echo "[WRITE] Created root CLAUDE.md -> @.agents/AGENTS.md"
  else
    echo "[KEEP] Existing CLAUDE.md preserved"
  fi
fi

# 6. Merge selected MCP templates -> .agents/mcp.template.json
MCP_OUT="$TARGET/.agents/mcp.template.json"
if [[ "$DRY_RUN" == true ]]; then
  echo "[DRY-RUN] Merge MCP templates (${#MCP_SOURCES[@]} files) -> $MCP_OUT"
  for m in "${MCP_SOURCES[@]+"${MCP_SOURCES[@]}"}"; do
    echo "          + $m"
  done
else
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$MCP_OUT" "${MCP_SOURCES[@]+"${MCP_SOURCES[@]}"}" <<'PYEOF'
import json, sys

out_path = sys.argv[1]
sources = sys.argv[2:]
merged = {"mcpServers": {}}
for src in sources:
    if not src:
        continue
    with open(src, "r", encoding="utf-8") as f:
        data = json.load(f)
    merged["mcpServers"].update(data.get("mcpServers", {}))
    for k, v in data.items():
        if k != "mcpServers":
            merged[k] = v

with open(out_path, "w", encoding="utf-8") as f:
    json.dump(merged, f, indent=2)
    f.write("\n")
PYEOF
    echo "[WRITE] Merged MCP template -> $MCP_OUT"
  else
    printf '{"mcpServers": {}}\n' > "$MCP_OUT"
    echo "[WARN] python3 not found; wrote empty $MCP_OUT"
  fi
fi

# 7. Seed docs/specs, PROJECT_BRAIN.md, docker-compose.infra.yml, and CI eval gate without overwriting
seed_if_missing "$CORE_DIR/PROJECT_BRAIN.template.md" "$TARGET/PROJECT_BRAIN.md"
seed_if_missing "$CORE_DIR/specs/SoT-ARCH.template.md" "$TARGET/docs/specs/SoT-ARCH.md"
seed_if_missing "$CORE_DIR/specs/KNOWLEDGE-INGESTION-SPEC.template.md" "$TARGET/docs/specs/KNOWLEDGE-INGESTION-SPEC.md"
seed_if_missing "$CORE_DIR/specs/TOOLS-AND-HITL-POLICY.template.md" "$TARGET/docs/specs/TOOLS-AND-HITL-POLICY.md"
seed_if_missing "$CORE_DIR/specs/EVALS-AND-SAFETY-GATE.template.md" "$TARGET/docs/specs/EVALS-AND-SAFETY-GATE.md"
seed_if_missing "$CORE_DIR/templates/docker-compose.infra.yml" "$TARGET/docker-compose.infra.yml"

if [[ "$ENABLE_EVALS" == true ]]; then
  seed_if_missing "$SCRIPT_DIR/evals-security/workflows/chatbot-eval-gate.yml" "$TARGET/.github/workflows/chatbot-eval-gate.yml"
fi

echo ""
echo "Done."
