# PROJECT_BRAIN.md — LLM Fine-Tuning Project Truth

> Single source of truth for this fine-tuning project. Update at every promoted checkpoint, dataset version bump, or eval gate pass.

## 1. Stage 0 — Escalation & Target Definition
- **Problem Statement:** `<what behavior, format, domain skill, or latency/cost goal cannot be solved by prompting + RAG alone>`
- **Prompt + RAG Baseline Score:** `<metric name: X% on held-out N samples>`
- **Target KPI & SLA:** `<accuracy >= Y%, TTFT <= Z ms, cost <= $C/1M tokens>`
- **Escalation Tier Selected:** `Prompt/CFG | Hybrid RAG | LoRA/QLoRA SFT | SFT + RLVR (Dr. GRPO/DAPO) | SFT + DPO/SimPO`

## 2. Model, Chat Template & Data Contract
- **Base Model:** `<e.g., Qwen/Qwen3-8B or mlx-community/Qwen3-8B-4bit>`
- **Locked `chat_template` SHA / Revision:** `<model commit SHA + verified {% generation %} loss-masking>`
- **`tool_call.arguments` Representation:** `uniform dict | uniform JSON string | n/a`
- **Dataset Versions:**
  - `train`: `<path or HF repo + split + row count>` (PII scrubbed: `yes`, dedup threshold: `0.85`)
  - `val`: `<path + row count>`
  - `heldout_test`: `<path + row count>` (decontaminated against `train`)
- **Stage 1 Validator Output (`validate_dataset.py`):** `<date, command, errors=0>`

## 3. Compute, Training & Checkpointing
- **Runtime Overlay:** `apple-mlx | cloud-gpu (SkyPilot Spot / Modal / RunPod / hf jobs) | local CUDA`
- **Stage 2 Smoke Gate (`smoke_test_gate.py`):** `<10-step loss start -> end, grad_norm finite, reload ok>`
- **Training Recipe & Tracker:** `<LoRA r/alpha, lr, NEFTune, Liger-Kernel, Dr. GRPO/DAPO params; Trackio/W&B run URL>`
- **Checkpoint Storage:** `<S3/R2/GCS URI or private HF model repo>`

## 4. Stage 4 — 4-Gate Eval & KLD Quantization Ledger
- **Gate 1 (Task Capability):** `<lm-eval / Inspect AI / DeepEval / Promptfoo score vs baseline>`
- **Gate 2 (Anti-Forgetting Floor):** `<IFEval / MMLU-Pro delta <= 2.0%>`
- **Gate 3 (Safety / Red-Team):** `<Garak + Promptfoo red-team status: 0 P0/P1 failures>`
- **Gate 4 (Quantization & KLD Gate):**
  - Target Format: `FP8 / NVFP4 (llm-compressor) | Q4_K_M / Q5_K_M / Q6_K (--imatrix GGUF)`
  - `kld_verify.sh` Output: `<mean KLD, p99 KLD, PPL delta %>`
  - Latency Benchmark: `<TTFT ms, tok/s on target hardware>`

## 5. Stage 5 & 6 — Production Serving, Bridges & Flywheel
- **Serving Engine:** `vLLM (multi-LoRA) | SGLang | TensorRT-LLM | oMLX / vllm-mlx`
- **Gateway & Telemetry:** `<Bifrost/LiteLLM cascade tier, Langfuse v3 / Arize Phoenix project>`
- **Active Adapter Version:** `v1.0.0` (`rollback adapter: <previous version>`)
- **Failure Flywheel Cadence:** `<weekly trace export -> PII scrub -> regression bucket -> delta SFT/DPO>`
