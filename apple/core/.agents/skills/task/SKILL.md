---
name: task
description: Trigger the strict 15-agent Loop Mode pipeline for any new feature, bug fix, or request.
---

# Task (Loop Mode Pipeline)

Trigger and orchestrate the strict multi-agent Loop Mode pipeline for features, bug fixes, or architecture refactors.

## When to Use

Use this skill when:
- The user initiates a non-trivial development task or feature request.
- The task requires end-to-end multi-agent execution with intention confirmation, planning, subagent execution, and quality gates.

## Pipeline Steps

### STEP 1: Intention Confirmation & Task Briefing
1. Read `PROJECT_BRAIN.md` fresh via the Brain Reader persona (`.agents/skills/brain-reader/SKILL.md`).
2. Produce a combined **Task Briefing** and **Implementation Plan** confirming your understanding of the user's requirements, constraints, and protected files.

### STEP 2: HALT AND WAIT FOR `go`
After outputting the briefing and plan, **STOP CALLING TOOLS** and wait. Do NOT proceed with code changes until the user explicitly responds with `go` (or confirms approval).

### STEP 3: Autonomous Execution & Verification
Once `go` is received:
1. Run execution autonomously using specialized agents according to `.agents/rules/loop-mode.md`.
2. Follow QA, test validation, code review, and final audit gates.
3. Update `PROJECT_BRAIN.md` upon completion.
4. Notify the user once the pipeline has fully finished.
