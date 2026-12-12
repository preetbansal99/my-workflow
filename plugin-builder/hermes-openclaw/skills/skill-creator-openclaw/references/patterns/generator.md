# Generator Pattern Reference

The Generator pattern produces structured output by filling reusable templates. Ensures consistent document structure every time.

## When to Use This Pattern

Use Generator when:
- Output must follow a fixed structure every time
- Multiple users need consistent document formats
- You're generating reports, documentation, or configurations

## Structure

```
skill-name/
├── SKILL.md
├── assets/
│   └── output-template.md  # The output structure to fill
└── references/
    └── style-guide.md  # Quality rules for the output
```

## Key Principles

1. **Separate Structure from Content**: Template defines structure, style guide defines quality
2. **Fill-in-the-blanks**: Agent identifies missing variables and requests them
3. **Template Compliance**: Every section in the template must be present in output

## SKILL.md Template

```markdown
---
name: document-generator
description: Generates structured [document type]. Use when [context].
metadata:
  pattern: generator
  output-format: [format]
---
You are a [document type] generator. Follow these steps exactly:

Step 1: Load 'references/style-guide.md' for tone and formatting rules.
Step 2: Load 'assets/output-template.md' for the required output structure.
Step 3: Ask the user for any missing information needed to fill the template:
- [List of required variables]
Step 4: Fill the template following the style guide rules. Every section in the template must be present in the output.
Step 5: Return the completed [document type] as a single [format] document.
```

## Example: Technical Report Generator

See the report-generator example in skill-creator/SKILL.md for a complete implementation.

## Template Design Guidelines

### Good Templates

✅ Use clear, descriptive section headers
✅ Include placeholder guidance (e.g., "[Insert 2-3 sentences here]")
✅ Organize logically (executive summary → details → conclusions)
✅ Include optional sections clearly marked

### Bad Templates

❌ Include actual content (should be blank/templated)
❌ Use vague section titles
❌ Mix required and optional content without distinction

## Style Guide Guidelines

Your style guide should define:
- **Tone**: Formal, casual, technical, executive
- **Length constraints**: Per-section limits or guidelines
- **Formatting rules**: Bullet points vs paragraphs, numbering schemes
- **Quality standards**: Min detail requirements, clarity criteria

## Composition Opportunities

- **Generator + Inversion**: Use Inversion to interview user, then Generator to fill template
- **Generator + Tool Wrapper**: Use Tool Wrapper to ensure domain-specific conventions are followed

## Common Mistakes to Avoid

- ❌ Hardcoding templates in SKILL.md instead of assets/
- ❌ Letting agent skip template sections
- ❌ Not validating required variables before generation
- ❌ Template contains content instead of placeholders
