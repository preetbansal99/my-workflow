#!/bin/bash
# test_skill_openclaw.sh - OpenClaw skill testing script
#
# Tests whether a skill is triggered by examining session transcripts.
# Works by searching for read tool calls to .md files.
#
# Usage:
#   ./test_skill_openclaw.sh <skill-name> <test-prompt> [--session <agent-id>]
#
# Environment variables:
#   OPENCLAW_AGENT - Agent ID (default: "main")
#   OPENCLAW_SESSION_DIR - Session directory (default: ~/.openclaw/agents/$OPENCLAW_AGENT/sessions)

set -euo pipefail

# Default agent and session directory
: "${OPENCLAW_AGENT:=main}"
export OPENCLAW_SESSION_DIR="${OPENCLAW_SESSION_DIR:-$HOME/.openclaw/agents/$OPENCLAW_AGENT/sessions}"

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Parse arguments
SKILL_NAME="$1"
TEST_PROMPT="$2"
AGENT_ID="${3:-$OPENCLAW_AGENT}"

if [ -z "$SKILL_NAME" ] || [ -z "$TEST_PROMPT" ]; then
    echo -e "${RED}Error: SKILL_NAME and TEST_PROMPT are required" >&2
    echo "Usage: $0 <skill-name> <test-prompt> [--session <agent-id>]" >&2
    exit 1
fi

# Find the skill directory
SKILL_PATH=""
for dir in "$HOME/.openclaw/workspace/skills" "$HOME/.openclaw/skills" "$HOME/.agents/skills" "$HOME/.local/lib/node_modules/openclaw/skills"; do
    if [ -f "$dir/$SKILL_NAME/SKILL.md" ]; then
        SKILL_PATH="$dir/$SKILL_NAME"
        break
    fi
done

if [ -z "$SKILL_PATH" ]; then
    echo -e "${RED}Error: Skill '$SKILL_NAME' not found" >&2
    echo "Searched in:" >&2
    echo "  - ~/.openclaw/workspace/skills/" >&2
    echo "  - ~/.openclaw/skills/" >&2
    echo "  - ~/.agents/skills/" >&2
    echo "  - ~/.local/lib/node_modules/openclaw/skills/" >&2
    exit 1
fi

echo -e "${GREEN}✓ Found skill at: $SKILL_PATH${NC}"
echo -e "  Testing with prompt: $TEST_PROMPT${NC}"
echo ""

# Run the test and capture output
echo -e "${YELLOW}Running agent...${NC}"
OUTPUT=$(openclaw agent --agent "$AGENT_ID" --message "$TEST_PROMPT" --json 2>&1)

EXIT_CODE=$?

# Find the most recent session
SESSION_FILE=$(find "$OPENCLAW_SESSION_DIR" -name "*.jsonl" -type f -printf '%T@ %p\n' | sort -r | head -n 1 | cut -d' ' -f2)

if [ -z "$SESSION_FILE" ]; then
    echo -e "${RED}Error: No session file found in $OPENCLAW_SESSION_DIR${NC}"
    echo "Check that the agent ID '$AGENT_ID' is correct" >&2
    exit 1
fi

echo -e "${GREEN}✓ Session file: $SESSION_FILE${NC}"
echo ""

# Check for skill invocation
echo -e "${YELLOW}Checking for skill invocation...${NC}"

# Method: Look for read tool calls to .md files
# This is the most reliable method for OpenClaw
SKILL_INVOKED=$(jq -r --arg skill "$SKILL_NAME" '
  # Look for toolCall events with name="read"
  [ .message[].message.content[]?
    | select(.type == "toolCall" and .name == "read")
    | .arguments.path as $path
    | # Extract skill name from path
    | ($path | split("/") | .[-1] | split("-") | [0]) as $skill
    | select($skill == $skill)
    | length
' "$SESSION_FILE")

if [ "$SKILL_INVOKED" -gt 0 ]; then
    echo -e "${GREEN}✓ SKILL TRIGGERED: $SKILL_NAME${NC}"
    echo -e "  Found $SKILL_INVOKED skill invocation(s) in session transcript${NC}"
    EXIT_CODE=0
else
    echo -e "${RED}✗ SKILL NOT TRIGGERED: $SKILL_NAME${NC}"
    echo -e "  No read tool calls to skill files found in session transcript${NC}"
    echo -e "${YELLOW}Note: This means the agent may have: ${NC}"
    echo -e "   1. Not recognized the skill as relevant${NC}"
    echo -e "   2. Handled the task using basic tools without the skill${NC}"
    echo -e "   3. The description may need to be improved${NC}"
    EXIT_CODE=1
fi

# Show snippet of relevant tool calls for debugging
echo ""
echo -e "${YELLOW}Relevant tool calls: ${NC}"
jq -r --arg skill "$SKILL_NAME" '
  # Show all read tool calls
  [ .message[].message.content[]?
    | select(.type == "toolCall" and .name == "read")
    | . as {
        timestamp: .timestamp // from parent message
        path: .arguments.path,
        skill: (.arguments.path | split("/") | .[-1] | split("-") | [0])
      } | .[]
' "$SESSION_FILE" | head -5

exit $EXIT_CODE
