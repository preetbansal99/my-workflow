# PROJECT_BRAIN.md — Local LLM Implementation Truth

> Single source of truth for this local LLM deployment/project. Update after every hardware probe, model swap, airgap audit, or benchmark run.

## 1. Stage 1 — Hardware Probe & Sizing Budget
- **Target Machine / OS:** `<e.g., MacBook Pro M4 Max 64 GB / Ubuntu 24.04 RTX 4090 24 GB>`
- **`hardware_probe.sh` Snapshot:** `<total RAM/VRAM, current wired_limit_mb, safe wired ceiling (leaving 4-8 GB OS headroom)>`
- **Model Architecture & Footprint:**
  - Model + Quant: `<e.g., Qwen3-Coder-30B-A3B-Q4_K_M or gemma-4-12b-4bit>` (Total params: `<30B>`, Active params: `<3B>`)
  - Pinned HF Commit SHA: `<40-char commit SHA>`
  - GGUF SHA-256 (`llama-gguf-hash --sha256`): `<sha256>`
  - Target Context & KV Cache: `<num_ctx=32768, -ctk q8_0 -ctv q8_0, estimated total GB>`

## 2. Stage 2 & 3 — Architecture & Agent Wiring
- **Mode:** `Local HTTP Sidecar (oMLX / vllm-mlx / llama-server + llama-swap / Ollama / LM Studio) | Embedded SDK (mlx-swift-lm / FoundationModels <=4K / LiteRT-LM / Transformers.js v4)`
- **Loopback Endpoint:** `http://127.0.0.1:<port>` (verified zero `0.0.0.0` bind)
- **Coding Agent Integration:**
  - Env locks: `ANTHROPIC_BASE_URL`, `CLAUDE_CODE_ATTRIBUTION_HEADER=0`, `CLAUDE_CODE_TOTAL_TOKENS_REMINDER=off`, `unset ANTHROPIC_API_KEY`
  - Ollama `num_ctx`: `>= 32768` (if Ollama used)
  - `llama-server` flags: `--jinja -fa on -np 1 -ctk q8_0 -ctv q8_0 --cache-ram 2048`

## 3. Stage 4 — Auxiliary Pipelines (Zero GPU/Metal Contention)
- **Offline RAG (`--rag`):** `<Docling/Marker -> SQLite FTS5 + sqlite-vec / LanceDB -> fastembed CPU ONNX -> RRF / qmd>`
- **Multimodal & Voice (`--voice`):** `<WebRTC AEC3 -> Silero VAD -> Moonshine v2 CPU -> VLM/LLM Metal -> Kokoro-82M CPU>`
- **From-Scratch Engine (`--scratch`):** `<RoPE pos>=1 verified, FP32 RMSNorm/softmax/RoPE, [n_kv_heads] cache, QK-Norm; golden_logit_gate.py PASS>`

## 4. Stage 5 — 5-Check Local Verification Gate Ledger
1. **Integrity & Bind (`sha256` + `127.0.0.1`):** `<date / PASS>`
2. **Airgap Sandbox (`airgap_audit.sh`):** `<all 11 kill-switches exported + sandbox-exec/airgap-check PASS>`
3. **Functional Endpoint Probe (`verify_local_endpoint.py`):** `<finish_reason=stop, tool_calls valid JSON, 0 leaked tokens>`
4. **Cold vs. Warm Benchmark (`llama-bench` / `mlx_lm.benchmark`):** `<cold TTFT ms, warm TTFT ms, tok/s>`
5. **Semantic Regression (`promptfoo` / `pytest`):** `<schema & rubric pass rate>`
