#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TARGET=""
STACK=""
MACOS_BRIDGE=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage:
  ./bootstrap-linux-project.sh --target /path/to/project --stack <gtk4|qt6|rust-native|tauri|electron> [--macos-bridge] [--dry-run]

Options:
  --target <dir>     Target project root directory (required)
  --stack <name>     UI stack overlay: gtk4 | qt6 | rust-native | tauri | electron (required)
  --macos-bridge     Also install macOS cross-build instructions and .github/workflows/linux-release.yml
  --dry-run          Print planned actions without writing or modifying any files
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
    --macos-bridge)
      MACOS_BRIDGE=true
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
  gtk4|qt6|rust-native|tauri|electron) ;;
  *)
    echo "Error: Invalid --stack '$STACK'. Must be one of: gtk4, qt6, rust-native, tauri, electron." >&2
    exit 1
    ;;
esac

CORE_DIR="$SCRIPT_DIR/core"
STACK_DIR="$SCRIPT_DIR/$STACK"
BRIDGE_DIR="$SCRIPT_DIR/macos-bridge"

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

echo "=== Linux Workflow Bootstrap ==="
echo "Kit Root : $SCRIPT_DIR"
echo "Target   : $TARGET"
echo "Stack    : $STACK"
echo "macOS Br : $MACOS_BRIDGE"
echo "Dry Run  : $DRY_RUN"
echo ""

# 1. Create base .agents layout
run_cmd mkdir -p "$TARGET/.agents/rules" "$TARGET/.agents/agents" "$TARGET/.agents/skills" "$TARGET/.agents/specs"

# 2. Physically copy core rules, specs, agents, and skills
copy_dir_contents "$CORE_DIR/rules" "$TARGET/.agents/rules"
copy_dir_contents "$CORE_DIR/specs" "$TARGET/.agents/specs"
copy_dir_contents "$CORE_DIR/agents" "$TARGET/.agents/agents"
copy_dir_contents "$CORE_DIR/skills" "$TARGET/.agents/skills"

# 3. Physically copy stack overlay skills & agents
copy_dir_contents "$STACK_DIR/skills" "$TARGET/.agents/skills"
copy_dir_contents "$STACK_DIR/agents" "$TARGET/.agents/agents"

# 4. Assemble .agents/AGENTS.md
AGENTS_OUT="$TARGET/.agents/AGENTS.md"
AGENTS_SOURCES=("$CORE_DIR/AGENTS.md" "$STACK_DIR/AGENTS.$STACK.md")
if [[ -f "$STACK_DIR/AGENTS.tauri-agent-tools.md" ]]; then
  AGENTS_SOURCES+=("$STACK_DIR/AGENTS.tauri-agent-tools.md")
fi
if [[ "$MACOS_BRIDGE" == true && -f "$BRIDGE_DIR/AGENTS.macos-bridge.md" ]]; then
  AGENTS_SOURCES+=("$BRIDGE_DIR/AGENTS.macos-bridge.md")
fi

if [[ "$DRY_RUN" == true ]]; then
  echo "[DRY-RUN] Concatenate into $AGENTS_OUT:"
  for f in "${AGENTS_SOURCES[@]}"; do
    echo "          + $f"
  done
else
  : > "$AGENTS_OUT"
  for f in "${AGENTS_SOURCES[@]}"; do
    cat "$f" >> "$AGENTS_OUT"
    printf '\n' >> "$AGENTS_OUT"
  done
  echo "[WRITE] Merged AGENTS.md -> $AGENTS_OUT"
fi

# 5. Merge MCP config -> .agents/mcp.json
MCP_OUT="$TARGET/.agents/mcp.json"
CORE_MCP="$CORE_DIR/mcp.linux-core.json"
STACK_MCP="$STACK_DIR/mcp.$STACK.json"

if [[ "$DRY_RUN" == true ]]; then
  echo "[DRY-RUN] Merge JSON configs ($CORE_MCP + $STACK_MCP) -> $MCP_OUT"
else
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$CORE_MCP" "$STACK_MCP" "$MCP_OUT" <<'PYEOF'
import json, sys

core_path, stack_path, out_path = sys.argv[1], sys.argv[2], sys.argv[3]
with open(core_path, "r", encoding="utf-8") as f:
    merged = json.load(f)
with open(stack_path, "r", encoding="utf-8") as f:
    stack_data = json.load(f)

merged_servers = merged.setdefault("mcpServers", {})
merged_servers.update(stack_data.get("mcpServers", {}))
for k, v in stack_data.items():
    if k != "mcpServers":
        merged[k] = v

with open(out_path, "w", encoding="utf-8") as f:
    json.dump(merged, f, indent=2)
    f.write("\n")
PYEOF
    echo "[WRITE] Merged MCP config -> $MCP_OUT"
  else
    cp "$STACK_MCP" "$MCP_OUT"
    echo "[WARN] python3 not found; copied $STACK_MCP to $MCP_OUT (merge $CORE_MCP manually if needed)"
  fi
fi

# 6. Seed starter PROJECT_BRAIN.md and docs/specs/* without overwriting existing files
seed_if_missing "$CORE_DIR/PROJECT_BRAIN.template.md" "$TARGET/PROJECT_BRAIN.md"
seed_if_missing "$CORE_DIR/specs/SoT-ARCH.template.md" "$TARGET/docs/specs/SoT-ARCH.md"
seed_if_missing "$CORE_DIR/specs/UI-SPEC.template.md" "$TARGET/docs/specs/UI-SPEC.md"
seed_if_missing "$CORE_DIR/specs/IMPLEMENTATION-PLAN.template.md" "$TARGET/docs/specs/IMPLEMENTATION-PLAN.md"
seed_if_missing "$CORE_DIR/specs/TESTING.template.md" "$TARGET/docs/specs/TESTING.md"

# 7. Optional macOS cross-build release workflow
if [[ "$MACOS_BRIDGE" == true ]]; then
  seed_if_missing "$BRIDGE_DIR/workflows/linux-release.yml" "$TARGET/.github/workflows/linux-release.yml"
fi

echo ""
echo "Done."
