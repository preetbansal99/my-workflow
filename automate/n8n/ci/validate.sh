#!/usr/bin/env bash
set -euo pipefail

# Validate n8n workflow JSON files for syntax, v3.0 node/helper bans,
# graph size cap (<= 10 nodes), and schema compliance via n8n-workflow-validator.

TARGET_DIR="${1:-workflows}"
MAX_NODES="${N8N_MAX_NODES:-10}"
RUN_VALIDATOR="${N8N_RUN_VALIDATOR:-1}"

if [[ ! -d "$TARGET_DIR" && ! -f "$TARGET_DIR" ]]; then
  echo "ERROR: target path not found: $TARGET_DIR" >&2
  exit 1
fi

mapfile_compat() {
  local dir="$1"
  if [[ -f "$dir" ]]; then
    printf '%s\n' "$dir"
  else
    find "$dir" -type f -name '*.json' | sort
  fi
}

FILES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && FILES+=("$line")
done < <(mapfile_compat "$TARGET_DIR")

if [[ ${#FILES[@]} -eq 0 ]]; then
  echo "No workflow JSON files found under $TARGET_DIR"
  exit 0
fi

FAILED=0

for wf in "${FILES[@]}"; do
  echo "Checking $wf ..."

  if ! python3 - "$wf" "$MAX_NODES" <<'PY'
import json
import re
import sys

path = sys.argv[1]
max_nodes = int(sys.argv[2])

with open(path, "r", encoding="utf-8") as fh:
    data = json.load(fh)

nodes = data.get("nodes")
if not isinstance(nodes, list):
    print(f"ERROR {path}: missing 'nodes' array", file=sys.stderr)
    sys.exit(1)

if len(nodes) > max_nodes:
    print(f"ERROR {path}: node count {len(nodes)} exceeds cap of {max_nodes}", file=sys.stderr)
    sys.exit(1)

banned_types = {
    "n8n-nodes-base.function",
    "n8n-nodes-base.functionItem",
    "n8n-nodes-base.itemLists",
    "n8n-nodes-base.cron",
    "n8n-nodes-base.interval",
    "n8n-nodes-base.start",
    "n8n-nodes-base.htmlExtract",
    "n8n-nodes-base.readBinaryFile",
    "n8n-nodes-base.writeBinaryFile",
    "n8n-nodes-base.readPDF",
    "@n8n/n8n-nodes-langchain.aiTransform",
}

for node in nodes:
    ntype = node.get("type", "")
    name = node.get("name", "<unnamed>")
    if ntype in banned_types:
        print(f"ERROR {path}: banned v3.0 node '{ntype}' on '{name}'", file=sys.stderr)
        sys.exit(1)
    if node.get("onError") == "continueRegularOutput":
        print(f"ERROR {path}: banned onError=continueRegularOutput on '{name}' (use continueErrorOutput)", file=sys.stderr)
        sys.exit(1)
    if ntype == "n8n-nodes-base.executeWorkflow":
        src = (node.get("parameters") or {}).get("source")
        if src in {"localFile", "url"}:
            print(f"ERROR {path}: banned sub-workflow source '{src}' on '{name}'", file=sys.stderr)
            sys.exit(1)

raw = json.dumps(data)
banned_patterns = [
    (r"\bprocess\.env\b", "process.env in Code node"),
    (r"\$helpers\b", "$helpers in Code node"),
    (r"\$getPairedItem\b", "$getPairedItem removed helper"),
    (r"\$evaluateExpression\s*\(", "$evaluateExpression() removed helper"),
    (r"\$getWorkflowStaticData\b", "$getWorkflowStaticData (use Redis/Postgres dedupe)"),
    (r"\b_input\b", "Pyodide _input (use pythonNative _items/_item)"),
]
for pattern, label in banned_patterns:
    if re.search(pattern, raw):
        print(f"ERROR {path}: banned pattern detected: {label}", file=sys.stderr)
        sys.exit(1)
PY
  then
    FAILED=1
    continue
  fi

  if [[ "$RUN_VALIDATOR" == "1" ]]; then
    if ! npx --yes n8n-workflow-validator --fix --json "$wf"; then
      echo "ERROR $wf: n8n-workflow-validator failed" >&2
      FAILED=1
    fi
  fi
done

exit "$FAILED"
