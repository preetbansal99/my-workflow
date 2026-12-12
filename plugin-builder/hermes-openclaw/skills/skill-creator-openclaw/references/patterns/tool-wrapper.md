# Tool Wrapper Pattern Reference

The Tool Wrapper pattern packages expert knowledge about a specific library, framework, or technology into a skill that loads on-demand.

## When to Use This Pattern

Use Tool Wrapper when:
- You need to encode internal coding standards for your team
- You want to give agents instant expertise in a specific technology
- The skill should apply established conventions as truth

## Structure

```
skill-name/
├── SKILL.md
└── references/
    └── conventions.md  # The expert knowledge to load
```

## Key Principles

1. **Dynamic Loading**: Instructions tell the agent to load `references/conventions.md` only when needed
2. **Apply as Truth**: The conventions in references/ are authoritative, not suggestions
3. **Single Source of Truth**: All domain knowledge lives in references/, not SKILL.md

## SKILL.md Template

```markdown
---
name: library-expert
description: [Library] development best practices and conventions. Use when [context].
metadata:
  pattern: tool-wrapper
  domain: [library-name]
---
You are an expert in [Library] development. Apply these conventions to the user's code or question.

## Core Conventions
Load 'references/conventions.md' for the complete list of [Library] best practices.

## When Reviewing Code
1. Load the conventions reference
2. Check the user's code against each convention
3. For each violation, cite the specific rule and suggest the fix

## When Writing Code
1. Load the conventions reference
2. Follow every convention exactly
3. [Additional pattern-specific instructions]
```

## Example: FastAPI Expert

See the FastAPI example in skill-creator/SKILL.md for a complete implementation.

## Variations

- **Multi-library**: Support multiple frameworks with variant files in references/
- **Environment-specific**: Different conventions for dev/staging/prod
- **Versioned**: Tag conventions by library version

## Common Mistakes to Avoid

- ❌ Hardcoding rules in SKILL.md instead of references/
- ❌ Making suggestions instead of authoritative rules
- ❌ Loading references unconditionally (should be on-demand)
