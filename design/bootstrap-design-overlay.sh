#!/usr/bin/env bash
set -euo pipefail

# Physically install the Design & Anti-Slop overlay into any project's .agents/ (zero symlinks).
# Usage: ./bootstrap-design-overlay.sh --target /path/to/project [--mode app|landing|all] [--with-21st] [--dry-run]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

TARGET=""
MODE="all"
WITH_21ST=0
DRY_RUN=0

usage() {
  cat <<EOF
Usage: $(basename "$0") --target /path/to/project [--mode app|landing|all] [--with-21st] [--dry-run]

Options:
  --target <dir>          Target project directory (required)
  --mode <app|landing|all>
                          app     = astryx-guide, unslop, hairline-create, hairline-adopt
                          landing = hallmark, unslop, hairline-create, hairline-adopt
                          all     = all 5 design skills (default)
  --with-21st             Merge mcp/mcp.21st.template.json into <target>/.agents/mcp.json
  --dry-run               Print planned operations without modifying disk
  -h, --help              Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      [[ $# -ge 2 ]] || { echo "Error: --target requires a value" >&2; exit 1; }
      TARGET="$2"
      shift 2
      ;;
    --mode)
      [[ $# -ge 2 ]] || { echo "Error: --mode requires a value" >&2; exit 1; }
      MODE="$2"
      shift 2
      ;;
    --with-21st)
      WITH_21ST=1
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

if [[ -z "$TARGET" ]]; then
  usage >&2
  exit 1
fi

case "$MODE" in
  app)
    SKILLS=("astryx-guide" "unslop" "hairline-create" "hairline-adopt")
    ;;
  landing)
    SKILLS=("hallmark" "unslop" "hairline-create" "hairline-adopt")
    ;;
  all)
    SKILLS=("astryx-guide" "hallmark" "unslop" "hairline-create" "hairline-adopt")
    ;;
  *)
    echo "Error: invalid --mode '$MODE'. Expected: app | landing | all" >&2
    exit 1
    ;;
esac

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[DRY-RUN] Target project: $TARGET"
  echo "[DRY-RUN] Mode: $MODE (with-21st=$WITH_21ST)"
  echo "[DRY-RUN] Would ensure directories: $TARGET/.agents/{skills,rules}"
  echo "[DRY-RUN] Would copy physically (cp -R, zero symlinks):"
  for s in "${SKILLS[@]}"; do
    echo "  - $SCRIPT_DIR/skills/$s -> $TARGET/.agents/skills/$s"
  done
  echo "  - $SCRIPT_DIR/rules/design-quality-gates.md -> $TARGET/.agents/rules/design-quality-gates.md"
  echo "[DRY-RUN] Would upsert idempotent block (<!-- BEGIN DESIGN OVERLAY --> .. <!-- END DESIGN OVERLAY -->) into:"
  echo "  - $TARGET/.agents/AGENTS.md (from $SCRIPT_DIR/AGENTS.design.md)"
  if [[ "$WITH_21ST" -eq 1 ]]; then
    echo "[DRY-RUN] Would merge MCP config:"
    echo "  - $SCRIPT_DIR/mcp/mcp.21st.template.json -> $TARGET/.agents/mcp.json"
  fi
  echo "[DRY-RUN] Complete. No files were written."
  exit 0
fi

mkdir -p "$TARGET/.agents/skills" "$TARGET/.agents/rules"

for s in "${SKILLS[@]}"; do
  rm -rf "$TARGET/.agents/skills/$s"
  cp -R "$SCRIPT_DIR/skills/$s" "$TARGET/.agents/skills/$s"
done

cp "$SCRIPT_DIR/rules/design-quality-gates.md" "$TARGET/.agents/rules/design-quality-gates.md"

# Idempotent upsert of AGENTS.design.md between marker comments
python3 - "$SCRIPT_DIR/AGENTS.design.md" "$TARGET/.agents/AGENTS.md" <<'PY'
import os, re, sys

src_path, dst_path = sys.argv[1], sys.argv[2]
with open(src_path, "r") as f:
    body = f.read().rstrip()

begin = "<!-- BEGIN DESIGN OVERLAY -->"
end = "<!-- END DESIGN OVERLAY -->"
block = f"{begin}\n{body}\n{end}\n"

if os.path.isfile(dst_path):
    with open(dst_path, "r") as f:
        existing = f.read()
    pattern = re.compile(re.escape(begin) + r".*?" + re.escape(end) + r"\n?", re.S)
    if pattern.search(existing):
        updated = pattern.sub(block, existing, count=1)
    else:
        sep = "" if (not existing or existing.endswith("\n\n")) else ("\n" if existing.endswith("\n") else "\n\n")
        updated = existing + sep + block
else:
    updated = block

with open(dst_path, "w") as f:
    f.write(updated)
PY

if [[ "$WITH_21ST" -eq 1 ]]; then
  python3 - "$SCRIPT_DIR/mcp/mcp.21st.template.json" "$TARGET/.agents/mcp.json" <<'PY'
import json, os, sys

src_p, out_p = sys.argv[1], sys.argv[2]
merged = {"mcpServers": {}}
if os.path.isfile(out_p):
    try:
        with open(out_p, "r") as f:
            existing = json.load(f)
        if isinstance(existing, dict):
            merged.update(existing)
            if not isinstance(merged.get("mcpServers"), dict):
                merged["mcpServers"] = {}
    except Exception:
        pass

with open(src_p, "r") as f:
    tpl = json.load(f)
if isinstance(tpl.get("mcpServers"), dict):
    merged["mcpServers"].update(tpl["mcpServers"])

with open(out_p, "w") as f:
    json.dump(merged, f, indent=2)
    f.write("\n")
PY
fi

echo "Installed Design & Anti-Slop overlay ($MODE) into $TARGET/.agents/"
echo "  Skills: ${SKILLS[*]}"
echo "  Rules:  $TARGET/.agents/rules/design-quality-gates.md"
echo "  AGENTS: $TARGET/.agents/AGENTS.md (updated between DESIGN OVERLAY markers)"
if [[ "$WITH_21ST" -eq 1 ]]; then
  echo "  MCP:    $TARGET/.agents/mcp.json"
fi
