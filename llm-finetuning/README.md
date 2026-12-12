# LLM Fine-Tuning Workflow Kit (2026)

100% self-contained, zero-symlink modular workflow kit for curating datasets, fine-tuning open-weight LLMs (SFT, QLoRA, RLVR / Dr. GRPO / DAPO / DPO), local Apple Silicon MLX training, cloud Spot/Modal/RunPod orchestration, quantization + KLD gating, multi-LoRA serving, and OTel/Langfuse/Phoenix production bridges.

---

## Modular Layout

```text
llm-finetuning/
├── README.md
├── MANIFEST.md
├── PROJECT_BRAIN.llm-finetuning.template.md
├── bootstrap-finetune.sh                # Physical-copy installer into <target>/.agents/
├── core/                                # Always installed (8 skills, 5 rules, 3 gate scripts, MCP template)
├── data-sft/                            # --sft     : SFT, Axolotl/FSDP2, Unsloth, TRL, PEFT, LLaMA-Factory, Curator (9 skills)
├── rl-alignment/                        # --rl      : Dr. GRPO/DAPO, verl, prime-verifiers, SimPO, OpenRLHF, Unsloth Buddy (10 skills)
├── apple-mlx/                           # --mlx     : Apple Silicon mlx-lm / mlx-lm-lora + oMLX/vllm-mlx notes (1 skill)
├── cloud-gpu/                           # --cloud   : SkyPilot Spot, Modal, RunPod (MCP/CLI/vLLM), HF Jobs, FSDP2, DeepSpeed (29 skills)
├── eval-quant-serve/                    # --prod    : DeepEval, lm-eval, Promptfoo 4-Gate, KLD/GGUF/llama.cpp, vLLM, SGLang, TRT-LLM (18 skills)
└── bridges/                             # --bridges : Integration guides for chatbot/, harness/, backend/ + Langfuse/Phoenix/OTel (3 skills)
```

---

## Quick Start (Install Into Any Project)

```bash
# Preview installation of core + SFT + RL + eval/serve
./llm-finetuning/bootstrap-finetune.sh /path/to/your-project --sft --rl --prod --dry-run

# Physical install (zero symlinks) of all overlays + templates
./llm-finetuning/bootstrap-finetune.sh /path/to/your-project --all
```

### Bootstrap Flags
| Flag | Effect |
| :--- | :--- |
| `(default)` | Installs `core/` (`AGENTS.llm-finetuning.md`, 5 rules, 3 gate scripts, 8 skills, MCP template, `PROJECT_BRAIN.md` if absent) |
| `--sft` | Adds `data-sft/` (Axolotl, Unsloth + TRL, LLaMA-Factory, PEFT, NeMo Curator, Ray Data + configs) |
| `--rl` | Adds `rl-alignment/` (Dr. GRPO / DAPO, `verl`, `prime-verifiers`, `openrlhf`, `simpo`, `unsloth-buddy`) |
| `--mlx` | Adds `apple-mlx/` (Apple Silicon `mlx-lm` / `mlx-lm-lora` workflow & config) |
| `--cloud` | Adds `cloud-gpu/` (SkyPilot Managed Spot Jobs, Modal SDK/vol checkpoints, RunPod, `hf jobs`, FSDP2) |
| `--prod` | Adds `eval-quant-serve/` (Promptfoo 4-Gate, DeepEval, lm-eval, GGUF/llama.cpp, vLLM, SGLang, TRT-LLM) |
| `--bridges` | Adds `bridges/` (Chatbot RAG, Harness LoRA, Backend Gateway cascade, OTel Collector -> Langfuse v3 / Phoenix) |
| `--all` | Enables all 6 optional overlays (`--sft --rl --mlx --cloud --prod --bridges`) |
| `--dry-run` | Prints planned file copies without modifying `<target>` |

---

## End-to-End Stage Gates (`Stages 0 -> 6`)

1. **Stage 0 (Escalation Ladder & 2026 Blocklist):** Prove prompting + tool engineering + Hybrid RAG (`bridges/BRIDGE_CHATBOT.md`) cannot hit KPI before training weights. Never use banned tools (`AutoAWQ`, `AutoGPTQ`, `torchtune`, `TGI`, `DataCollatorForCompletionOnlyLM`, `huggingface-cli`, `NeMo-Aligner`, `distilabel`, etc.).
2. **Stage 1 (Data & Chat-Template Lock):** Run `python3 .agents/scripts/validate_dataset.py --data train.jsonl --model <base_model>` to enforce split isolation, balanced `<think>`, consistent `tool_call.arguments`, single BOS/EOS round-trip, and `{% generation %}` tags (`assistant_only_loss=True`).
3. **Stage 2 (10-Step Smoke Gate):** Run `python3 .agents/scripts/smoke_test_gate.py --model <base_model> --data train.jsonl --steps 10` before launching paid GPUs. Confirm strict loss drop, finite `grad_norm`, and deterministic checkpoint reload.
4. **Stage 3 (Training & RLVR):** Use SFT (`bf16`, NEFTune, Liger-Kernel, document-isolated packing) followed by **Dr. GRPO / DAPO** (`epsilon_high=0.28`, `scale_rewards=False`) or **GSPO** with sandboxed verifiable rewards.
5. **Stage 4 (4-Gate Eval & KLD Gate):** Pass capability, retention (`<= 2%` drop), Garak/Promptfoo red-team, and latency SLA. Quantize with `llm-compressor` (`FP8` / `NVFP4`) or `llama.cpp` (`--imatrix`), and verify quantization fidelity with `.agents/scripts/kld_verify.sh`.
6. **Stage 5 & 6 (Serving, Bridges & Flywheel):** Serve multi-LoRA adapters on `vLLM`, `SGLang`, `TensorRT-LLM`, or `oMLX`/`vllm-mlx`; emit OTel `gen_ai.*` traces to Langfuse v3 / Phoenix; recycle scrubbed failure traces weekly.
