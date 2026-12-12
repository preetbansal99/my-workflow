# AGENTS.llm-finetuning.md — LLM Fine-Tuning Kit (2026)

Every fine-tuning task runs through **Stages 0 -> 6** below. Never skip a gate. Keep this root router compact; read the matching rule or skill only when its stage activates.

## Stage 0 — Escalation Ladder (Ask Before Training)
1. **Prompting & Structured Outputs** -> **Context/Tool Engineering** -> **Hybrid RAG (`bridges/BRIDGE_CHATBOT.md`)** -> **LoRA/QLoRA SFT** -> **RLVR (Dr. GRPO / DAPO / GSPO)** -> **Offline DPO / SimPO**.
2. Halt if zero real eval cases exist, prompt+RAG already hits target KPI within latency/cost SLA, or the use case needs factual freshness (use RAG, not weight baking).
3. Enforce the **2026 Blocklist** (`core/rules/01-stage0-escalation-and-blocklist.md`). Never emit `hf` alternatives as `huggingface-cli`, `DataCollatorForCompletionOnlyLM`, `AutoAWQ`, `AutoGPTQ`, `torchtune`, `TGI`, or archived tools.

## Stage 1 — Data Curation & Chat-Template Lock
1. Read `core/rules/02-dataset-and-chat-template-lock.md`.
2. Deduplicate (`MinHash`/semantic), strip PII before training, isolate synthetic vs human splits, and hold out clean contamination-free eval sets.
3. Lock exact base-model chat template (`tokenizer.apply_chat_template`) with `{% generation %}` blocks (`assistant_only_loss=True`).
4. **Hard Gate:** `python3 .agents/scripts/validate_dataset.py --data <path> --model <base_model>` MUST exit `0` before any training run.

## Stage 2 — Environment & Smoke Gate
1. Pick runtime overlay:
   - Local Apple Silicon (`--mlx`): `mlx-lm` / `mlx-lm-lora` (`apple-mlx/`).
   - Cloud GPU (`--cloud`): SkyPilot Managed Spot Jobs (`--use-spot`), Modal, RunPod, or `hf jobs`. Always checkpoint to object storage / HF Hub before spot preemption.
   - Multi-node SFT/RL: FSDP2 (`pytorch-fsdp2`), Unsloth + TRL (`data-sft/`), Axolotl, or `verl` / `prime-rl` (`rl-alignment/`).
2. **Hard Gate:** Run `python3 .agents/scripts/smoke_test_gate.py` on a 10-step micro-batch to verify loss decreases, zero `NaN`/`Inf` gradients, non-collapsed `grad_norm`, and deterministic checkpoint reload.

## Stage 3 — Training (SFT -> RLVR / Preference Alignment)
1. Read `core/rules/03-training-and-rlvr-guardrails.md`.
2. Default SFT: NEFTune (`neftune_noise_alpha: 5`), Liger-Kernel, cosine schedule + warmup, sequence packing with attention isolation (no cross-example bleeding).
3. Reasoning & Tool-Use RL: Use verifiable rewards (**Dr. GRPO** / **DAPO** / **GSPO**, `epsilon_high=0.28`, decoupled clip, dynamic sampling, no length-bias normalization). Guard against reward hacking, reasoning collapse, and `<think>` truncation.
4. Track every run cleanly in Trackio (`huggingface-trackio`) or W&B (`wandb-primary`). Never use `Neptune.ai` or `aim`.

## Stage 4 — Evals, Safety & Quantization KLD Gate
1. Read `core/rules/04-eval-safety-and-kld-gates.md`.
2. Run 4-Gate Eval (`eval-quant-serve/templates/promptfoo-4gate.yaml`): deterministic domain accuracy (`lm-eval` / `Inspect AI` / `DeepEval`), held-out MMLU/IFEval catastrophic-forgetting floor, **Garak** adversarial red-team, and latency/throughput SLA.
3. **Quantization Rule:** Quantize cleanly with **LLM Compressor** (`FP8`, `NVFP4`, `W4A16-GPTQ` via `llm-compressor`) or **llama.cpp** (`GGUF` + importance matrix `--imatrix`). Never use `AutoAWQ` or `AutoGPTQ`.
4. **Hard Gate:** Verify FP16->Quantized **Kullback-Leibler Divergence** via `.agents/scripts/kld_verify.sh` (`99%` KLD `< 0.01`, `mean < 0.05` vs FP16 baseline; block `Q4_0` or failing adapters).

## Stage 5 — Production Serving & Bridges
1. Read `core/rules/05-serving-bridges-and-flywheel.md`.
2. Serve via **vLLM** / **SGLang** (multi-LoRA hot-swap, `--enable-prefix-caching`, NVFP4/FP8), **TensorRT-LLM**, or **oMLX** / **vllm-mlx** (Apple Silicon). Never use `TGI`.
3. Export OpenTelemetry GenAI (`gen_ai.*`) spans to Langfuse / Phoenix / OTel Collector and route fine-tuned tier behind Bifrost / LiteLLM cascading gateway (`bridges/`).

## Stage 6 — Failure Flywheel
1. Log low-confidence/rejected production traces (with PII scrubbing) into golden regression buckets.
2. Promote verified corrections into versioned `DPO`/`SFT` delta datasets, bump `PROJECT_BRAIN.md`, and re-run Stages 1 -> 5.

## Mandatory Quality & Repo Hygiene
- Check `find <target>/.agents -type l` is empty (physical copies only).
- Never log raw `HF_TOKEN`, API keys, or unredacted user PII to experiment trackers or checkpoints.
- Only cite file paths, benchmark numbers, KLD metrics, and command outputs actually run after the last edit.
