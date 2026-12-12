#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TARGET=""
SLUG=""
DISPLAY_NAME=""
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage:
  ./scaffold-plugin.sh <target-project-dir> [--slug <kebab-slug>] [--display-name "<Title>"] [--dry-run]

Options:
  --slug <slug>           Lowercase kebab-case plugin slug (defaults to sanitized directory basename)
  --display-name <title>  Human-friendly plugin display name
  --dry-run               Print planned operations without modifying the target directory
  -h, --help              Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --slug)
      SLUG="${2:-}"
      shift 2
      ;;
    --display-name)
      DISPLAY_NAME="${2:-}"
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
    -*)
      echo "Error: Unknown option '$1'" >&2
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

if [[ -z "$SLUG" ]]; then
  raw_base="$(basename "$TARGET")"
  SLUG="$(printf '%s' "$raw_base" | tr '[:upper:]_' '[:lower:]-' | sed -E 's/[^a-z0-9-]+/-/g; s/^-+|-+$//g')"
  [[ -z "$SLUG" ]] && SLUG="universal-plugin"
fi

if [[ -z "$DISPLAY_NAME" ]]; then
  DISPLAY_NAME="$(printf '%s' "$SLUG" | awk -F'-' '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2)}1' OFS=' ')"
fi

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

echo "=== Universal Plugin Repo Scaffold ==="
echo "Kit Root     : $SCRIPT_DIR"
echo "Target       : $TARGET"
echo "Slug         : $SLUG"
echo "Display Name : $DISPLAY_NAME"
echo "Dry Run      : $DRY_RUN"
echo ""

# 1. Copy workflow rules, references, skills, and agents physically (zero symlinks)
run_cmd mkdir -p "$TARGET/.agents/rules" "$TARGET/.agents/references" "$TARGET/.agents/skills" "$TARGET/.agents/agents" "$TARGET/manifests" "$TARGET/.github/workflows"

copy_dir_contents "$SCRIPT_DIR/core/rules" "$TARGET/.agents/rules"
copy_dir_contents "$SCRIPT_DIR/core/skills" "$TARGET/.agents/skills"
copy_dir_contents "$SCRIPT_DIR/mcp-and-chat/skills" "$TARGET/.agents/skills"
copy_dir_contents "$SCRIPT_DIR/hermes-openclaw/skills" "$TARGET/.agents/skills"
copy_dir_contents "$SCRIPT_DIR/validation-ci/skills" "$TARGET/.agents/skills"
copy_dir_contents "$SCRIPT_DIR/validation-ci/agents" "$TARGET/.agents/agents"

for spec in \
  "$SCRIPT_DIR/manifests/MANIFEST_COMPATIBILITY_SPEC.md" \
  "$SCRIPT_DIR/mcp-and-chat/MCP_AND_CHAT_MODES_SPEC.md" \
  "$SCRIPT_DIR/hermes-openclaw/HERMES_AND_OPENCLAW_SPEC.md" \
  "$SCRIPT_DIR/validation-ci/VALIDATION_SECURITY_CI_SPEC.md"; do
  run_cmd cp "$spec" "$TARGET/.agents/references/"
done

seed_if_missing "$SCRIPT_DIR/core/AGENTS.plugin-builder.md" "$TARGET/.agents/AGENTS.md"
seed_if_missing "$SCRIPT_DIR/PROJECT_BRAIN.plugin.template.md" "$TARGET/PROJECT_BRAIN.md"
seed_if_missing "$SCRIPT_DIR/manifests/generate-manifests.mjs" "$TARGET/manifests/generate-manifests.mjs"
seed_if_missing "$SCRIPT_DIR/validation-ci/ci-validate-and-publish.yml" "$TARGET/.github/workflows/ci-validate-and-publish.yml"

# 2. Seed starter plugin.source.json and portable SKILL.md without overwriting existing user files
if [[ -e "$TARGET/plugin.source.json" ]]; then
  echo "[KEEP] Existing file preserved: $TARGET/plugin.source.json"
elif [[ "$DRY_RUN" == true ]]; then
  echo "[DRY-RUN] Generate $TARGET/plugin.source.json for slug '$SLUG'"
else
  sed "s/example-universal-plugin/$SLUG/g; s/Example Universal Plugin/$DISPLAY_NAME/g" \
    "$SCRIPT_DIR/manifests/plugin.source.template.json" > "$TARGET/plugin.source.json"
  echo "[WRITE] Created $TARGET/plugin.source.json"
fi

STARTER_SKILL="$TARGET/skills/$SLUG/SKILL.md"
if [[ -e "$STARTER_SKILL" ]]; then
  echo "[KEEP] Existing file preserved: $STARTER_SKILL"
elif [[ "$DRY_RUN" == true ]]; then
  echo "[DRY-RUN] Write starter portable skill -> $STARTER_SKILL"
else
  mkdir -p "$TARGET/skills/$SLUG"
  cat > "$STARTER_SKILL" <<EOF
---
name: $SLUG
description: "Use when the user asks to run or interact with $DISPLAY_NAME tasks."
---

# $DISPLAY_NAME

## Workflow
1. Read task inputs and verify required configuration or environment variables are present.
2. Execute requested operations via the bundled CLI script or MCP tools cleanly.
3. Return structured, concise results and actionable next steps on failure.
EOF
  echo "[WRITE] Created $STARTER_SKILL"
fi

# 3. Generate target manifests immediately if Node.js is available
if [[ "$DRY_RUN" == true ]]; then
  echo "[DRY-RUN] node \"$TARGET/manifests/generate-manifests.mjs\" --source \"$TARGET/plugin.source.json\" --out \"$TARGET\""
else
  if command -v node >/dev/null 2>&1; then
    node "$TARGET/manifests/generate-manifests.mjs" --source "$TARGET/plugin.source.json" --out "$TARGET"
  else
    echo "[WARN] node not found; run 'node manifests/generate-manifests.mjs' once Node.js 22+ is available."
  fi
fi

echo ""
echo "Done."
