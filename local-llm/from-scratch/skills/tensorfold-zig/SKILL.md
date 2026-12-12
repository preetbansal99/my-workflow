---
name: tensorfold-zig
description: Reference wrapper around ashhart/TensorFold AGENTS.md for Zig/native local inference engine work and parity verification.
---

# TensorFold Native Inference Reference

See [AGENTS.md](./AGENTS.md) for upstream `ashhart/TensorFold` coordination and contributor rules (pass `--local` for local-only work without public ATC telemetry).

## Engine Implementation Guardrails
- Follow `core/rules/05-rag-voice-and-scratch-guardrails.md`:
  - Test RoPE interleaved vs. split-half indexing over `>= 16` decode tokens (bugs appear at `pos >= 1`).
  - Keep RMSNorm, softmax, and RoPE accumulation in FP32.
  - Keep KV cache tensors in unexpanded `[n_kv_heads]` shape; verify QK-Norm for Qwen3 and Gemma 3–4.
- Verify any kernel/model changes against `from-scratch/templates/golden_logit_gate.py`.
