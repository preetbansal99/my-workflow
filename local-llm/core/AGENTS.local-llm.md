# AGENTS.local-llm.md — Local LLM Implementations Kit (2026)

Always execute local LLM tasks through **Stages 1 -> 5** below. Pick **ONLY 3–5 Skills per Task** from the matching overlay so instructions stay focused.

## Skill Selection Budget (Pick 3–5 Max)
- **Runtimes & Sizing (`--runtimes`):** `local-llm-agentic-coding`, `hf-mem`, `mlx-llm`, `llama-cpp-upstream` / `llamacpp` / `ollama`, `vllm-deploy-simple`
- **Embedded SDKs (`--sdks`):** `local-llm-agentic-coding`, `mlx-swift-lm`, `transformers-js`, `hf-cli`
- **Tool Calling & Agents (`--agents`):** `local-llm-agentic-coding`, `add-llama-cpp`, `cli-anything-ollama`, `llama-cpp-upstream`
- **Offline RAG (`--rag`):** `local-llm-agentic-coding`, `qmd`, `knowledge-rag`
- **Multimodal & Voice (`--voice`):** `local-llm-agentic-coding`, `mlx-vlm`, `moonshine-voice`
- **From-Scratch Engines (`--scratch`):** `inference-optimisation`, `tensorfold-zig`, `mlx-llm`

---

## Stage 1 — Hardware Probe & Memory Sizing
1. Run `bash .agents/scripts/hardware_probe.sh` (`llmfit`, `uvx hf-mem`, or `gguf-parser-go`).
2. Budget **total MoE weights** (not active params!) + quantized KV cache at full target context + OS overhead.
3. On Apple Silicon, leave **4–8 GB** headroom for macOS WindowServer when setting `sudo sysctl iogpu.wired_limit_mb`; never push within 2–3 GB.

## Stage 2 — Runtime & Sidecar vs. Embedded Routing
1. Read `01-blocklist-and-runtime-selection.md` and enforce the 2026 blocklist & canonical orgs.
2. Default to a **local HTTP sidecar**: `vllm-mlx` / `oMLX` on Apple Silicon; `llama-server` + `llama-swap` on CUDA/Vulkan/Linux; `AMD Lemonade` on Ryzen AI NPU.
3. Choose embedded SDKs (`mlx-swift-lm`, `FoundationModels` <= 4K ctx, `LiteRT-LM`, `ExecuTorch`, `wllama` / `Transformers.js v4`) ONLY when App Store / browser / mobile sandboxing forbids child processes.

## Stage 3 — Wire Without Unneeded Proxies or Cache-Busting
1. Wire Claude Code directly to `llama-server`, `vllm-mlx`, `oMLX`, or `LM Studio` 0.4.1+ via `ANTHROPIC_BASE_URL` with `CLAUDE_CODE_ATTRIBUTION_HEADER=0`, `CLAUDE_CODE_TOTAL_TOKENS_REMINDER=off`, and `unset ANTHROPIC_API_KEY`.
2. On Ollama coding setups, pin `num_ctx >= 32768` (`OLLAMA_CONTEXT_LENGTH` or `Modelfile` `PARAMETER num_ctx`).
3. On `llama-server`, pass `--jinja -fa on -np 1 -ctk q8_0 -ctv q8_0 --cache-ram 2048` (never `q4_0` KV cache for coding tool calls; never combine custom `grammar` with `tools`; bind `127.0.0.1` only).

## Stage 4 — Contention-Free RAG, Voice & Scratch Math
1. Pin embeddings (`fastembed` ONNX), STT (`moonshine-ai/moonshine` v2 ~250 MB), and TTS (`kokoro-onnx` ~80–300 MB) to CPU/ANE—or schedule eviction via `llama-swap` `ttl: 300` / `oMLX` LRU—so Metal/GPU stays uncontested for the LLM/VLM.
2. Always fuse dense vector retrieval with BM25/FTS5 via RRF, and place **WebRTC AEC3** ahead of Silero VAD.
3. From-scratch kernels must pass `from-scratch/templates/golden_logit_gate.py` over `>= 16` tokens (`pos >= 1` RoPE, FP32 RMSNorm/softmax/RoPE, unexpanded `[n_kv_heads]` KV cache, QK-Norm for Qwen3 / Gemma 3–4).

## Stage 5 — Mandatory 5-Check Local Verification Gate
1. **Integrity & Bind:** `llama-gguf-hash --sha256`, pinned HF commit SHA, and loopback `127.0.0.1` bind check.
2. **Airgap & Privacy:** Run `.agents/scripts/airgap_audit.sh` (`HF_HUB_OFFLINE=1` + all telemetry kill-switches exported before imports + `sandbox-exec -n no-internet` / `airgap-check --run`).
3. **Endpoint Functional Probe:** Run `python3 .agents/scripts/verify_local_endpoint.py --base-url ... --model ...` (`finish_reason == "stop"`, valid tool-call JSON arguments, zero leaked special tokens).
4. **Cold vs. Warm Performance:** Measure cold vs. warm TTFT and tok/s (`llama-bench` / `mlx_lm.benchmark`).
5. **Semantic Regression Suite:** Run `promptfoo` / `pytest` schema & rubric checks (never brittle byte-exact string checks on Metal/GPU even at `temp=0`).
