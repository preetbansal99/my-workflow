#!/usr/bin/env bash
set -euo pipefail

# Bootstrap a Windows desktop project with windows/core/ + selected stack overlay (+ optional macos-bridge).
# Zero symlinks — all files are physical copies.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TARGET=""
STACK=""
MACOS_BRIDGE=0
DRY_RUN=0

usage() {
  cat <<EOF
Usage: $(basename "$0") --target /path/to/project --stack tauri|winui3|avalonia|electron [--macos-bridge] [--dry-run]

Options:
  --target <dir>     Target project directory (required)
  --stack <name>     Desktop stack: tauri | winui3 | avalonia | electron (required)
  --macos-bridge     Include macos-bridge cross-build rules and GitHub Actions workflow
  --dry-run          Print planned operations without modifying disk
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      [[ $# -ge 2 ]] || { echo "Error: --target requires a value" >&2; exit 1; }
      TARGET="$2"
      shift 2
      ;;
    --stack)
      [[ $# -ge 2 ]] || { echo "Error: --stack requires a value" >&2; exit 1; }
      STACK="$2"
      shift 2
      ;;
    --macos-bridge)
      MACOS_BRIDGE=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument '$1'" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$TARGET" || -z "$STACK" ]]; then
  usage >&2
  exit 1
fi

case "$STACK" in
  tauri|winui3|avalonia|electron) ;;
  *)
    echo "Error: invalid --stack '$STACK'. Expected: tauri | winui3 | avalonia | electron" >&2
    exit 1
    ;;
esac

CORE_DIR="$SCRIPT_DIR/core"
STACK_DIR="$SCRIPT_DIR/$STACK"
BRIDGE_DIR="$SCRIPT_DIR/macos-bridge"

count_dirs() {
  local d="$1"
  if [[ -d "$d" ]]; then
    find "$d" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' '
  else
    echo "0"
  fi
}

count_files() {
  local d="$1"
  if [[ -d "$d" ]]; then
    find "$d" -mindepth 1 -maxdepth 1 -type f | wc -l | tr -d ' '
  else
    echo "0"
  fi
}

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[DRY-RUN] Target project: $TARGET"
  echo "[DRY-RUN] Selected stack: $STACK (macos-bridge=$MACOS_BRIDGE)"
  echo "[DRY-RUN] Would create: $TARGET/.agents/{rules,agents,skills} and $TARGET/docs/specs/"
  echo "[DRY-RUN] Would copy physically (cp -R):"
  echo "  - $CORE_DIR/rules/ ($(count_files "$CORE_DIR/rules") rules) -> $TARGET/.agents/rules/"
  echo "  - $CORE_DIR/agents/ ($(count_files "$CORE_DIR/agents") agents) -> $TARGET/.agents/agents/"
  echo "  - $CORE_DIR/skills/ ($(count_dirs "$CORE_DIR/skills") skills) -> $TARGET/.agents/skills/"
  echo "  - $STACK_DIR/skills/ ($(count_dirs "$STACK_DIR/skills") skills) -> $TARGET/.agents/skills/"
  if [[ -d "$STACK_DIR/agents" ]]; then
    echo "  - $STACK_DIR/agents/ ($(count_files "$STACK_DIR/agents") agents) -> $TARGET/.agents/agents/"
  fi
  echo "[DRY-RUN] Would concatenate AGENTS.md:"
  echo "  - $CORE_DIR/AGENTS.md + $STACK_DIR/AGENTS.$STACK.md$( [[ "$MACOS_BRIDGE" -eq 1 ]] && echo " + $BRIDGE_DIR/AGENTS.macos-bridge.md" ) -> $TARGET/.agents/AGENTS.md"
  echo "[DRY-RUN] Would merge MCP config:"
  echo "  - $CORE_DIR/mcp.windows-core.json + $STACK_DIR/mcp.$STACK.json -> $TARGET/.agents/mcp.json"
  echo "[DRY-RUN] Would initialize specs (non-destructive if present):"
  for tpl in SoT-ARCH UI-SPEC IMPLEMENTATION-PLAN TESTING; do
    echo "  - $CORE_DIR/specs/$tpl.template.md -> $TARGET/docs/specs/$tpl.md"
  done
  if [[ ! -f "$TARGET/PROJECT_BRAIN.md" ]]; then
    echo "  - $CORE_DIR/PROJECT_BRAIN.template.md -> $TARGET/PROJECT_BRAIN.md"
  fi
  if [[ "$MACOS_BRIDGE" -eq 1 ]]; then
    echo "  - $BRIDGE_DIR/workflows/windows-release.yml -> $TARGET/.github/workflows/windows-release.yml"
  fi
  echo "[DRY-RUN] Complete. No files were written."
  exit 0
fi

mkdir -p "$TARGET/.agents/rules" "$TARGET/.agents/agents" "$TARGET/.agents/skills" "$TARGET/docs/specs"

# 1. Copy core rules, agents, skills physically
cp -R "$CORE_DIR/rules/." "$TARGET/.agents/rules/"
if [[ -d "$CORE_DIR/agents" ]] && [[ "$(count_files "$CORE_DIR/agents")" -gt 0 ]]; then
  cp -R "$CORE_DIR/agents/." "$TARGET/.agents/agents/"
fi
cp -R "$CORE_DIR/skills/." "$TARGET/.agents/skills/"

# 2. Copy stack overlay skills & agents physically
if [[ -d "$STACK_DIR/skills" ]]; then
  cp -R "$STACK_DIR/skills/." "$TARGET/.agents/skills/"
fi
if [[ -d "$STACK_DIR/agents" ]] && [[ "$(count_files "$STACK_DIR/agents")" -gt 0 ]]; then
  cp -R "$STACK_DIR/agents/." "$TARGET/.agents/agents/"
fi

# 3. Concatenate AGENTS.md
{
  cat "$CORE_DIR/AGENTS.md"
  echo ""
  echo "---"
  echo ""
  cat "$STACK_DIR/AGENTS.$STACK.md"
  if [[ "$MACOS_BRIDGE" -eq 1 ]]; then
    echo ""
    echo "---"
    echo ""
    cat "$BRIDGE_DIR/AGENTS.macos-bridge.md"
  fi
} > "$TARGET/.agents/AGENTS.md"

# 4. Merge mcp.json cleanly
python3 - "$CORE_DIR/mcp.windows-core.json" "$STACK_DIR/mcp.$STACK.json" "$TARGET/.agents/mcp.json" <<'PY'
import json, os, sys

core_p, stack_p, out_p = sys.argv[1:4]
merged = {"mcpServers": {}}
if os.path.isfile(out_p):
    try:
        with open(out_p) as f:
            d = json.load(f)
        if isinstance(d, dict) and isinstance(d.get("mcpServers"), dict):
            merged["mcpServers"].update(d["mcpServers"])
    except Exception:
        pass

for src in (core_p, stack_p):
    if os.path.isfile(src):
        with open(src) as f:
            d = json.load(f)
        if isinstance(d.get("mcpServers"), dict):
            merged["mcpServers"].update(d["mcpServers"])

with open(out_p, "w") as f:
    json.dump(merged, f, indent=2)
    f.write("\n")
PY

# 5. Initialize starter specs & PROJECT_BRAIN.md without overwriting existing user files
for tpl in SoT-ARCH UI-SPEC IMPLEMENTATION-PLAN TESTING; do
  if [[ ! -f "$TARGET/docs/specs/$tpl.md" ]]; then
    cp "$CORE_DIR/specs/$tpl.template.md" "$TARGET/docs/specs/$tpl.md"
  fi
done

if [[ ! -f "$TARGET/PROJECT_BRAIN.md" ]]; then
  cp "$CORE_DIR/PROJECT_BRAIN.template.md" "$TARGET/PROJECT_BRAIN.md"
fi

if [[ "$MACOS_BRIDGE" -eq 1 ]]; then
  mkdir -p "$TARGET/.github/workflows"
  if [[ ! -f "$TARGET/.github/workflows/windows-release.yml" ]]; then
    cp "$BRIDGE_DIR/workflows/windows-release.yml" "$TARGET/.github/workflows/windows-release.yml"
  fi
fi

echo "Bootstrapped Windows ($STACK) workflow in $TARGET"
echo "  Rules:  $(count_files "$TARGET/.agents/rules")"
echo "  Agents: $(count_files "$TARGET/.agents/agents")"
echo "  Skills: $(count_dirs "$TARGET/.agents/skills")"
echo "  MCP:    $TARGET/.agents/mcp.json"
