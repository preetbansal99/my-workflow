# LLM Fine-Tuning Kit — Upstream Manifest & Integrity Log

All upstream skills inside `llm-finetuning/` were shallow-cloned (`--depth 1 --filter=blob:none`) and copied as **physical files (`rsync -aL` / `cp -RL`)** with **zero symlinks**.

## Verified Upstream Sources & Commit SHAs

| Repository | Verified Commit SHA | Copied Target(s) | Path Adaptations / Exclusions |
| :--- | :--- | :--- | :--- |
| `https://github.com/huggingface/skills` | `b6c2970abe68217cdca8236c92c1cb82cbb1b0c7` | `core/skills/{hf-cli,huggingface-datasets,huggingface-trackio,hf-mem}`, `data-sft/skills/{trl-training,huggingface-vision-trainer}`, `cloud-gpu/skills/hf-jobs` | Upstream moved LLM training to `skills/trl-training` and `hf-jobs` to `mcp-skills/review/ptc/hf-jobs`; `huggingface-community-evals` not present at that slug on `main`. |
| `https://github.com/Orchestra-Research/AI-Research-SKILLs` | `773a52944ba4747a18bd4ae9ade53fff041adcbc` | `core/skills/0-autoresearch-skill`, `data-sft/skills/{axolotl,llama-factory,peft,unsloth,nemo-curator,ray-data}`, `rl-alignment/skills/{grpo-rl-training,miles,openrlhf,simpo,slime,torchforge,trl-fine-tuning,verl}`, `cloud-gpu/skills/{accelerate,deepspeed,lambda-labs,megatron-core,modal,pytorch-fsdp2,pytorch-lightning,ray-train,skypilot}`, `eval-quant-serve/skills/{bigcode-evaluation-harness,bitsandbytes,flash-attention,gguf,hqq,llama-cpp,lm-evaluation-harness,ml-training-recipes,nemo-evaluator,sglang,tensorrt-llm,vllm}` | **Excluded per 2026 Blocklist:** `10-optimization/awq` (`AutoAWQ`) and `10-optimization/gptq` (`AutoGPTQ`). |
| `https://github.com/axolotl-ai-cloud/axolotl` | `7ac782c813ce9c17f1e30ed8bf9a4864ebbf1ee7` | `data-sft/skills/axolotl-official/{AGENTS.md,SKILL.md}` | Wrapped upstream root `AGENTS.md` with local `SKILL.md` (`axolotl agent-docs`, `config-schema`, `preprocess --debug`). |
| `https://github.com/TYH-labs/unsloth-buddy` | `e8e461ff894481090eff44be91638d6723f7e9c0` | `rl-alignment/skills/unsloth-buddy/` | Copied `SKILL.md`, `AGENTS.md`, `README.md`, `LICENSE`, `sub-skills/`, `scripts/`, `templates/` (omitted heavy sample `demos/`, `images/`, `eval/` fixtures). |
| `https://github.com/PrimeIntellect-ai/verifiers` | `dc5d54dd63a03e2d32fddc2e633fbb467e930b6c` | `rl-alignment/skills/prime-verifiers/{AGENTS.md,SKILL.md}` | Wrapped upstream root `AGENTS.md` with local `SKILL.md` for RLVR environment verification. |
| `https://github.com/Goekdeniz-Guelmez/mlx-lm-lora` | `072433fce24b71d0d4de2d3a65cf720785486ab8` | `apple-mlx/skills/mlx-lm-lora/` | Exact upstream `skills/mlx-lm-lora/` path. |
| `https://github.com/runpod/runpod-plugins-official` | `3cbda6b22c82c209f7be1413686d9b67fb6522ec` | `cloud-gpu/skills/runpod*` (18 skills) | Exact upstream `plugins/runpod/skills/*`. |
| `https://github.com/K-Dense-AI/claude-scientific-skills` | `06ce43d059369d7e1d7c3dad9f9df57c120f9368` | `cloud-gpu/skills/modal-sdk/` | Upstream `skills/modal/` copied to `modal-sdk/` to avoid colliding with Orchestra `modal/`. |
| `https://github.com/confident-ai/deepeval` | `3c4c77eb4f368eb09d3128e54d494625622842d7` | `eval-quant-serve/skills/{deepeval,deepeval-otel,deepeval-tracing}` | Exact upstream `skills/deepeval*` paths. |
| `https://github.com/NVIDIA/TensorRT-LLM` | `c83c3538373c4f8f561e694ceb79a4fb66cc8982` | `eval-quant-serve/skills/{trtllm-perf-analysis,trtllm-perf-host-optimization,trtllm-perf-optimization-casebook}` | Upstream `.claude/skills/` splits optimization across those 3 directories instead of a single `perf-optimization/` dir. |
| `https://github.com/wandb/skills` | `4ad6eb297aaa9c27367e3d7b686822ada5` | `core/skills/{wandb-primary,wandb-autoresearch,wandb-eval-tables}` | Exact upstream `skills/wandb-*` paths. |
| `https://github.com/langfuse/skills` | `efefd931f34be4107f69350d258af7f88e9b07cd` | `bridges/skills/langfuse/` | Exact upstream `skills/langfuse/`. |
| `https://github.com/Arize-ai/phoenix` | `f10c2af8cbc0adfe565141eb76cc1526ce9f43d6` | `bridges/skills/{phoenix-tracing,phoenix-evals}` | Exact upstream `skills/phoenix-*` paths. |

## Authored Files & 2026 Blocklist Audit
- Authored core router (`core/AGENTS.llm-finetuning.md`), 5 rules (`core/rules/01..05*.md`), 3 gate scripts (`core/scripts/{validate_dataset.py,smoke_test_gate.py,kld_verify.sh}`), MCP template (`core/templates/mcp-servers.finetune.template.json`), overlay configs/templates, 3 cross-workflow bridges + 2 infra templates, `PROJECT_BRAIN.llm-finetuning.template.md`, `README.md`, and `bootstrap-finetune.sh`.
- **2026 Blocklist Enforced:** Zero templates, scripts, or recommended paths vendor or invoke `AutoAWQ`, `AutoGPTQ`, `torchtune`, `text-generation-inference` (`TGI`), `NeMo-Aligner`, `trlx`, `DeepSpeed-Chat`, `TensorZero`, `Neptune.ai`, `aimhubio/aim`, `distilabel`, `Flux159/mcp-server-modal`, `langfuse/mcp-server-langfuse`, `DataCollatorForCompletionOnlyLM`, `huggingface-cli`, `openai/simple-evals`, `tau-bench` v1, or `bigcodebench`.
