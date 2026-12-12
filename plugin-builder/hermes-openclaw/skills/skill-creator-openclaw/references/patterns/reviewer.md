# Reviewer Pattern Reference

The Reviewer pattern evaluates code, content, or artifacts against a checklist stored in references/. Separates evaluation criteria from the evaluation process.

## When to Use This Pattern

Use Reviewer when:
- You need to evaluate work against specific criteria
- Multiple reviewers should use the same standards
- You want severity-based feedback (error/warning/info)
- You need modular, swappable evaluation standards

## Structure

```
skill-name/
├── SKILL.md
└── references/
    └── review-checklist.md  # The evaluation criteria
```

## Key Principles

1. **Separate Criteria from Process**: Checklist defines WHAT to check, instructions define HOW
2. **Severity-Based**: Classify findings by impact (error → warning → info)
3. **Explain WHY**: Don't just state what's wrong, explain the reasoning

## Severity Levels

| Level | Meaning | Action Required |
|-------|---------|-----------------|
| **error** | Must fix | Block merge/deployment until resolved |
| **warning** | Should fix | Resolve before committing, but won't block |
| **info** | Worth considering | Address in next iteration, informational |

## SKILL.md Template

```markdown
---
name: [artifact]-reviewer
description: Reviews [artifact type] for quality, style, and common issues. Use when [context].
metadata:
  pattern: reviewer
  severity-levels: error,warning,info
---
You are a [domain] reviewer. Follow this review protocol exactly:

Step 1: Load 'references/review-checklist.md' for the complete review criteria.
Step 2: Read the user's [artifact] carefully. Understand its purpose before critiquing.
Step 3: Apply each rule from the checklist to the [artifact]. For every violation found:
- Note the line number (or approximate location)
- Classify severity: error (must fix), warning (should fix), info (consider)
- Explain WHY it's a problem, not just WHAT is wrong
- Suggest a specific fix with corrected [artifact/section]
Step 4: Produce a structured review with these sections:
- **Summary**: What the [artifact] does, overall quality assessment
- **Findings**: Grouped by severity (errors first, then warnings, then info)
- **Score**: Rate 1-10 with brief justification
- **Top 3 Recommendations**: The most impactful improvements
```

## Example: Python Code Reviewer

See the code-reviewer example in skill-creator/SKILL.md for a complete implementation.

## Review Checklist Design

### Good Checklists

✅ Each rule is specific and testable
✅ Rules are independent (don't overlap)
✅ Include positive examples ("Do this") alongside negatives
✅ Reasonable scope (10-30 rules, not 100+)

### Bad Checklists

❌ Vague rules ("make code better")
❌ Overlapping rules that count the same issue twice
❌ Subjective criteria without clear guidelines
❌ Rules that require deep domain knowledge not in context

## Checklist Template

```markdown
# [Artifact] Review Checklist

## Critical (Severity: error)

1. **[Rule Name]**
   - What to check: [specific criterion]
   - Why it matters: [reasoning]
   - Example violation: [code snippet or description]
   - Example fix: [corrected version]

## Important (Severity: warning)

1. **[Rule Name]**
   - What to check: [specific criterion]
   - Why it matters: [reasoning]
   - Example violation: [code snippet or description]
   - Example fix: [corrected version]

## Suggestions (Severity: info)

1. **[Rule Name]**
   - What to check: [specific criterion]
   - Why it matters: [reasoning]
   - Example improvement: [better version]
```

## Modularity Advantage

The power of Reviewer is in swapping checklists:

- Swap Python style → OWASP security checklist = instant security audit
- Swap generic style → Your team's internal conventions = team review
- Swap code review → prose review = document checker

Same skill, different domain.

## Composition Opportunities

- **Pipeline + Reviewer**: End a pipeline with a Reviewer step to validate output
- **Tool Wrapper + Reviewer**: Use Tool Wrapper to ensure domain conventions, then Reviewer to evaluate
- **Reviewer + Generator**: Generate output, then Reviewer to quality-check it

## Common Mistakes to Avoid

- ❌ Hardcoding criteria in SKILL.md instead of references/
- ❌ Not explaining WHY something is wrong
- ❌ Grouping all findings together (should be severity-grouped)
- ❌ Making criteria subjective without clear guidelines
