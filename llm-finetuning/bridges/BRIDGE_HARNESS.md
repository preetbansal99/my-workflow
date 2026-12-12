# Bridge: Training & Deploying Adapters for Agent Harnesses (`harness/`)

Agents running inside custom harnesses (`harness/`) often struggle with strict multi-turn tool syntax, structured diff/edit formats, loop recovery, and verification discipline. Use `llm-finetuning/` to distill and align harness-specific execution behavior without breaking harness modularity.

## Best-Fit Harness LoRAs
1. **Tool Grammar & Parallel Call Adapter (SFT):** Train on sanitized multi-turn trajectories captured from strong teacher runs (every `tool_call` schema-checked via `validate_dataset.py`).
2. **RLVR Patch/Command Adapter (`rl-alignment/`):** Train via Dr. GRPO / DAPO + `prime-verifiers` where reward = sandboxed pytest/ruff/build pass rate + zero forbidden tool calls.
3. **Compaction & Summarization Adapter (3B–4B):** Distill long-session compaction prompts into an ultra-fast local MLX (`apple-mlx/`) or FP8 vLLM adapter (`eval-quant-serve/`).

## Integration Checklist
- Lock the exact harness system prompt + tool definitions in `tokenizer.chat_template` with `{% generation %}` tags before SFT.
- Keep environment tools and sandbox policy checks in `harness/` (`SANDBOX_AND_SECURITY_SPEC.md`); NEVER assume model alignment replaces OS/container sandboxing.
- Serve harness adapters via multi-LoRA vLLM (`--enable-prefix-caching`) or local `oMLX` / `vllm-mlx` so `harness/` calls an ordinary OpenAI-compatible `base_url` without harness code lock-in.
- Feed verifier-rejected rollouts back into trajectory-gated eval suites (`EVALS_AND_EVOLVE_SPEC.md`) + golden regression buckets.
