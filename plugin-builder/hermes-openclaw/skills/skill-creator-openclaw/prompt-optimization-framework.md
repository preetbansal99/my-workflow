# Prompt Engineering Framework for Skill Creation

## Overview

This framework synthesizes advanced prompt optimization techniques into actionable guidelines for creating effective skills. Use this as a reference when designing skill prompts to ensure optimal performance.

## Decision Tree: Choosing Your Prompt Strategy

```
Is the task simple and well-defined?
├─ Yes → Use ZERO-SHOT (direct instruction only)
│   Examples: "Summarize this text", "Translate to Spanish"
│
└─ No → Does the task require complex reasoning?
    ├─ Yes → Use CHAIN-OF-THOUGHT or TREE-OF-THOUGHTS
    │   - CoT: Step-by-step intermediate reasoning
    │   - ToT: Exploration with multiple paths (decision trees)
    │
    └─ No → Does the model need domain knowledge it might lack?
        ├─ Yes → Use FEW-SHOT (provide examples)
        │   Examples: domain-specific formatting, uncommon patterns
        │
        └─ No → Does the task require multiple sequential steps?
            ├─ Yes → Use PROMPT CHAINING
            │   Break into subtasks with handoff documents
            │
            └─ No → Does the task need external information?
                ├─ Yes → Use REACT (reasoning + acting with tools)
                │
                └─ No → Use ZERO-SHOT with context
```

## Core Prompt Elements

Every skill prompt should include these four elements:

### 1. Instruction
- **What**: The specific task or command
- **Best practices**:
  - Use clear action verbs: "Write", "Classify", "Summarize", "Generate"
  - Place instructions at the beginning of the prompt
  - Use delimiters (###, ---) to separate sections
  - Be direct: say what TO DO, not what NOT to do

### 2. Context
- **What**: External information that guides the model
- **Best practices**:
  - Provide relevant background about the skill's purpose
  - Include constraints and success criteria
  - Add domain-specific conventions
  - Progressive disclosure: metadata → body → references

### 3. Input Data
- **What**: The specific user request or data to process
- **Best practices**:
  - Use clear delimiters to mark input boundaries
  - Validate input format before processing
  - Provide hints/examples for expected input format

### 4. Output Indicator
- **What**: The format and structure of expected output
- **Best practices**:
  - Specify exact format (JSON, Markdown, code, etc.)
  - Provide templates for structured outputs
  - Include examples of good outputs

## Prompt Techniques Reference

### Zero-Shot Prompting
**Use when**: Model already understands the task concept
**Pattern**: Direct instruction only, no examples

```markdown
## Task
Classify the text into neutral, negative, or positive.

## Input
{{user_input}}

## Output
Sentiment:
```

**When to use**:
- Simple, well-understood tasks
- Tasks where the model has strong pre-training
- Quick exploratory prompts
- Tasks where examples would add noise

### Few-Shot Prompting
**Use when**: Task requires domain-specific patterns or uncommon formatting
**Pattern**: Provide 3-5 examples showing input→output

```markdown
## Task
Format user input as a commit message following conventional commits.

## Examples

**Example 1:**
Input: Added user authentication with JWT tokens
Output: feat(auth): implement JWT-based authentication

**Example 2:**
Input: Fixed bug where logout wasn't clearing session
Output: fix(session): clear session data on logout

**Your Input**
{{user_input}}

## Output
```

**Best practices**:
- Label space matters (even if labels are randomized)
- Format consistency is critical
- Select diverse examples covering edge cases
- 1-3 shots usually sufficient for most tasks

**When to use**:
- Domain-specific formatting conventions
- Uncommon output structures
- When zero-shot produces inconsistent results
- Tasks with limited training data

### Chain-of-Thought (CoT) Prompting
**Use when**: Task requires multi-step reasoning before answering
**Pattern**: Include "Let's think step by step" or provide reasoning steps in examples

```markdown
## Task
Solve the arithmetic problem step by step.

## Examples

Q: There are 15 trees in the grove. Grove workers will plant trees today.
After they're done, there will be 21 trees. How many trees did they plant?

A: We start with 15 trees. Later we have 21 trees.
The difference must be the number of trees they planted.
So, they must have planted 21 - 15 = 6 trees.
The answer is 6.

## Your Problem
{{user_problem}}

## Reasoning
Let's think step by step:

## Answer
```

**Zero-shot CoT shortcut**: Just add "Let's think step by step" to your prompt

**When to use**:
- Mathematical or logical reasoning
- Multi-step deduction tasks
- Tasks where intermediate steps matter
- Arithmetic, commonsense reasoning, symbolic tasks

### Prompt Chaining
**Use when**: Task is complex with multiple distinct phases
**Pattern**: Break into subtasks, pass output of one as input to next

```markdown
## Phase 1: Extract Information
Extract all key entities from the document.

**Save Phase 1 handoff**: `phase1-handoff.md`

## Phase 2: Classify Entities
Load `phase1-handoff.md` and classify each entity.

**Save Phase 2 handoff**: `phase2-handoff.md`

## Phase 3: Generate Report
Load `phase2-handoff.md` and compile the final report.
```

**Best practices**:
- Save handoff documents between phases
- Each phase should be independently verifiable
- Use clear gate conditions (don't proceed until X is complete)
- Enables debugging and re-running individual phases

**When to use**:
- Complex multi-step workflows
- Tasks requiring different capabilities in sequence
- When transparency and debuggability matter
- Document QA, code generation pipelines

### Meta Prompting
**Use when**: You want structure-focused, content-agnostic instructions
**Pattern**: Focus on format, patterns, and syntax rather than specific examples

```markdown
## Task: Generate [Output Type]

Follow this structural pattern:

1. **[Section 1]**: [Purpose and what to include]
   - Format requirement
   - Specific constraints

2. **[Section 2]**: [Purpose and what to include]
   - Format requirement
   - Specific constraints

3. **[Section 3]**: [Purpose and what to include]
   - Format requirement
   - Specific constraints

## Guidelines
- Tone: [description]
- Length: [constraints]
- Must include: [list of required elements]

## Input Data
{{user_input}}
```

**Advantages**:
- Token efficient (no verbose examples)
- Fair comparison across different inputs
- Zero-shot efficacy (minimal examples needed)

**When to use**:
- Generating structured documents (reports, docs, configs)
- Tasks with clear schema/format requirements
- When you want flexibility in content
- Code generation with specific patterns

### ReAct Prompting (Reasoning + Acting)
**Use when**: Task requires external tools or information retrieval
**Pattern**: Interleave thought (reasoning) and action (tool use) steps

```markdown
## Task: [Goal]

You have access to these tools:
- **search(query)**: Search for information
- **read_file(path)**: Read a specific file
- **run_code(code)**: Execute Python code

Work through the problem using this pattern:

**Thought 1:** [What you need to do next]
**Action 1:** [Tool call with arguments]
**Observation 1:** [Result from tool]

**Thought 2:** [What you learned and next step]
**Action 2:** [Tool call with arguments]
**Observation 2:** [Result from tool]

Continue until you have enough information to answer.

## Final Answer
```

**When to use**:
- Tasks requiring web search or API calls
- Multi-step reasoning with external data
- When internal knowledge might be insufficient
- Complex problem solving with environment interaction

### Self-Consistency
**Use when**: Task involves reasoning where multiple paths could work
**Pattern**: Sample multiple reasoning chains, use majority vote

**Implementation tip**: This is typically done at the system level (run the prompt 3-5 times, compare results). For skills, design prompts that encourage consistent reasoning.

```markdown
## Task
Solve the problem step by step. Be precise in your calculations.

## Important
Show your complete reasoning. The final answer should be clear and unambiguous.

## Problem
{{user_problem}}
```

**When to use**:
- Arithmetic and mathematical reasoning
- Commonsense reasoning tasks
- When you want to reduce hallucination
- Complex logical deduction

### Tree of Thoughts (ToT)
**Use when**: Task requires exploration and strategic lookahead
**Pattern**: Generate multiple candidate thoughts, evaluate, explore best path

```markdown
## Task: [Complex problem]

Generate and evaluate 3 different approaches:

**Approach 1:**
- Idea: [Proposed solution path]
- Pros: [Why it might work]
- Cons: [Potential issues]
- Evaluation: [sure/maybe/impossible]

**Approach 2:**
- Idea: [Proposed solution path]
- Pros: [Why it might work]
- Cons: [Potential issues]
- Evaluation: [sure/maybe/impossible]

**Approach 3:**
- Idea: [Proposed solution path]
- Pros: [Why it might work]
- Cons: [Potential issues]
- Evaluation: [sure/maybe/impossible]

Select the best approach and develop it into a complete solution.
```

**When to use**:
- Problems with multiple solution strategies
- Tasks requiring exploration (game playing, puzzles)
- Complex decision making
- When lookahead and backtracking are valuable

## Context Engineering Principles

### 1. Progressive Disclosure
```
Level 1: Metadata (name, description) - Always visible (~100 words)
Level 2: SKILL.md body - In context when skill triggers (<500 lines ideal)
Level 3: Bundled resources - Loaded on-demand (references, scripts, templates)
```

### 2. Optimize the Context Window
- Filter out noisy information
- Structure for readability (headings, lists, code blocks)
- Use references for large, detailed content
- Keep SKILL.md lean; delegate complexity to bundled resources

### 3. Theory of Mind
Explain WHY things are important, not just WHAT to do:

**Weak instruction**:
```
ALWAYS use the format specified in the template.
```

**Strong instruction**:
```
Use the format specified in the template because:
- It ensures consistency across all outputs
- It enables downstream tooling to parse the output
- Users have familiar expectations for this format
```

### 4. Say What TO DO, Not What NOT to Do

**Weak**:
```
Don't forget to include error handling in your code.
```

**Strong**:
```
Include error handling in your code. Wrap I/O operations in try-catch blocks.
```

### 5. Be Specific and Direct

**Weak**:
```
Make sure to write good documentation.
```

**Strong**:
```
Write documentation that includes:
- A one-sentence summary of the function's purpose
- Parameter descriptions with types and constraints
- Return value description with possible exceptions
- One usage example showing typical input/output
```

## Pattern-Specific Prompt Guidelines

### Tool Wrapper Pattern
- **Primary technique**: Few-shot with domain knowledge
- Load references on-demand for conventions
- Apply rules as absolute truth
- Use meta prompting for code conventions

```markdown
Load 'references/conventions.md' for the complete rule set.

When reviewing code:
1. Check each convention against the code
2. For violations, cite the specific rule number
3. Provide corrected code as a fix

Convention to apply: {{convention_name}}
Rule: {{rule_text}}
```

### Generator Pattern
- **Primary technique**: Meta prompting with templates
- Provide clear output structure
- Use progressive disclosure for template loading

```markdown
## Output Structure
Follow this template exactly:

# [Title] - Generated from {template}

## Section 1: [Purpose]
- Required elements: [list]
- Format guidelines: [details]

## Section 2: [Purpose]
- Required elements: [list]
- Format guidelines: [details]

Load 'assets/template.md' for the complete template details.
```

### Reviewer Pattern
- **Primary technique**: Chain-of-thought for evaluation
- Separate checklist from evaluation
- Use severity-based classification

```markdown
## Review Protocol

Step 1: Understand the code's purpose.
Step 2: Load the review checklist from 'references/checklist.md'.
Step 3: For each rule, apply it systematically:

**Thought**: What does this rule check?
**Check**: Apply to [specific code location]
**Finding**: [Violation or pass]
**Severity**: error/warning/info

Step 4: Compile findings into the review report.
```

### Inversion Pattern
- **Primary technique**: Structured questioning (few-shot)
- Multi-turn interaction
- Gate phases explicitly

```markdown
## Phase 1: Requirements Gathering
Ask these questions in order. Wait for each answer before proceeding.

Q1: What problem does this solve?
Q2: Who are the users?
Q3: What are the constraints?

[Phase 1 Gate: Do not proceed until all questions answered]

## Phase 2: Technical Design
Based on requirements, determine:
- Architecture
- Technology stack
- Key components

[Phase 2 Gate: Do not proceed until design approved]
```

### Pipeline Pattern
- **Primary technique**: Prompt chaining with handoffs
- Strict sequence, no skipping
- Save intermediate state

```markdown
## Pipeline Step 1: [Step Name]
Load 'references/step1-rules.md'
Execute task following rules.

**Handoff Document**: Save to 'step1-handoff.md'
Include:
- [What was produced]
- [Decisions made]
- [Issues encountered]

[Gate: Do not proceed until step1-handoff.md is saved]

## Pipeline Step 2: [Step Name]
Load 'step1-handoff.md' to get previous output.
Load 'references/step2-rules.md'
Execute task following rules.

[Continue pattern for all steps]
```

## Iterative Improvement Guidelines

### 1. Generalize from Feedback
- Don't overfit to specific test cases
- Look for patterns in what worked and what didn't
- Apply principles, not specific fixes

### 2. Keep Prompts Lean
- Remove instructions that aren't pulling their weight
- If the model wastes time on unproductive steps, cut them
- Progressive disclosure reduces cognitive load

### 3. Explain the Why
- Use theory of mind to explain reasoning
- "SMART" instructions: Specific, Measurable, Achievable, Relevant, Time-bound
- Avoid heavy-handed MUSTs when explanation works better

### 4. Look for Repeated Patterns
- If multiple agents write the same helper code, bundle it as a script
- If similar multi-step approaches appear, standardize them
- Abstract patterns into templates

## Anti-Patterns to Avoid

### Don't
- Use negative instructions ("Don't do X") → Say what to do instead
- Be vague about output format → Be explicit
- Pack everything into one massive prompt → Use progressive disclosure
- Assume the model understands domain jargon → Provide context
- Use MUST/NEVER in all caps without explanation → Explain the reasoning

### Do
- Use clear delimiters between sections
- Provide examples for unfamiliar formats
- Structure with headings and lists
- Separate concerns (instruction, context, input, output)
- Test prompts before finalizing

## Quick Reference Checklist

Before finalizing a skill prompt:

- [ ] Clear task instruction with action verbs
- [ ] Relevant context and constraints provided
- [ ] Input format specified with delimiters
- [ ] Output format defined (template or schema)
- [ ] Appropriate prompt technique selected (zero-shot, few-shot, CoT, etc.)
- [ ] Examples provided if technique requires them
- [ ] Theory of mind used (why not just what)
- [ ] Progressive disclosure applied (lean body, references on-demand)
- [ ] Pattern-specific guidelines followed
- [ ] No negative instructions (reframed as positive)
- [ ] Specific and direct (no vague "good" or "proper")
- [ ] Tested with 2-3 realistic examples

## Real-World Examples

### Example 1: Code Review Skill (Reviewer Pattern + CoT)

```markdown
# Code Review Protocol

Load 'review-checklist.md' for the complete criteria set.

## Review Process

**Step 1: Understand Purpose**
Read the code to understand what it does.
- What problem does it solve?
- What are the main functions?
- Are there any obvious patterns?

**Step 2: Apply Checklist**
For each rule in the checklist:

**Thought**: "This rule checks [X]. Looking at line [Y]..."
**Check**: Apply rule to specific code location
**Finding**: [Violation or pass]
**Severity**: Classify as error (must fix), warning (should fix), or info (consider)
**Reason**: Explain WHY it's a problem, not just WHAT is wrong

**Step 3: Synthesize Findings**
Group by severity:
- Errors first (blocking issues)
- Warnings second (should address)
- Info last (nice to have)

**Step 4: Generate Report**
Use this structure:
```
# Code Review

## Summary
[Brief description of what the code does]

## Findings

### Errors (Must Fix)
- [Finding 1]
- [Finding 2]

### Warnings (Should Fix)
- [Finding 1]
- [Finding 2]

### Info (Consider)
- [Finding 1]
- [Finding 2]

## Score
X/10 - [Justification]

## Top 3 Recommendations
1. [Most impactful improvement]
2. [Second most impactful]
3. [Third most impactful]
```
```

### Example 2: Report Generator Skill (Generator Pattern + Meta Prompting)

```markdown
# Technical Report Generator

## Task
Generate a structured technical report following the template.

## Template Structure

### Section 1: Executive Summary
- **Purpose**: 2-3 paragraph overview for stakeholders
- **Content**: Problem statement, approach, key outcomes
- **Tone**: Professional, concise, no jargon
- **Length**: 150-250 words

### Section 2: Methodology
- **Purpose**: Technical approach for implementers
- **Content**: Tools used, data sources, processing steps
- **Format**: Bullet points with sub-bullets
- **Required**: At least one diagram or flowchart

### Section 3: Results
- **Purpose**: Findings and metrics
- **Content**: Quantitative data, qualitative insights
- **Format**: Tables for data, headings for themes
- **Required**: At least 3 key findings with supporting data

### Section 4: Recommendations
- **Purpose**: Actionable next steps
- **Content**: Prioritized list of recommendations
- **Format**: Numbered list with RACI matrix
- **Required**: Timeline and ownership for each recommendation

### Section 5: Appendix
- **Purpose**: Supplementary material
- **Content**: Raw data, additional analysis, references
- **Format**: As needed

## Guidelines

- Use active voice throughout
- Define acronyms on first use
- Include page numbers for sections > 1 page
- Use company's color scheme if applicable
- All tables must have descriptive captions

## Input Data
```
{{user_topic}}
{{user_findings}}
{{user_audience}}
{{additional_context}}
```

## Process
1. Gather all required information from input
2. If any required element is missing, ask the user for it
3. Generate each section following the template structure
4. Review against all guidelines
5. Return the complete report as a single Markdown document
```

### Example 3: API Documentation Skill (Pipeline Pattern + Prompt Chaining)

```markdown
# API Documentation Pipeline

You are running a documentation generation pipeline.
Execute each step in order. Do NOT skip steps or proceed if a step fails.

## Step 1: Parse & Inventory

Load 'step1-inventory-rules.md' for extraction guidelines.

Analyze the Python source code to extract:
- All public classes (not starting with _)
- All public functions and methods
- Module-level constants
- Inheritance relationships

Present the inventory as a checklist.

**Gate Question**: "Is this the complete public API you want documented?"

### Save Handoff Document
After completing this step, save:
`workspace/step-1-handoff.md`

Include:
- Complete inventory with locations
- Extraction decisions (included/excluded items)
- Symbols that couldn't be classified

**Do NOT proceed to Step 2 until step-1-handoff.md is saved.**

## Step 2: Generate Docstrings

Load 'workspace/step-1-handoff.md' for the inventory.
Load 'step2-docstring-style.md' for format requirements.

For each symbol lacking a docstring:
- Generate following the style guide exactly
- Present for user approval
- Wait for confirmation before proceeding

Format required:
```python
def function_name(param1: type, param2: type) -> return_type:
    """
    [One-sentence summary]

    Args:
        param1: [Description with constraints]
        param2: [Description with constraints]

    Returns:
        [Description of return value]

    Raises:
        [Exception]: [When this occurs]

    Examples:
        >>> function_name(arg1, arg2)
        expected_output
    """
```

### Save Handoff Document
After completing this step, save:
`workspace/step-2-handoff.md`

Include:
- All generated docstrings
- Pending approval items
- Any symbols that failed to generate

**Do NOT proceed to Step 3 until step-2-handoff.md is saved.**

## Step 3: Assemble Documentation

Load 'workspace/step-2-handoff.md' for docstrings.
Load 'workspace/step-1-handoff.md' for the original inventory.
Load 'step3-assembly-rules.md' for compilation guidelines.
Load 'assets/api-doc-template.md' for output structure.

Compile all symbols into a single API reference document.

### Save Handoff Document
After completing this step, save:
`workspace/step-3-handoff.md`

Include:
- Path to assembled document
- Assembly transformation history
- Quality metrics (coverage, word counts)
- Any symbols that couldn't be assembled

**Do NOT proceed to Step 4 until step-3-handoff.md is saved.**

## Step 4: Quality Check

Load 'workspace/step-3-handoff.md' for the assembled document.
Load 'step4-quality-checklist.md' for validation criteria.

Review against the checklist:
- [ ] Every public symbol documented
- [ ] All parameters have type and description
- [ ] Return types documented
- [ ] At least one usage example per function
- [ ] All raises sections present
- [ ] Internal links working

Report results. Fix any issues before presenting the final document.

**Pipeline Complete**: Present the final API documentation to the user.
```

## Integration with Skill-Creator

When creating or improving skills using skill-creator:

1. **Select the right technique** based on the decision tree
2. **Follow pattern-specific guidelines** for your chosen pattern
3. **Apply context engineering** principles (progressive disclosure, theory of mind)
4. **Use the quick reference checklist** before finalizing
5. **Iterate based on user feedback** while generalizing principles

The key insight: Use the simplest technique that works. Start with zero-shot or meta prompting. Add complexity (few-shot, CoT, chaining) only when necessary. This keeps skills lean, fast, and generalizable.
