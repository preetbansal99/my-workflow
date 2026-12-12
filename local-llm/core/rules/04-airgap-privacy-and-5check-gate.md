# Rule 04 — Airgap Privacy Kill-Switches & 5-Check Release Gate

## 1. Mandatory Environment Kill-Switches (Export BEFORE Python Imports)
Telemetry SDKs initialize at module import time. Export EVERY airgap/telemetry kill-switch (via `.agents/scripts/airgap_audit.sh`) before importing HuggingFace, vLLM, Gradio, Chroma, LiteLLM, or Promptfoo:
```bash
export HF_HUB_OFFLINE=1
export TRANSFORMERS_OFFLINE=1
export HF_HUB_DISABLE_TELEMETRY=1
export DO_NOT_TRACK=1
export VLLM_NO_USAGE_STATS=1
export GRADIO_ANALYTICS_ENABLED=False
export ANONYMIZED_TELEMETRY=False
export CHROMA_TELEMETRY_IMPL=none
export LITELLM_LOCAL_MODEL_COST_MAP=True
export PROMPTFOO_DISABLE_TELEMETRY=1
export PROMPTFOO_DISABLE_UPDATE=1
```

## 2. Artifact Provenance & Pinning
- Pin Hugging Face model revisions by exact **40-char commit SHA** (never floating `main`) when downloading pre-airgap assets.
- Verify GGUF blobs with `llama-gguf-hash --sha256 <model.gguf>` before moving onto air-gapped hosts.

## 3. Mandatory 5-Check Local Verification Gate
Every local LLM implementation MUST pass all 5 checks before handoff:
1. **Integrity & Network Bind:** `llama-gguf-hash --sha256` verified, pinned HF commit SHA recorded in `PROJECT_BRAIN.md`, and server bound exclusively to `127.0.0.1` (`lsof -iTCP -sTCP:LISTEN` check).
2. **Airgap Sandbox Verification:** `.agents/scripts/airgap_audit.sh -- <smoke-command>` executes offline under macOS `sandbox-exec -n no-internet` (or `airgap-check --run` on Linux/Docker) with zero outbound DNS/TCP failures.
3. **Functional Endpoint Probe:** `python3 .agents/scripts/verify_local_endpoint.py` confirms short reply `finish_reason == "stop"`, valid JSON tool-call parsing, and zero leaked special tokens (`<|im_end|>`, `<|eot_id|>`, `<|endoftext|>`).
4. **Cold vs. Warm Benchmark:** Run `llama-bench` / `mlx_lm.benchmark` (plus `verify_local_endpoint.py` cold vs. warm TTFT) so prompt-cache reuse and real tok/s are measured, not guessed.
5. **Non-Brittle Regression Suite:** Run `promptfoo` / `pytest` schema + rubric tests—never assert byte-exact string equality at `temperature=0` on Metal/CUDA (non-associative floating-point reductions vary subtly across batch/tile boundaries).
