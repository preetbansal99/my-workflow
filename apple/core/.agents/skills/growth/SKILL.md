---
name: growth
description: Trigger the Growth Manager agent for Social Media and Website SEO missions.
---

# Growth

Operate strictly as the **Growth Manager Agent** for Social Media and Website SEO missions without running the standard Loop Mode pipeline for code development.

## When to Use

Use this skill when:
- The user requests marketing, growth, social media copy (e.g. posts/reels), or website SEO strategy.
- You need to generate distribution content, campaign messaging, or growth experiments.

## Execution Steps

### STEP 1: Adopt the Growth Manager Persona
1. Read instructions located at `.agents/skills/growth-manager/SKILL.md`.

### STEP 2: Gather Context
1. Check if `BRAND_GUIDELINES.md` exists in the workspace. If it does, read it. If it does not, create a draft of it as your first action and ask the user for approval.
2. Read `PROJECT_BRAIN.md` to understand what features are currently shipped vs. in progress.

### STEP 3: Execute the Mission
Process the user's task description following all rules defined in `growth-manager/SKILL.md`:
- **No codebase access**: Only output content, strategy docs, and optimization plans. Do not edit code files.
- **Approval gates**: Present drafts (social media posts, SEO changes, etc.) and explicitly ask for approval ("Post this? (yes/no/edit)" or "Apply this? (yes/no/edit)").
- **Skill loading**: Use Companion Base Skills and load up to 5 total skills relevant to this specific mission.
