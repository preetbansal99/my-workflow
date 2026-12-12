# Skill Creator

A comprehensive toolkit for creating, testing, optimizing, and managing skills in the OpenClaw environment.

## Quick Start

```bash
# Create a new skill
cd /path/to/your-workspace
skill-creator

# Run skill evaluation
python -m scripts.run_eval \
  --eval-set evals/evals_example.json \
  --skill-path /path/to/skill-creator \
  --agent-id your-agent

# Improve skill description
python -m scripts.improve_description \
  --eval-results results.json \
  --skill-path /path/to/skill-creator \
  --agent-id your-agent

# Generate HTML report
python -m scripts.generate_report <workspace>
```

## Overview

**Skill Creator** is a powerful toolkit that helps you:

- **Create skills** from scratch or edit existing ones
- **Test skill triggering** with comprehensive evaluation framework
- **Optimize descriptions** using programmatic agent-based improvement
- **Benchmark performance** with variance analysis and comparison
- **Generate reports** with HTML viewer for qualitative analysis
- **Package skills** for distribution

## Key Features

### OpenClaw Integration

All evaluation and optimization tools are now fully adapted for the OpenClaw environment:

- **`run_eval.py`** - Uses `openclaw agent --json` to run test queries
- **`improve_description.py`** - Uses OpenClaw agent to analyze failures and suggest improvements
- **`generate_report.py`** - Generic HTML report generator
- **Session file parsing** - Detects skill invocations via JSONL session files
- **No platform dependencies** - Works directly with OpenClaw CLI

### Comprehensive Toolset

| Tool | Purpose |
|-------|----------|
| `run_eval.py` | Test skill triggering accuracy |
| `improve_description.py` | Optimize skill descriptions programmatically |
| `generate_report.py` | Generate HTML reports from eval results |
| `package_skill.py` | Package skills for distribution |
| `quick_validate.py` | Quick validation before packaging |
| `test_skill.sh` | Single query testing |
| `batch_test_skill.sh` | Batch testing from JSON files |

### Documentation

| Resource | Description |
|----------|-------------|
| `SKILL.md` | Main skill documentation |
| `tool-library.md` | Tool usage guide |
| `schemas.md` | JSON schemas for evals |
| `TESTING.md` | Comprehensive testing guide |

## Workflow

1. **Capture Intent** - What does the user want to accomplish?
2. **Write SKILL.md** - Create the skill structure
3. **Create Test Cases** - Define evals in `evals/evals_example.json`
4. **Run Tests** - Use `run_eval.py` to evaluate
5. **Review Results** - Use `generate_review.py` or analyze manually
6. **Improve** - Use `improve_description.py` if trigger rate is low
7. **Package** - Use `package_skill.py` to create distributable skill

## Tool-Specific Guides

### Evaluation Tools

- [run_eval.py](references/tool-library.md#run_evalpy) - Run skill triggering evals
  - `--eval-set`: Path to eval JSON
  - `--skill-path`: Path to skill directory
  - `--agent-id`: OpenClaw agent ID (default: suchi)
  - `--runs-per-query`: Number of runs per query (default: 1)
  - `--timeout`: Timeout per query in seconds (default: 60)

- [improve_description.py](references/tool-library.md#improve_descriptionpy) - Improve skill descriptions
  - `--eval-results`: Path to eval results JSON
  - `--agent-id`: OpenClaw agent ID (default: suchi)
  - `--log-dir`: Directory to save iteration logs

### Testing Scripts

- [test_skill.sh](scripts/test_skill.sh) - Single query testing
- [batch_test_skill.sh](scripts/batch_test_skill.sh) - Batch testing from JSON

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for contribution guidelines.

## License

See [LICENSE.txt](LICENSE.txt) for license information.

## Related Resources

- [Prompt Optimization Framework](prompt-optimization-framework.md) - Advanced prompt engineering techniques
- [Tool Library](references/tool-library.md) - Complete tool reference guide
- [Schemas](references/schemas.md) - JSON schema definitions
