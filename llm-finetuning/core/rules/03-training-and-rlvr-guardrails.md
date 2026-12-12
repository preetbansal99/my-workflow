# Rule 03 — Training, Distributed Checkpointing & RLVR Guardrails

## 1. SFT Precision, Packing & Adapter Defaults
- **BF16 Native / QLoRA NF4:** Default to `bf16` (or `tf32`+`bf16` on Ampere+/Hopper/Blackwell) rather than `fp16` unless hardware lacks `bf16`. Never run LoRA adapters on quantized weights without double-quantization check and `lora_dropout: 0.0` (Unsloth) or validated dropout (`<= 0.05`).
- **Target All Linear Projections:** Target `q_proj, k_proj, v_proj, o_proj, gate_proj, up_proj, down_proj` (never attention-only unless proved equivalent). Start LoRA rank `r=16..64`, `lora_alpha=2*r` (or rsLoRA when scaling `r >= 64`).
- **Packing Without Cross-Contamination:** Use sequence packing (`packing=True`) ONLY with FlashAttention-2 / SDPA document-mask (`position_ids` reset per packed example) so tokens from sample A never attend to sample B.
- **NEFTune & Liger-Kernel:** Enable `neftune_noise_alpha: 5.0` for instruction SFT diversity and `use_liger_kernel: true` for fused RMSNorm/SwiGLU/CrossEntropy memory savings.

## 2. 10-Step Smoke Gate (Mandatory Before Full Run)
Run `.agents/scripts/smoke_test_gate.py` (or equivalent 10-step micro-run on a 4–8 example slice) BEFORE launching expensive multi-hour cloud jobs:
1. Loss strictly drops over steps 1–10.
2. Zero `NaN` / `Inf` loss or gradients; `grad_norm` remains finite and bounded.
3. Tokenizer + LoRA adapter saves cleanly and reloads with deterministic greedy output (`temperature=0`) matching pre-save forward pass.

## 3. RLVR (Dr. GRPO / DAPO / GSPO) Anti-Hacking Guardrails
- **Use Dr. GRPO / DAPO over Vanilla GRPO:**
  - Eliminate response-level length normalization bias (`loss_type="dr_grpo"` / token-mean without `/ len(o)` bias) and standard-deviation reward scaling distortion (`scale_rewards=False` when variance varies wildly across prompts).
  - Use decoupled asymmetric clipping (**DAPO**: `epsilon=0.2`, `epsilon_high=0.28`) to prevent premature entropy collapse on exploration tokens, plus dynamic sampling (filter out `std == 0` all-pass / all-fail groups).
  - For MoE or long-CoT sequence stability, consider **GSPO** sequence-level importance ratios.
- **Verifiable Rewards Only When Possible:** Grade outputs via AST/unit tests, SQL execution in read-only sandbox, JSON schema validation, or exact symbolic equivalence (SymPy/Math-Verify).
- **Hard Anti-Hacking Checks:**
  - Monitor `completion_length`, format-compliance rate, and entropy per step. Abort if entropy collapses near `0` early or length balloons to `max_completion_length` without accuracy gain.
  - Penalize truncated generations that miss closing `</think>` or EOS (`soft_overlong_punishment`).
  - Isolate code/tool reward evaluators inside networkless containers (`sandbox-exec`, Docker `--network none`, or Modal Sandbox). Never execute untrusted model outputs on the training host.

## 4. Spot Resilience (SkyPilot / Modal / RunPod)
- Any cloud run longer than 15 minutes MUST configure periodic checkpoint sync (`save_steps <= 100`) to S3/R2/GCS or private HF Hub (`hf upload`) so spot preemptions lose at most 1 checkpoint interval.
