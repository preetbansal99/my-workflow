# Skill Testing - Complete Guide

## Overview

This guide explains how to test skills in the environment. The key difference is that the environment does skill triggering at the agent reasoning level, not through explicit tool markers in JSON output.

## Testing Method

### Core Principle

In this environment, skill invocation is detected by examining **session transcript JSONL files** for a specific pattern:

```json
{
  "type": "message",
  "message": {
    "role": "toolResult",
    "content": [
      {
        "type": "toolCall",
        "name": "read",
        "arguments": {
          "path": "/path/to/SKILL.md"
        }
      }
    ]
  }
}
```

**Detection pattern**:
1. `type: "message"` with `role: "toolResult"`
2. A `content` array containing at least one object
3. An object with `type: "toolCall"` and `name: "read"`
4. An `arguments.path` pointing to a `.md` file
5. Extract skill name from the path (last directory component)

### Why This Works

1. The environment's `formatSkillsForPrompt` function formats skills as XML and injects them into the system prompt
2. Agent is instructed: *"Use read tool to load a skill's file when task matches its description"*
3. When the agent determines a task matches a skill's description, it uses the `read` tool
4. The `read` tool is logged in the session transcript with the full file path
5. We can detect the skill by parsing the path

## Available Scripts

### 1. test_skill.sh

**Purpose**: Test a single query against a skill and report if it triggered.

**Usage**:
```bash
./scripts/test_skill.sh <skill-name> <test-prompt> [--session <agent-id>]
```

**Example**:
```bash
./scripts/test_skill.sh skill-creator "help me create a skill"
./scripts/test_skill.sh skill-creator "write a python function" --session my-agent
```

**What it does**:
1. Finds the skill directory (searches multiple locations)
2. Runs the test query with `openclaw agent --message --json`
3. Finds the most recent session file
4. Parses the session transcript for `read` tool calls to `.md` files
5. Extracts skill names from the paths and matches against the target skill
6. Reports the result with a snippet of relevant tool calls

**Output**:
- ✅ Green checkmark if triggered (found ≥1 matching invocation)
- ✗ Red cross if not triggered (no matching invocations)
- Show the number of matching invocations
- Display a snippet of relevant tool calls for debugging

### 2. batch_test_skill.sh

**Purpose**: Run multiple test queries from a JSON file and report aggregate results.

**Usage**:
```bash
./scripts/batch_test_skill.sh <skill-name> <evals.json> [--session <agent-id>]
```

**Example**:
```bash
./scripts/batch_test_skill.sh skill-creator evals/evals_example.json
```

**Input format (evals.json)**:
```json
[
  {
    "id": 1,
    "prompt": "test prompt here",
    "expected_output": "description of expected result",
    "should_trigger": true,
    "files": []
  }
]
```

**What it does**:
1. Loads the test queries from the JSON file
2. For each query:
   - Runs the test with `openclaw agent --message --json`
   - Finds the most recent session file
   - Checks for skill invocations using the detection method
   - Compares against `should_trigger` expectation
   - Reports the result and shows relevant tool call snippets
3. Prints a summary with pass/fail counts and pass rate

**Output**:
```
[1/20] Testing: help me create a skill
  Expected: Should trigger
  ✅ PASS (triggered 2 times)

[2/20] Testing: write a python function
  Expected: Should NOT trigger
  ✅ PASS (correctly didn't trigger)

...
==========
SUMMARY
==========
Total tests: 20
Passed: 18
Failed: 2
Pass rate: 90%
```

## Session Transcript Location

**Default location**:
```
~/.openclaw/agents/<agent-id>/sessions/
```

**File naming**: `<uuid>.jsonl`

**Finding the most recent session**:
```bash
find ~/.openclaw/agents/main/sessions/ -name "*.jsonl" -type f -printf '%T@ %p\n' | sort -r | head -n 1 | cut -d' ' -f2
```

**Session structure**:
```json
{
  "type": "session",
  "id": "uuid",
  "timestamp": "2026-01-23T15:37:21.219Z",
  "cwd": "/path/to/workspace",
  "messages": [
    {
      "type": "message",
      "id": "uuid",
      "timestamp": "2026-01-23T15:37:22.345Z",
      "message": {
        "role": "user",
        "content": "user message"
      }
    },
    {
      "type": "message",
      "id": "uuid",
      "timestamp": "2026-01-23T15:37:23.789Z",
      "message": {
        "role": "toolResult",
        "content": [
          {
            "type": "toolCall",
            "id": "uuid",
            "name": "search",
            "arguments": {...}
          },
          {
            "type": "toolCall",
            "id": "uuid",
            "name": "read",
            "arguments": {
              "path": "/path/to/SKILL.md"
            }
          }
        ]
      }
    }
  ]
}
```

## Skill Invocation Detection JQ Expression

The core JQ expression used by the scripts:

```jq
# Look for read tool calls to .md files and extract skill names
[.message[].message.content[]?
  | select(.type == "toolCall" and .name == "read")
  | .arguments.path as $path
  | ($path | split("/") | .[-1] | split("-") | [0]) as $skill
  | select($skill == "<skill-name>")
  | length
]
```

**Breakdown**:
1. `.[.message[].message.content[]?` - Navigate to the content array of each message
2. `select(.type == "toolCall" and .name == "read")` - Filter for `read` tool calls
3. `.arguments.path as $path` - Extract the file path from arguments
4. `($path | split("/") | .[-1] | split("-") | [0]) as $skill` - Extract skill name from path (last component, before dash, first segment)
5. `select($skill == "<skill-name>")` - Filter for the target skill name

**Examples**:
- `/home/elliott/.agents/skills/skill-creator/SKILL.md` → `skill-creator`
- `/path/to/my-skill/SKILL.md` → `my-skill`
- `/home/user/.openclaw/skills/my-skill/SKILL.md` → `my-skill`

## Environment Variables

```bash
# Default agent (default: "main")
OPENCLAW_AGENT=main

# Session directory (auto-derived from OPENCLAW_AGENT)
OPENCLAW_SESSION_DIR=~/.openclaw/agents/$OPENCLAW_AGENT/sessions
```

## Skill Directory Search Order

The scripts search for skills in this order:

1. `<workspace>/skills/` - Per-agent workspace
2. `~/.openclaw/skills/` - Shared skills
3. `~/.agents/skills/` - Personal agent skills
4. `~/.local/lib/node_modules/openclaw/skills/` - npm-installed skills

## Common Issues and Solutions

### Issue: "Skill not found"
**Cause**: Skill directory not in expected locations or name mismatch.
**Solution**:
1. Check skill name matches exactly (snake_case)
2. Verify skill is in one of the searched locations
3. Run `openclaw skills list` to verify the skill is loaded

### Issue: "No session file found"
**Cause**:
1. Wrong agent ID
2. Agent hasn't processed the message yet
3. Session directory structure different

**Solution**:
1. Verify `OPENCLAW_AGENT` is correct
2. Wait a moment if you just ran the test
3. Check actual session directory: `openclaw agents show <agent-id> | grep "Sessions:"`
4. Manually locate session files: `find ~/.openclaw/agents -name "*.jsonl"`

### Issue: "Skill should trigger but doesn't"
**Possible causes**:
1. Skill description is unclear or too vague (under-triggering problem)
2. Agent didn't recognize the task as matching the skill
3. Agent handled the task with basic tools instead
4. Skill is disabled or filtered out

**Solutions**:
1. Improve the skill description to be more explicit
2. Test with variations of the prompt
3. Enable debug logging: `openclaw agent --message "..." --thinking high --verbose`
4. Check if skill is in the allowlist: `openclaw agents show <agent-id>`
5. Verify skill is not gated by missing dependencies

### Issue: "False positive (skill triggered but shouldn't)"
**Possible causes**:
1. Skill description is too broad/matchy (over-triggering problem)
2. Agent misunderstood the intent
3. Task has multiple interpretations, agent chose the skill path

**Solutions**:
1. Make the description more specific and scoped
2. Add context to narrow when the skill should apply
3. Consider adding `disableModelInvocation: true` for skills with broader descriptions

## Debugging Tips

### Enable Verbose Output
```bash
# Enable thinking to see agent's reasoning
openclaw agent --message "..." --thinking high

# Enable verbose gateway logging
openclaw agent --message "..." --verbose

# Check agent configuration
openclaw agents show <agent-id>
```

### Inspect Session Transcript
```bash
# Get all read tool calls
jq -r '.message[].message.content[]?
  | select(.type == "toolCall" and .name == "read")
  | .arguments.path
' ~/.openclaw/agents/main/sessions/*.jsonl | head -20

# Get full tool call context
jq -r '.message[].message.content[]?
  | select(.type == "toolCall" and .name == "read")
  | . as {
        timestamp: .timestamp,
        parent_id: .id,
        path: .arguments.path,
        skill: (.arguments.path | split("/") | .[-1] | split("-") | [0])
    }
' ~/.openclaw/agents/main/sessions/*.jsonl | head -20
```

### Monitor Logs in Real-Time
```bash
# Follow gateway logs (in another terminal)
openclaw logs --follow

# Check skill status
openclaw skills info skill-creator
```

## Limitations

### What the Scripts Cannot Detect

1. **Skill executed via `commandDispatch: tool`**: Skills that use command-dispatch bypass the `read` tool
2. **Skill disabled from model invocation**: Skills with `disableModelInvocation: true` are injected differently
3. **Skills invoked via `/skill:name` slash command**: These don't use the `read` tool pattern
4. **Skills triggered by cron/schedule**: Automated triggers have different invocation patterns

### When to Use Scripts vs Manual Testing

**Use the scripts when**:
- Testing skill descriptions for triggering accuracy
- Batch testing multiple scenarios
- Regression testing after skill changes
- Skill optimization workflows

**Manual testing is better when**:
- Understanding why a skill triggered or didn't
- Debugging complex multi-step interactions
- Exploring new skill capabilities
- Creating and validating test cases

## Example Workflow

### Scenario: Testing a new skill description

1. **Create test suite** in `evals/evals.json`
   ```json
   [
     {
       "id": 1,
       "prompt": "I need to process CSV files",
       "should_trigger": true,
       "files": []
     },
     {
       "id": 2,
       "prompt": "summarize this text",
       "should_trigger": false,
       "files": []
     }
   ]
   ```

2. **Run batch test**:
   ```bash
   ./scripts/batch_test_skill.sh csv-processor evals/evals.json
   ```

3. **Analyze results**:
   - High pass rate = good description
   - Low pass rate = need improvement
   - Check false positives (over-triggering)

4. **Iterate on description**:
   - Update skill description
   - Re-run test suite
   - Compare pass rates

5. **Finalize**:
   - When satisfied, package the skill

## Best Practices

### Writing Test Prompts

**DO**:
- Use realistic prompts with context
- Include specific scenarios where the skill should apply
- Cover edge cases (ambiguous inputs, related tasks)

**DON'T**:
- Use abstract prompts like "test the skill"
- Use prompts that are too general
- Test with skills that don't exist yet

### Evaluating Results

**Pass rate analysis**:
- 80-90%+ = Excellent
- 60-80% = Good
- 40-60% = Needs improvement
- <40% = Major problems

**False positives** (should_trigger: false but triggered):
- Indicates over-triggering
- Make description more specific
- Consider using `disableModelInvocation: true`

**False negatives** (should_trigger: true but didn't):
- Indicates under-triggering
- Make description more explicit
- Add trigger keywords
- Expand description to cover more scenarios

### Iterative Improvement

1. Start with a draft description
2. Run test suite
3. Analyze pass rate and failures
4. Identify patterns in failures
5. Update description based on findings
6. Repeat until satisfied

## Advanced Usage

### Testing with Multiple Agents

```bash
# Test against specific agent
./scripts/test_skill.sh my-skill "test" --session my-agent

# Test against default agent
./scripts/test_skill.sh skill-creator "test"
```

### Automation

**Run tests on schedule**:
```bash
# Can integrate with cron or GitHub Actions
./scripts/batch_test_skill.sh skill-creator evals/evals_example.json > results.txt
```

**Track changes over time**:
```bash
# Run tests and save results with timestamp
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
./scripts/batch_test_skill.sh skill-creator evals/evals_example.json > "results_${TIMESTAMP}.txt"
```

### Integration with CI/CD

```yaml
# Example GitHub Actions workflow
name: Test Skill Description
on: [push]
steps:
  - name: Run skill tests
    run: |
      ./scripts/batch_test_skill.sh skill-creator evals/evals.json
      id: test
    continue-on-error: true
```

## Troubleshooting

### Script doesn't find session file

**Possible causes**:
1. Agent ID is wrong
2. Session not created yet
3. Session files not written yet
4. Different session directory structure

**Investigation steps**:
1. Check agent exists: `openclaw agents list`
2. List recent sessions: `openclaw sessions list --limit 10`
3. Check session directory: `ls -lt ~/.openclaw/agents/*/sessions/ | head -20`

### Script finds the skill but reports "not triggered"

**Investigation steps**:
1. Check the tool call snippet output by the script
2. Look at the full context (previous messages, tool calls)
3. Enable verbose mode and re-test
4. Check if the agent completed the task (may still be processing)
5. Verify the skill description is actually loaded: `openclaw skills list`

### Script reports "skill not found"

**Investigation steps**:
1. Verify skill exists: `openclaw skills list | grep skill-name`
2. Check skill directory locations
3. Check if skill is enabled in the agent configuration
4. Check for skill gating (missing dependencies, OS filters)

## Summary

Skill testing requires a fundamentally different approach than other systems:

- **Key insight**: Skill invocation is detected by parsing session transcripts for `read` tool calls to `.md` files
- **Detection method**: JQ + pattern matching on file paths
- **Automation**: Custom bash scripts
- **Limitations**: Cannot detect command-dispatch, cron-triggered, or `/skill:name` invocations

The provided scripts (`test_skill.sh` and `batch_test_skill.sh`) implement this detection method and provide a practical way to test skills.

For skill-creator specifically:
- Testing skill descriptions is still possible using these scripts
- Manual iteration and user feedback is the recommended approach
- Eval viewer HTML can still be used to present results (with manual feedback input)
