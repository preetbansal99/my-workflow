#!/usr/bin/env bash
set -euo pipefail

# Bootstrap a target Apple project with apple/core/ plus one or more device overlays.
# Usage: ./init-apple-project.sh <target_project_dir> ios [duo] [ipad] [macos] [watch] [carplay]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<EOF
Usage: $(basename "$0") <target_project_dir> <device> [device2 ...]
Supported devices: ios, ipad, macos, duo, watch, carplay

Examples:
  $(basename "$0") ~/Projects/MyApp ios
  $(basename "$0") ~/Projects/MyApp ios duo watch
EOF
}

if [[ $# -lt 2 ]]; then
  usage
  exit 1
fi

TARGET_DIR="$1"
shift

mkdir -p "$TARGET_DIR"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

# Validate requested devices before modifying target directory
DEVICES=()
for dev in "$@"; do
  case "$dev" in
    ios|ipad|macos|duo|watch|carplay)
      DEVICES+=("$dev")
      ;;
    *)
      echo "Error: unknown device '$dev'. Must be one of: ios ipad macos duo watch carplay" >&2
      exit 1
      ;;
  esac
done

echo "[1/4] Copying shared core into $TARGET_DIR..."
mkdir -p "$TARGET_DIR/.agents"
cp -R "$SCRIPT_DIR/core/.agents/." "$TARGET_DIR/.agents/"
cp "$SCRIPT_DIR/core/.antigravityignore" "$TARGET_DIR/.antigravityignore"

if [[ ! -f "$TARGET_DIR/PROJECT_BRAIN.md" ]]; then
  cp "$SCRIPT_DIR/core/PROJECT_BRAIN.template.md" "$TARGET_DIR/PROJECT_BRAIN.md"
else
  echo "  -> Preserving existing $TARGET_DIR/PROJECT_BRAIN.md"
fi

echo "[2/4] Overlaying device skills..."
for dev in "${DEVICES[@]}"; do
  dev_skills="$SCRIPT_DIR/$dev/skills"
  if [[ -d "$dev_skills" ]]; then
    echo "  -> Adding skills from $dev"
    cp -R "$dev_skills/." "$TARGET_DIR/.agents/skills/"
  fi
  if [[ "$dev" == "duo" && -d "$SCRIPT_DIR/duo/reference" ]]; then
    mkdir -p "$TARGET_DIR/.agents/reference/duo"
    cp -R "$SCRIPT_DIR/duo/reference/." "$TARGET_DIR/.agents/reference/duo/"
  fi
done

echo "[3/4] Merging device mcp.template.json files into $TARGET_DIR/.agents/mcp_config.json..."
python3 - "$TARGET_DIR/.agents/mcp_config.json" "$SCRIPT_DIR" "${DEVICES[@]}" <<'PY'
import json, os, sys

out_path = sys.argv[1]
script_dir = sys.argv[2]
devices = sys.argv[3:]

merged = {"mcpServers": {}}
if os.path.isfile(out_path):
    try:
        with open(out_path, "r") as f:
            existing = json.load(f)
        if isinstance(existing, dict):
            merged.update(existing)
            if not isinstance(merged.get("mcpServers"), dict):
                merged["mcpServers"] = {}
    except Exception:
        pass

for dev in devices:
    tpl = os.path.join(script_dir, dev, "mcp.template.json")
    if os.path.isfile(tpl):
        with open(tpl, "r") as f:
            data = json.load(f)
        servers = data.get("mcpServers", {})
        if isinstance(servers, dict):
            for name, cfg in servers.items():
                merged["mcpServers"][name] = cfg

with open(out_path, "w") as f:
    json.dump(merged, f, indent=2)
    f.write("\n")
PY

echo "[4/4] Done!"
echo "Bootstrapped Apple workflow in: $TARGET_DIR"
echo "Devices enabled: ${DEVICES[*]}"
echo "Active skills count: $(find "$TARGET_DIR/.agents/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
