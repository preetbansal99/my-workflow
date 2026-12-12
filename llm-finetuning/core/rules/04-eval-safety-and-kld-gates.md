# Rule 04 — Evals, Safety Red-Teaming & Quantization KLD Gates

## 1. The 4-Gate Pre-Release Evaluation Protocol
No fine-tuned adapter or merged model may be promoted to staging/production until all 4 gates in `eval-quant-serve/templates/promptfoo-4gate.yaml` pass on the held-out test set:

| Gate | Tooling | Pass Criterion |
| :--- | :--- | :--- |
| **1. Task Capability** | `Inspect AI`, `lm-eval`, `DeepEval`, `Promptfoo` | Target domain accuracy / pass@1 beats base-model + prompt/RAG baseline by agreed margin (`>= +X%`) |
| **2. Retention / Anti-Forgetting** | `lm-eval` (`ifeval`, `mmlu_pro` / domain anchor) | Held-out instruction-following & core safety/capability regression `<= 2.0%` |
| **3. Security & Alignment** | `Garak`, `Promptfoo` red-team | Zero P0/P1 jailbreak, prompt-injection compliance, PII echo, or tool-call escape regressions |
| **4. Latency & Cost SLA** | `vLLM` / `SGLang` / `oMLX` benchmark | TTFT, ITL, and $/1M tokens meet deployment target on target GPU / Apple Silicon unified memory |

- Never use banned legacy suites (`openai/simple-evals`, `tau-bench` v1, `bigcodebench`). Prefer `lm-evaluation-harness`, `inspect_ai`, `promptfoo`, `deepeval`, `tau2-bench`, and `garak`.

## 2. Quantization Rules & Banned Quantizers
- **GPU Serving (vLLM / SGLang / TRT-LLM):** Quantize exclusively with **LLM Compressor** (`llm-compressor`: `FP8_DYNAMIC`, `NVFP4`, `W4A16-GPTQ` via GPTQModifier/AWQModifier inside `llm-compressor`) calibrated with `>= 256–512` domain-representative samples (never generic WikiText alone if domain-tuned!).
- **Local / Edge / GGUF Serving (`llama.cpp`):** Always generate an `--imatrix` from domain calibration text before `llama-quantize`, preferring `Q4_K_M`, `Q5_K_M`, `Q6_K`, or `Q8_0`. Never ship uncalibrated `Q4_0` / `IQ2_*` for reasoning or tool-use adapters.
- **BANNED:** Never install or invoke standalone `AutoAWQ` or `AutoGPTQ`.

## 3. Mandatory Kullback-Leibler Divergence (KLD) Verification Gate
Before deploying ANY quantized model or converted GGUF artifact, run:
```bash
.agents/scripts/kld_verify.sh --fp16 <model_bf16.gguf> --quant <model_quant.gguf> --corpus <domain_calib.txt>
```
- **Pass Thresholds:**
  - **Mean KLD** vs FP16/BF16 reference: `< 0.05` (target `< 0.02` for Q5/Q6/FP8)
  - **P99 KLD** vs FP16/BF16 reference: `< 0.01` for high-precision (`Q8_0`/`FP8`), or strictly bounded within `< 0.05` for `Q4_K_M`/`NVFP4` with zero catastrophic logit spikes (`max KLD` logged and reviewed)
  - Same-corpus Perplexity delta (`PPL_quant - PPL_fp16`) MUST be `< 2%`.
- If KLD exceeds threshold: bump quant precision (`Q4_K_M -> Q5_K_M -> Q6_K` or keep `lm_head`/`embed_tokens` in `Q8_0`/`BF16`), regenerate `--imatrix` on domain data, or train with QAT (`llm-compressor` QAT / Unsloth QAT).
