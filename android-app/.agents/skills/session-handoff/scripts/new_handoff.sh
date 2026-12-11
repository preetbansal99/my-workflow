#!/usr/bin/env bash
# Scaffolds a new handoff file from the template and updates LATEST.md.
# Usage: ./new_handoff.sh [project-root]
# Defaults to current directory if project-root is not given.

set -euo pipefail

PROJECT_ROOT="${1:-.}"
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HANDOFF_DIR="$PROJECT_ROOT/.agents/handoffs"
TEMPLATE="$SKILL_DIR/resources/HANDOFF_TEMPLATE.md"
TIMESTAMP="$(date +%Y-%m-%d-%H%M)"
NEW_FILE="$HANDOFF_DIR/HANDOFF-$TIMESTAMP.md"

mkdir -p "$HANDOFF_DIR"

if [ ! -f "$TEMPLATE" ]; then
  echo "Template not found at $TEMPLATE" >&2
  exit 1
fi

# Fill in the timestamp header, leave the rest for the agent to complete.
sed "s/<YYYY-MM-DD HH:mm>/$(date '+%Y-%m-%d %H:%M')/" "$TEMPLATE" > "$NEW_FILE"

cp "$NEW_FILE" "$HANDOFF_DIR/LATEST.md"

echo "New handoff scaffolded at: $NEW_FILE"
echo "LATEST.md updated to match."
