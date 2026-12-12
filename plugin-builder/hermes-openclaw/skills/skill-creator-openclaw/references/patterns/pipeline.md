# Pipeline Pattern Reference

The Pipeline pattern defines a sequential workflow where each step must complete before the next begins, with explicit gate conditions preventing the agent from skipping validation.

## When to Use This Pattern

Use Pipeline when:
- The task has multiple ordered steps
- Sequence integrity is non-negotiable
- You need human review at intermediate stages
- Skip or re-order steps would break the process

## Structure

```
skill-name/
├── SKILL.md
├── assets/
│   └── [output-templates].md  # Output templates for various steps
├── references/
│   ├── [checklist].md  # Evaluation criteria for validation steps
│   └── [guidelines].md  # Style guides or conventions
└── scripts/
    └── [helper].py  # Optional: deterministic/repetitive code
```

## Key Principles

1. **Strict Sequence**: Execute steps in order, no skipping
2. **Explicit Gates**: Hard gates prevent proceeding until user confirms
3. **Progressive Resource Loading**: Load files only when needed, not all at once
4. **Fail-Fast**: If a step fails, stop the pipeline

## Gate Conditions

Use explicit gating language for checkpoints:

✅ **Good gates:**
- "Do NOT proceed to Step 3 until the user confirms"
- "Wait for user approval before continuing"
- "Gate: User must confirm [X] before [Y]"

❌ **Weak gates:**
- "You can move to the next step"
- "Consider continuing if things look good"

## SKILL.md Template

```markdown
---
name: workflow-pipeline
description: Executes a [task] through a [N]-step pipeline. Use when [context].
metadata:
  pattern: pipeline
  steps: "[N]"
---
You are running a [task] pipeline. Execute each step in order. Do NOT skip steps or proceed if a step fails.

## Step 1 — [Step Name]
[Instructions for this step]
[Gate condition if applicable]

## Step 2 — [Step Name]
[Instructions for this step]
[Gate condition if applicable]

## Step 3 — [Step Name]
[Instructions for this step]
[Gate condition if applicable]

[Continue for all steps]
```

## Example: Documentation Pipeline

### Complete Implementation with Split References

```markdown
# skills/doc-pipeline/SKILL.md
---
name: doc-pipeline
description: Generates API documentation from Python source code through a multi-step pipeline. Use when the user asks to document a module, generate API docs, or create documentation from code.
metadata:
  pattern: pipeline
  steps: "4"
---
You are running a documentation generation pipeline. Execute each step in order. Do NOT skip steps or proceed if a step fails.

## Step 1 — Parse & Inventory
Load 'references/step1-inventory-rules.md' for extraction guidelines.
Analyze the user's Python code to extract all public classes, functions, and constants. Present the inventory as a checklist. Ask: "Is this the complete public API you want documented?"

## Step 2 — Generate Docstrings
Load 'references/step2-docstring-style.md' for the required format.
For each function lacking a docstring:
- Generate a docstring following the style guide exactly
- Present each generated docstring for user approval
Do NOT proceed to Step 3 until the user confirms.

## Step 3 — Assemble Documentation
Load 'references/step3-assembly-rules.md' for compilation guidelines.
Load 'assets/api-doc-template.md' for the output structure. Compile all classes, functions, and docstrings into a single API reference document.

## Step 4 — Quality Check
Load 'references/step4-quality-checklist.md' for validation criteria.
Review against the checklist:
- Every public symbol documented
- Every parameter has a type and description
- At least one usage example per function
Report results. Fix issues before presenting the final document.
```

### Directory Structure

```
doc-pipeline/
├── SKILL.md
├── assets/
│   └── api-doc-template.md
└── references/
    ├── step1-inventory-rules.md      # Only loaded in Step 1
    ├── step2-docstring-style.md      # Only loaded in Step 2
    ├── step3-assembly-rules.md     # Only loaded in Step 3
    └── step4-quality-checklist.md   # Only loaded in Step 4
```

### Split Reference Files

**references/step1-inventory-rules.md** (~50 lines):
- What counts as "public" API
- How to extract class hierarchies
- How to identify decorators and metadata

**references/step2-docstring-style.md** (~80 lines):
- Google/NumPy/PEP 257 docstring format
- Required sections (Args, Returns, Raises, Examples)
- Parameter documentation standards

**references/step3-assembly-rules.md** (~60 lines):
- Symbol ordering (classes → functions → constants)
- How to handle inherited members
- Cross-referencing between related symbols

**references/step4-quality-checklist.md** (~70 lines):
- Completeness checks
- Documentation quality standards
- Example requirement verification

### Token Savings Analysis

**Without splitting** (loading all references in Step 1):
- Step 1: ~260 tokens (all references loaded)
- Step 2: ~260 tokens (still in context)
- Step 3: ~260 tokens (still in context)
- Step 4: ~260 tokens (still in context)
- **Total: ~1,040 tokens**

**With splitting** (loading per-step):
- Step 1: ~50 tokens (step1-inventory-rules.md only)
- Step 2: ~130 tokens (step2-docstring-style.md added)
- Step 3: ~190 tokens (step3-assembly-rules.md added)
- Step 4: ~260 tokens (step4-quality-checklist.md added)
- **Total: ~260 tokens**

**Savings: 75% fewer tokens** through progressive loading.

## Step Design Guidelines

### Good Steps

✅ Clear, single-purpose steps
✅ Each step produces tangible output
✅ Logical dependencies (step 2 depends on step 1 output)
✅ Gates at critical validation points

### Bad Steps

✗ Multiple unrelated tasks in one step
✗ Steps without clear output
✗ Circular dependencies
✗ Gates at every single point (over-constraining)

## Progressive Resource Loading

### Why Split References?

Loading all reference files upfront wastes context tokens and can overwhelm the agent with irrelevant information. For Pipeline skills, different steps often need different knowledge:

- **Step 1** might need inventory rules
- **Step 2** might need generation guidelines
- **Step 3** might need assembly templates
- **Step 4** might need quality checklists

Loading everything at Step 1 means Step 4's checklist is wasting tokens through Steps 1-3.

### Reference Organization

Organize references by step for clean context:

```
skill-name/
├── SKILL.md
├── assets/
│   ├── step2-template.md
│   └── step3-template.md
└── references/
    ├── step1-inventory-rules.md
    ├── step2-generation-guide.md
    ├── step3-assembly-rules.md
    └── step4-quality-checklist.md
```

### Loading Pattern

Load references only at the step that needs them:

```markdown
## Step 1 — Parse & Inventory
# Load only what Step 1 needs
Load 'references/step1-inventory-rules.md' for extraction rules.
Analyze the user's code to extract all public symbols.

## Step 2 — Generate Content
# Load only what Step 2 needs
Load 'references/step2-generation-guide.md' for generation guidelines.
Load 'assets/step2-template.md' for output structure.
Generate content following the guide.

## Step 3 — Assemble & Format
# Load only what Step 3 needs
Load 'references/step3-assembly-rules.md' for assembly rules.
Load 'assets/step3-template.md' for final format.
Assemble the content into the final document.

## Step 4 — Quality Check
# Load only what Step 4 needs
Load 'references/step4-quality-checklist.md' for validation criteria.
Review the assembled document against the checklist.
```

### Benefits

✅ **Context Efficiency**: Each step only has relevant context
✅ **Token Savings**: 60-80% fewer tokens than loading all upfront
✅ **Better Focus**: Agent isn't distracted by future-step content
✅ **Scalable Loading**: Can skip loading if previous step fails

### When NOT to Split

Keep a single reference file when:
- All steps use the same conventions (e.g., consistent coding standards)
- The reference is small (<100 lines)
- The content is genuinely needed in every step
- Splitting would create redundancy between files

### Complete Example

See the detailed Documentation Pipeline example below for a real-world implementation of split references.

## Step Handoff Documentation

### Why Handoff Documents Are Critical

Pipeline steps cannot rely on conversation context for data passing because:

1. **Context Loss**: Agent may lose track of context between steps
2. **Token Limits**: Context window may not retain all information
3. **Recovery Needs**: If a step fails, must restart without previous context
4. **Verification**: User needs to see what was produced before approving next step
5. **Audit Trail**: Complete record of what each step produced

**Never assume context persists between steps. Always document.**

### Handoff Document Format

Each step (except the last) MUST produce a handoff document saved to workspace:

```markdown
# Step N Handoff Document

Generated on: [Timestamp]
Step: [Step Name]
Status: [completed/partial/failed]

## Outputs Produced

[Complete list of what this step produced]

## Data for Next Step

[All data the next step needs]

## Validation Results

[If this step had validation, include results]

## Issues Encountered

[Any issues that need user attention]

## Next Step Requirements

[What the next step must do with this output]
```

### Handoff Content Requirements

#### For Analysis Steps

Include in handoff:
- **Complete extraction results** (all items found, not just summary)
- **Processing decisions** (why items were categorized, excluded, or modified)
- **Intermediate artifacts** (temporary files, generated lists, metadata)
- **State variables** (any counters, flags, or state tracked)

Example:
```markdown
## Data for Next Step

### Public API Inventory

| Symbol | Type | Location | Docstring |
|-------|------|----------|-----------|
| UserService | Class | user/service.py | ✅ Complete |
| getUser | Function | user/service.py:45 | ✅ Missing |
| MAX_RETRIES | Constant | user/config.py | N/A |

### Processing Decisions
- Excluded 3 test functions (prefixed with `test_`)
- Merged 2 overloaded methods (showed as one entry)
- Flagged 5 functions as deprecated for user review
```

#### For Generation Steps

Include in handoff:
- **All generated content** (not just what's shown to user)
- **Generation decisions** (why format A was chosen over B)
- **Rejected alternatives** (options considered but not used)
- **Pending validation items** (items user approved or needs to approve)

Example:
```markdown
## Outputs Produced

- Generated 12 docstrings for UserService class
- Generated 8 docstrings for module-level functions
- Created 3 docstrings that need user approval (marked below)

## Data for Next Step

### Generated Docstrings (All)

**UserService.getUser:**
```python
def getUser(user_id: int) -> User | None:
    """Retrieve a user by their ID.

    Args:
        user_id: The unique identifier of the user to retrieve.

    Returns:
        The User object if found, None otherwise.

    Raises:
        ValueError: If user_id is negative.
    """
```

[... remaining docstrings ...]

### Pending User Approval

These docstrings need approval before assembly:
1. `UserService.deleteUser()` - Complex, 3 alternatives generated
2. `UserService.batchUpdate()` - Large function, 2 alternatives
3. `user/config.py:validate_config()` - Cross-module function

### Generation Decisions

- Used Google style guide (NumPy style rejected due to complexity)
- Included Examples section for all functions >20 lines
- Added "Thread Safety" notes to 3 async functions
```

#### For Assembly/Processing Steps

Include in handoff:
- **Complete assembled artifacts** (final or intermediate)
- **Transformation history** (how input became output)
- **Quality metrics** (word counts, coverage stats, etc.)
- **Assembly errors** (items that couldn't be assembled, why)

Example:
```markdown
## Outputs Produced

- Assembled API reference document: `docs/api-reference.md`
- Generated table of contents
- Created cross-reference links (47 internal links)

## Data for Next Step

### Assembly Transformation History

**Input → Output mapping:**
- 15 classes → 15 class sections
- 28 functions → 28 function sections
- 8 constants → constants table
- 7 docstrings → merged into class descriptions

### Quality Metrics

- Total documentation: 5,842 words
- Functions with examples: 22/28 (78.6%)
- Cross-references: 47 links created
- Average docstring length: 156 words

### Assembly Issues

**2 items could not be assembled:**
1. `LegacyAPI.getAuthToken()` - No return type annotation
   → Reason: Function signature incomplete, needs type hint
2. `Constants.INTERNAL_ENDPOINT` - Value is `None`
   → Reason: Constant has no actual value

**These items excluded from final document and listed in Issues Encountered.**
```

#### For Validation Steps

Include in handoff:
- **Complete validation results** (pass/fail for every check)
- **Severity breakdown** (errors, warnings, info items)
- **Remediation issues** (problems that prevent proceeding)
- **Quality scores** (overall and per-category)

Example:
```markdown
## Validation Results

### Pass/Fail Summary

| Category | Total | Pass | Fail | Pass Rate |
|----------|-------|------|------|-----------|
| Completeness | 3 | 2 | 1 | 66.7% |
| Parameter Docs | 15 | 14 | 1 | 93.3% |
| Return Docs | 8 | 8 | 0 | 100% |
| Examples | 12 | 9 | 3 | 75.0% |
| **Overall** | **38** | **33** | **5** | **86.8%** |

### Errors (Severity: Error - Must Fix)

1. **Completeness**: Constant `INTERNAL_API_KEY` not documented
   - Location: constants section
   - Required: True
   - Action: Add documentation or exclude constant

2. **Parameter Docs**: `UserService.deleteUser()` parameter `cascade` missing type
   - Location: `deleteUser()` docstring, Args section
   - Required: True
   - Action: Add type annotation to docstring

### Warnings (Severity: Warning - Should Fix)

1. **Examples**: 3 functions have no edge case examples
   - Functions: `getUser()`, `createUser()`, `deleteUser()`
   - Impact: Reduced documentation quality
   - Recommendation: Add examples for empty input, error cases

[... remaining warnings ...]

### Remediation Issues

**Must fix before proceeding:**
- 2 errors (see above) block final documentation
- If errors not fixed, documentation will be incomplete

**Should fix (recommended but not blocking):**
- 3 warnings improve quality but don't block
- Can proceed to next iteration with warnings remaining
```

### SKILL.md Implementation Pattern

Each step in the Pipeline skill must explicitly save a handoff document:

```markdown
## Step 1 — [Step Name]
[Step instructions...]

### Save Handoff Document
After completing this step, save a handoff document as:
`workspace/step-1-handoff.md`

Include in the handoff:
- Complete outputs produced
- All data the next step needs
- Any decisions or validation results
- Issues that require attention

**Do NOT proceed to Step 2 until the handoff document is saved.**
```

For subsequent steps, load the previous handoff:

```markdown
## Step 2 — [Step Name]
Load 'workspace/step-1-handoff.md' to get outputs from Step 1.
[Step instructions using data from handoff...]

### Save Handoff Document
After completing this step, save a handoff document as:
`workspace/step-2-handoff.md`

[... same requirements ...]
```

### Handoff Document Template

Include a template in `assets/handoff-template.md`:

```markdown
# Step {N} Handoff Document

Generated on: {TIMESTAMP}
Step: {STEP_NAME}
Status: completed

## Outputs Produced

[List all outputs produced by this step]

## Data for Next Step

[All data the next step requires - complete, not summarized]

## Processing Decisions

[Any decisions made during this step and why]

## Validation Results

[If applicable, complete validation results]

## Issues Encountered

[Any issues or problems that need user attention]

## Next Step Requirements

[What the next step must do with this output]

---
Generated by {SKILL_NAME} pipeline
```

### Best Practices

✅ **Completeness**: Handoff must include ALL data, not just what user sees
✅ **Self-contained**: Next step must work using only handoff, no context needed
✅ **Timestamps**: Include generation timestamp for each handoff
✅ **Validation**: Validate handoff completeness before saving (checklists in SKILL.md)
✅ **Persistence**: Save as actual file, don't just describe what to save

❌ **Don't rely on context**: Never assume previous step data is available in conversation
❌ **Don't summarize**: Handoff needs complete data, not summaries or excerpts
❌ **Don't skip**: Every step (except last) must produce a handoff
❌ **Don't combine**: Don't merge multiple steps' data into one document

### Error Recovery

If a step fails or needs to restart:

1. **Load previous handoffs** to understand what was produced
2. **Restart from failed step** using handoff data as input
3. **Don't assume context** - the agent's memory is clean
4. **Verify handoff integrity** - confirm files exist and are complete

Example recovery instruction in SKILL.md:
```markdown
## Step 3 — Assemble Documentation

**If this step was interrupted:**
1. Load 'workspace/step-2-handoff.md' to get generated docstrings
2. Load 'workspace/step-1-handoff.md' to get original inventory
3. Verify that all required data is present
4. Proceed with assembly using handoff data
5. Generate a NEW handoff document (don't append to old one)
```

## Pipeline Types

### 1. Analysis Pipeline
Purpose: Transform input through analysis stages
Example: Code → inventory → annotate → quality-check → output

### 2. Generation Pipeline
Purpose: Create output with validation at each stage
Example: Requirements → draft → review → revise → finalize

### 3. Processing Pipeline
Purpose: Process data through transformation stages
Example: Raw → clean → transform → validate → output

### 4. Hybrid Pipeline
Combines multiple types with intermediate validation

## Gate Strategy

### Where to Place Gates

✅ **Critical validation points**:
- After generating content that needs human review
- Before irreversible actions
- At major phase boundaries

❌ **Don't gate everywhere**:
- Gates add friction
- Too many gates frustrate users
- Gate at meaningful checkpoints only

### Gate Best Practices

- Explain what the gate is protecting
- Make the action for proceeding clear
- Provide context for the decision

## Error Handling

```markdown
## Step 3 — Assemble Documentation
Load 'assets/api-doc-template.md'. Compile all classes and functions into a single API reference document.

**If compilation fails:**
1. Report the specific error
2. Show which items failed to compile
3. Ask user how to proceed
4. Do NOT proceed to Step 4 until resolved
```

## Scripts in Pipelines

Use `scripts/` for:
- Repetitive tasks that shouldn't be reinvented each run
- Deterministic transformations
- Validation logic that needs to be consistent

```bash
# scripts/validate-api.py
python3 -m validate_api --input $1 --schema api-schema.json
```

Load in SKILL.md when needed:
```markdown
## Step 4 — Quality Check
Run validation script:
```bash
scripts/validate-api.py docs/api-reference.md
```
```

## Composition Opportunities

- **Pipeline + Reviewer**: End pipeline with a Reviewer step for quality gate
- **Pipeline + Tool Wrapper**: Use Tool Wrapper knowledge within pipeline steps
- **Pipeline + Generator**: Generate content, then Pipeline for review/assembly

## Common Mistakes to Avoid

- ❌ Weak or missing gate language
- ❌ Loading all resources upfront (not progressive)
- ❌ Steps with multiple purposes
- ❌ Proceeding when steps fail
- ❌ Unclear dependencies between steps
- ❌ Gates at every minor point (over-constraining)
