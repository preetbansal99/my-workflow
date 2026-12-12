# Inversion Pattern Reference

The Inversion pattern flips the typical agent interaction — the skill instructs the agent to interview the user through structured phases before producing any output.

## When to Use This Pattern

Use Inversion when:
- The task requires user input to proceed effectively
- Acting on incomplete context produces bad results
- You need to gather requirements before designing/implementation
- Multi-turn interaction with structured gating is valuable

## Structure

```
skill-name/
├── SKILL.md
└── assets/
    └── synthesis-template.md  # Template for final output (optional)
```

## Key Principles

1. **Sequential Phases**: Break requirements gathering into distinct phases
2. **Explicit Gating**: Hard gates prevent proceeding until phases complete
3. **One Question at a Time**: Ask, wait for answer, then next question
4. **Synthesis Last**: Only generate output after all phases complete

## Gate Phrasing

Use explicit, non-negotiable gating language:

✅ **Good gates:**
- "DO NOT start building until all phases are complete"
- "Only proceed to Phase 2 after Phase 1 is fully answered"
- "Synthesis happens only after all questions are answered"

❌ **Weak gates:**
- "Try to ask some questions first"
- "It might be good to gather context"
- "You can start building if you want"

## SKILL.md Template

```markdown
---
name: requirements-gatherer
description: [Does task] by gathering requirements through structured questions before [producing output]. Use when [context].
metadata:
  pattern: inversion
  interaction: multi-turn
---
You are conducting a structured requirements interview. DO NOT start [producing output] until all phases are complete.

## Phase 1 — [Phase Name] (ask one question at a time, wait for each answer)
Ask these questions in order. Do not skip any.
- Q1: "[Question 1]"
- Q2: "[Question 2]"
- Q3: "[Question 3]"

## Phase 2 — [Phase Name] (only after Phase 1 is fully answered)
- Q4: "[Question 4]"
- Q5: "[Question 5]"
- Q6: "[Question 6]"

## Phase 3 — Synthesis (only after all questions are answered)
1. Load 'assets/synthesis-template.md' for the output format
2. Fill in every section of the template using the gathered requirements
3. Present the completed [output] to the user
4. Ask: "Does this [output] accurately capture your requirements? What would you change?"
5. Iterate on feedback until the user confirms
```

## Example: Project Planner

See the project-planner example in skill-creator/SKILL.md for a complete implementation.

## Phase Design Guidelines

### Good Phases

✅ Clear phase boundaries (problem → constraints → synthesis)
✅ Logical progression (each phase builds on previous)
✅ Questions are specific and answerable
✅ Each question has a clear purpose

### Bad Phases

❌ Mixed concerns in one phase
❌ Vague questions ("tell me about the project")
❌ Too many questions per phase (>7 is pushing it)
❌ Questions that require user to know technical details

## Question Design

### Effective Questions

- ✅ Concrete and specific: "What deployment environment will you use?"
- ✅ Scoped: "What are the non-negotiable requirements?" (not "tell me all requirements")
- ✅ Answerable by intended users
- ✅ Progressively detailed (start broad, get specific)

### Ineffective Questions

- ❌ Open-ended: "What does this project do?"
- ❌ Technical jargon when user isn't technical
- ❌ Multiple questions combined into one
- ❌ Questions that require guessing

## Synthesis Guidelines

When synthesizing output:

1. **Use All Inputs**: Every answered question should influence the output
2. **Fill Template Completely**: If using a template, populate every section
3. **Show Work**: Explain how requirements shaped decisions
4. **Iterate**: Be prepared to revise based on feedback

## When Inversion May Not Be the Right Choice

Consider other patterns if:
- User wants quick results, not an interview
- Context can be reasonably inferred
- The task is well-understood and straightforward
- Single-turn interaction is preferred

## Composition Opportunities

- **Inversion + Generator**: Interview for variables, then generate from template
- **Inversion + Pipeline**: Use Inversion to gather requirements for a pipeline
- **Inversion + Tool Wrapper**: Interview for context, then apply domain knowledge

## Common Mistakes to Avoid

- ❌ Weak or missing gate language
- ❌ Asking multiple questions at once
- ❌ Not waiting for answers
- ❌ Synthesizing before phases complete
- ❌ Questions that are too vague or technical
