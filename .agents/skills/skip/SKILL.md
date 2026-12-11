---
name: skip
description: Skip the multi-agent Loop Mode pipeline and execute the task directly yourself.
---

# Skip

Execute tasks directly as a solo agent, bypassing the multi-agent Loop Mode pipeline.

## When to Use

Use this skill when:
- The user explicitly requests to bypass or skip the multi-agent Loop Mode pipeline.
- Quick fixes, direct scripting, or lightweight tasks where subagent delegation adds unnecessary overhead.

## Guidelines

1. You are authorized to act as a solo developer and execute the task directly using your own tools.
2. Do not invoke subagents or follow the full multi-agent pipeline.
3. Code quality, security, and Git gates still apply (never commit or push without explicit approval).
4. Execute the user's request as quickly, accurately, and safely as possible.
