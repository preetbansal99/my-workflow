# Rule 01 — Stage 0 Escalation Ladder & 2026 Blocklist

## 1. Escalation Gate (No Fine-Tuning Without Proof)
Before writing any training config, verify and document in `PROJECT_BRAIN.md`:
1. **Prompting & Structured Decoding Baseline:** Have you tested frontier/small base models with strict system instructions, few-shot examples, and JSON Schema / CFG constrained decoding?
2. **Context & Tool Engineering:** Have you tuned tool descriptions, few-shot tool examples, and compaction?
3. **Hybrid RAG Check:** If the gap is domain knowledge, stale facts, policies, or long-tail documents, use Hybrid RAG (`BM25 + dense + reranker` via `bridges/BRIDGE_CHATBOT.md`)—NOT SFT.
4. **Fine-Tune Justification (Pass criteria):** Proceed to LoRA/QLoRA SFT only when behavioral gap persists (e.g., strict tone/format fidelity, specialized DSL/tool grammar, latency/cost distillation from teacher to 3B–14B student, or multi-step RLVR reasoning).
5. **Alignment Choice:** Use **RLVR** (Dr. GRPO / DAPO / GSPO with verifiable unit/compiler/schema checks) for reasoning, code, SQL, and tool-use; use offline **DPO / SimPO / ORPO** only when preferences cannot be programmatically verified.

## 2. Mandatory 2026 Tooling Blocklist
NEVER vendor, import, configure, or suggest any deprecated/archived tool below. If found in an existing project, stop and replace it with the approved 2026 replacement before continuing.

| Banned (2026 Blocklist) | Why Banned | Approved 2026 Replacement |
| :--- | :--- | :--- |
| `AutoAWQ`, `AutoGPTQ` | Deprecated / unmaintained quantizers | `llm-compressor` (FP8, NVFP4, W4A16-GPTQ), `llama.cpp` GGUF (`--imatrix`) |
| `torchtune` | Deprecated/superseded workflow | `trl` (`SFTTrainer` / `GRPOTrainer`), `axolotl`, `unsloth`, `verl` |
| `text-generation-inference` (`TGI`) | Archived/superseded by modern engines | `vllm`, `sglang`, `tensorrt-llm`, `omlx` / `vllm-mlx` |
| `NeMo-Aligner`, `trlx`, `DeepSpeed-Chat` | Obsolete RLHF stacks | `trl` (Dr. GRPO / DAPO), `verl`, `prime-rl` (`verifiers`), `openrlhf` |
| `DataCollatorForCompletionOnlyLM` | Removed/fragile token-boundary bug magnet | Native `{% generation %}` chat template + `SFTConfig(assistant_only_loss=True)` |
| `huggingface-cli` | Deprecated CLI binary | `hf` (`hf auth`, `hf download`, `hf upload`, `hf jobs`) |
| `TensorZero` (as training/gateway default here), `Neptune.ai`, `aimhubio/aim` | Deprecated / excluded stack | `huggingface-trackio`, `wandb`, `langfuse` (`>=3`), `arize-phoenix`, `bifrost` / `litellm` |
| `distilabel` | Archived synthetic data framework | Custom verifiable synthetic scripts / `nemo-curator` / `ray-data` |
| `Flux159/mcp-server-modal`, `langfuse/mcp-server-langfuse` | Legacy/superseded MCP servers | Official `modal` CLI/SDK skill & `langfuse` v3 CLI/SDK skill |
| `openai/simple-evals`, `tau-bench` v1, `bigcodebench` | Deprecated eval suites | `lm-eval` (`lm-evaluation-harness`), `inspect_ai`, `promptfoo`, `deepeval`, `garak`, `tau2-bench` |
