---
name: axolotl-official
description: Official Axolotl developer workflow and agent docs reference (config-schema, agent-docs, debug preprocessing).
---

# Axolotl Official Agent Reference

See [AGENTS.md](./AGENTS.md) in this folder for full upstream guidance.

## Key 2026 Agent Commands
- `axolotl agent-docs` — print agent-optimized Axolotl docs bundled with the installed package.
- `axolotl agent-docs sft` / `axolotl agent-docs grpo` — topic-specific config & loss-masking reference.
- `axolotl config-schema` — dump the exact JSON schema for validating YAML configs before launching GPUs.
- `axolotl preprocess config.yaml --debug` — inspect exact rendered tokens and label masking (`-100` vs supervised tokens) before training.
- `axolotl train config.yaml` — launch training (FSDP2 / DeepSpeed / single GPU).

## Guardrails
- Always validate `assistant_only_loss` / `train_on_inputs: false` with `axolotl preprocess config.yaml --debug` before multi-hour runs.
- Pair configs with `data-sft/templates/axolotl-sft-fsdp2.yaml`.
