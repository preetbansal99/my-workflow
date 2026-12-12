---
# Eval Prompt Template

**Purpose**: {purpose_of_eval}
**Expected Outcome**: {what_success_looks_like}

---

## Task Description

{task_description}

This should result in:
- {result_criterion_1}
- {result_criterion_2}
- {result_criterion_3}

---

## Context

### Files Available

{list_files_or_none}

### Environment

{describe_environment_if_relevant}

### Constraints

- {constraint_1}
- {constraint_2}
- {constraint_3}

---

## Success Criteria

This eval passes if:
1. {criterion_1}: {how_to_verify}
2. {criterion_2}: {how_to_verify}
3. {criterion_3}: {how_to_verify}

---

## Expected Output Format

The output should be in this format:

```{format_type}
{output_example}
```

---

## Edge Cases to Consider

- {edge_case_1}: How skill should handle
- {edge_case_2}: Alternative valid approaches
- {edge_case_3}: Failure mode expectations

---

## Files (if any)

{file_list_or_none}

For each file:
- `{file_name}`: {purpose}

---

## Notes for Evaluator

{special_instructions_for_grading}

---

## Example

Input:
```
{example_input}
```

Expected Output:
```
{example_output}
```
