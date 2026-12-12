#!/bin/bash
# batch_test_skill_openclaw.sh - Batch skill testing for OpenClaw
#
# Runs multiple test prompts against a skill and reports results.
# Reads queries from a JSON file with format:
# [
#   {"query": "test prompt", "should_trigger": true},
#   ...
# ]
#
# Usage:
#   ./batch_test_skill_openclaw.sh <skill-name> <evals.json> [--session <agent-id>]
#
# Output:
#   Summary statistics and detailed results per query

set -euo pipefail

# Default agent
: "${OPENCLAW_AGENT:=main}"
export OPENCLAW_AGENT="${3:-$OPENCLAW_AGENT}"
OPENCLAW_SESSION_DIR="$HOME/.openclaw/agents/$OPENCLAW_AGENT/sessions"

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Parse arguments
SKILL_NAME="$1"
EVALS_FILE="$2"
AGENT_ID="${3:-$OPENCLAW_AGENT}"

if [ -z "$SKILL_NAME" ] || [ -z "$EVALS_FILE" ]; then
    echo -e "${RED}Error: SKILL_NAME and EVALS_FILE are required" >&2
    echo "Usage: $0 <skill-name> <evals.json> [--session <agent-id>]" >&2
    exit 1
fi

# Verify evals file exists
if [ ! -f "$EVALS_FILE" ]; then
    echo -e "${RED}Error: Eval file not found: $EVALS_FILE${NC}"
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
    echo -e "${RED}Error: Skill '$SKILL_NAME' not found${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Skill found at: $SKILL_PATH${NC}"
echo -e "  Eval file: $EVALS_FILE${NC}"
echo ""

# Read evals
TOTAL=$(jq 'length' "$EVALS_FILE")
echo -e "${BLUE}Testing $TOTAL queries...${NC}"
echo ""

# Initialize counters
TOTAL_TESTS=0
PASSED=0
FAILED=0

# Process each query
jq -r '.[] | .query, .should_trigger' "$EVALS_FILE" | while IFS=, read -r query should_trigger; do
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    
    echo -e "${BLUE}[$TOTAL_TESTS/$TOTAL] Testing: ${query:0:100}${NC}"
    echo -e "  Expected: ${should_trigger}${NC}"
    
    # Run the test
    OUTPUT=$(openclaw agent --agent "$AGENT_ID" --message "$query" --json 2>&1)
    
    # Find the most recent session
    SESSION_FILE=$(find "$OPENCLAW_SESSION_DIR" -name "*.jsonl" -type f -printf '%T@ %p\n' | sort -r | head -n 1 | cut -d' ' -f2)
    
    if [ -z "$SESSION_FILE" ]; then
        echo -e "${RED}  ✗ ERROR: No session file found${NC}"
        FAILED=$((FAILED + 1))
        echo ""
        continue
    fi
    
    # Check for skill invocation
    SKILL_INVOKED=$(jq -r --arg skill "$SKILL_NAME" '
      [.message[].message.content[]?
        | select(.type == "toolCall" and .name == "read")
        | .arguments.path as $path
        | ($path | split("/") | .[-1] | split("-") | [0]) as $skill
        | select($skill == $skill)
        | length
    ' "$SESSION_FILE")
    
    # Determine if test passed
    if [ "$should_trigger" = "true" ]; then
        # Should trigger: passed if invoked at least once
        if [ "$SKILL_INVOKED" -gt 0 ]; then
            echo -e "${GREEN}  ✅ PASS (triggered $SKILL_INVOKED times)${NC}"
            PASSED=$((PASSED + 1))
        else
            echo -e "${RED} ✗ FAIL (should trigger but didn't)${NC}"
            FAILED=$((FAILED + 1))
        fi
    else
        # Should NOT trigger: passed if not invoked
        if [ "$SKILL_INVOKED" -eq 0 ]; then
            echo -e "${GREEN} ✅ PASS (correctly didn't trigger)${NC}"
            PASSED=$((PASSED + 1))
        else
            echo -e "${RED} ✗ FAIL (triggered but shouldn't)${NC}"
            FAILED=$((FAILED + 1))
        fi
    fi
    
    # Show tool call snippet if relevant
    if [ "$SKILL_INVOKED" -gt 0 ]; then
        echo -e "${YELLOW}→ Tool calls: $SKILL_INVOKED${NC}"
    else
        echo -e "→ No tool calls to skill files${NC}"
    fi
    
    echo ""
done

# Print summary
echo ""
echo "=========================================="
echo -e "${BLUE}SUMMARY${NC}"
echo "=========================================="
echo -e "Total tests: $TOTAL_TESTS"
echo -e "${GREEN}Passed: $PASSED"
echo -e "${RED}Failed: $FAILED"
PASS_RATE=$(echo "scale=2; $PASSED * 100 / $TOTAL_TESTS" | bc | sed 's/\.00$//')
echo -e "Pass rate: ${PASS_RATE}%"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All tests passed!${NC}"
    exit 0
else
    echo -e "${RED}✗ Some tests failed${NC}"
    exit 1
fi
