# Skill Creator Tool Library

This reference file describes the available tool wrappers in the skill-creator skill, their purpose, and when to use them.

---

## Tool Wrappers Overview

Tool wrappers encapsulate common workflows and utilities into reusable components. Each tool wrapper can be invoked independently or as part of a larger pipeline.

---

## Benchmark Tools

### `run_eval.py`

**Purpose**: Run skill triggering evals using OpenClaw agent CLI

**When to use**:
- Testing whether a skill description triggers correctly
- Evaluating skill triggering accuracy
- During description optimization loops

**Key features**:
- Runs queries via `openclaw agent` with JSON output
- Parses session files to detect skill invocations
- Calculates trigger rates (precision, recall, accuracy)

**Usage example**:
```bash
python -m scripts.run_eval \
  --eval-set evals/evals_example.json \
  --skill-path /path/to/skill
  --agent-id main
  --timeout 60
```

**Note**: Runs queries sequentially (OpenClaw CLI limitation).

---

## Evaluation Tools

### `aggregate_benchmark.py`

**Purpose**: Aggregate individual run results into summary statistics

**When to use**:
- After completing benchmark runs
- Before generating review viewer
- When analyzing performance across multiple configurations

**Key features**:
- Calculates mean, stddev, min, max for metrics
- Computes deltas between configurations
- Generates both JSON and Markdown reports

**Usage example**:
```bash
python -m scripts.aggregate_benchmark \
  <workspace>/iteration-1 \
  --skill-name "my-skill"
```

---

### `improve_description.py`

**Purpose**: Improve skill description using OpenClaw agent CLI

**When to use**:
- When skill has failed trigger/false trigger issues
- After running evals that show poor trigger rates
- During iterative description optimization

**Key features**:
- Uses `openclaw agent` to analyze failures and suggest improvements
- Analyzes failed triggers and false triggers
- Generates generalized improvements (not overfitting)
- Enforces 1024-character hard limit

**Usage example**:
```bash
python -m scripts.improve_description \
  --eval-results results.json \
  --skill-path /path/to/skill \
  --agent-id main \
  --log-dir logs/improvements
```

**Note**: Uses `openclaw agent` CLI for analysis.

---

## Utility Tools

### `package_skill.py`

**Purpose**: Package a skill directory into .skill file

**When to use**:
- Skill is complete and ready for distribution
- User wants to install a skill
- After all testing and evaluation

**Key features**:
- Validates skill structure
- Bundles all resources
- Creates installable .skill file

### `quick_validate.py`

**Purpose**: Quick validation of skill structure

**When to use**:
- Before packaging skill
- Early in development to catch errors
- During iterative skill edits

**Key features**:
- Checks SKILL.md format
- Validates required fields
- Reports errors quickly

---

## Reviewer Tools

### `generate_review.py`

**Purpose**: Launch HTML viewer for reviewing benchmark results

**When to use**:
- After grading is complete
- Before making improvement decisions
- When user needs to review qualitative outputs

**Key features**:
- Side-by-side comparison
- Qualitative + quantitative tabs
- Supports static output for headless environments

**Usage example**:
```bash
python eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name "my-skill" \
  --benchmark <workspace>/iteration-1/benchmark.json
```

---

## Tool Wrapper Selection Guide

| Task | Use This Tool |
|-------|---------------|
| Test skill triggering | `run_eval.py` |
| Improve poor trigger rate | `improve_description.py` |
| Analyze benchmark results | `aggregate_benchmark.py` |
| Prepare for distribution | `package_skill.py` |
| Quick validation | `quick_validate.py` |
| User review | `generate_review.py` |

---

## Integration with Skill Instructions (Current Environment)

When using skill-creator skill, these tools are invoked at appropriate stages:

1. **Capture Intent** → No tools needed
2. **Write SKILL.md** → Optionally use `quick_validate.py`
3. **Create Test Cases** → No tools needed
4. **Run Test Cases** → Use `run_eval.py`
5. **Grade Results** → Spawn grader subagent
6. **Aggregate Benchmark** → Use `aggregate_benchmark.py`
7. **Launch Viewer** → Use `generate_review.py`
8. **Improve Skill** → Use `improve_description.py`
9. **Package Skill** → Use `package_skill.py`

---

## Tool Wrapper Benefits

- **Reusability**: Each tool can be used independently or in pipelines
- **Composability**: Tools can be chained together (e.g., `run_eval.py` → `aggregate_benchmark.py`)
- **Encapsulation**: Complex workflows are hidden behind simple CLI interfaces
- **Testing**: Each tool can be tested in isolation
- **Maintenance**: Bugs can be fixed without affecting other tools

---

## Progressive Disclosure

This file is loaded on-demand. Read it only when:
- Deciding which tool to use
- Understanding tool parameters
- Debugging tool behavior

Do NOT load this file for:
- Simple skill creation tasks
- When user is just brainstorming
- When not working with tools directly
