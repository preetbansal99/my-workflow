# Standardized Templates for Skill Creation

This directory contains templates for generating consistent skill artifacts.

---

## Template System Overview

The Generator pattern uses templates + style guides to produce standardized outputs. Each template is designed to be:
- **Consistent**: Same format across all skills
- **Fillable**: Clear placeholders for customization
- **Validated**: Pre-checked for common errors

---

## Template Usage

### When to Use Templates

Templates are used when:
- Creating a new SKILL.md from scratch
- Generating eval prompts for test cases
- Creating benchmark configurations
- Writing quality assessment reports

### How to Use

1. Select the appropriate template for your task
2. Replace placeholders (marked with `{placeholder}`)
3. Follow the style guide in each template
4. Validate against the constraints specified

---

## Available Templates

### `skill-template.md`

**Purpose**: Standard SKILL.md structure

**When to use**:
- Creating a new skill
- Restructuring an existing skill
- Ensuring consistent format across skills

**Placeholders**:
- `{skill_name}`: Skill identifier (kebab-case)
- `{description}`: 100-200 word triggering description
- `{category}`: Optional category classification
- `{sections}`: Custom skill sections

---

### `eval-prompt-template.md`

**Purpose**: Standard format for test case prompts

**When to use**:
- Writing eval cases for skill testing
- Creating example prompts for documentation
- Standardizing test prompts across multiple skills

**Placeholders**:
- `{task_description}`: What the user wants to accomplish
- `{context}`: Background information (files, environment, etc.)
- `{constraints}`: Any limitations or requirements

---

### `benchmark-config-template.json`

**Purpose**: Standard benchmark configuration

**When to use**:
- Setting up skill benchmarks
- Comparing skill versions
- Standardizing evaluation criteria

**Fields**:
- Model selection
- Evaluation parameters
- Pass/fail criteria

---

## Template Style Guide

### Naming Conventions

**Skill names**: Use kebab-case, lowercase, descriptive
- ✅ `pdf-extractor`, `api-doc-generator`, `code-reviewer`
- ❌ `PDFTool`, `ApiGen`, `code_review`

**Placeholders**: Use `{descriptive_name}` format
- ✅ `{skill_name}`, `{expected_output}`, `{files_needed}`
- ❌ `{name}`, `{output}`, `{stuff}`

### Content Guidelines

**Description fields**: 100-200 words maximum
- Focus on user intent, not implementation
- Use imperative phrasing ("Use this skill for...")
- Include triggering keywords naturally

**Instructions**: Clear, step-by-step, explicit
- ✅ "Read the file at `{path}`, extract..."
- ❌ "Process the file appropriately"

**Examples**: Concrete, realistic, edge-case covering
- ✅ Include file paths, error conditions, partial outputs
- ❌ Vague "example", "test case"

---

## Template Validation Checklist

Before using a template, ensure:

- [ ] All placeholders are documented
- [ ] Constraints are clearly stated
- [ ] Examples are realistic
- [ ] Style guide is followed
- [ ] Template is version-controlled

---

## Extending Templates

To add a new template:

1. Place in `templates/` directory
2. Follow naming convention: `{purpose}-template.{ext}`
3. Document placeholders in this README
4. Update this table of contents
5. Validate with `quick_validate.py` if applicable

---

## Generator Pattern Benefits

- **Consistency**: All skills follow same structure
- **Efficiency**: Don't reinvent format for each skill
- **Quality**: Validated templates reduce errors
- **Maintainability**: Update template once, applies everywhere
- **Standardization**: Easier to compare and review skills

---

## Progressive Disclosure

This directory is loaded on-demand. Read it only when:
- Creating a new skill or skill component
- Generating standardized outputs
- Referencing template formats

Do NOT load this file for:
- Simple skill edits
- When user provides own format
- During execution (not creation)
