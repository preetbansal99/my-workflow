# Sidecar HTTP vs. Embedded SDK Decision Matrix (2026)

Default to a **Local HTTP Sidecar** (`vllm-mlx`, `oMLX`, `llama-server` + `llama-swap`, `LM Studio` 0.4.1+, `Ollama`) unless platform distribution/sandboxing forbids child processes.

| Deployment Target | Default Choice | Embedded SDK Fallback (When Sidecar Forbidden) | Key Constraints |
| :--- | :--- | :--- | :--- |
| macOS CLI / Desktop Dev | `oMLX`, `vllm-mlx`, or `llama-server` (`127.0.0.1`) | `mlx-swift-lm` (App Store sandboxed Swift app) | Leave 4–8 GB headroom on Apple Silicon; set `wired_limit_mb` safely. |
| macOS / iOS Apple Intelligence Built-in | System OS service (when <=4K ctx sufficient) | `FoundationModels` framework | Strict **<= 4K token** context ceiling; no custom LoRAs or large coding contexts. |
| Browser WebGPU / Offline PWA | Localhost sidecar (CORS loopback if dev-only) | `Transformers.js v4` (WebGPU) or `wllama` (WASM) | Download weights over pinned revisions; cap cache size cleanly in IndexedDB/OPFS. |
| Android / Mobile Native App | Remote/LAN private inference or workstation sidecar | `LiteRT-LM` or `ExecuTorch` | Pin quantization/delegates (NNAPI/GPU/XNNPACK); test thermal throttling & RAM OOMs. |
| Linux / CUDA / Vulkan Workstation | `llama-server` + `llama-swap` (`ttl: 300`), or `vllm`/`sglang` | `llama.cpp` C/C++ shared lib / `candle` | Use loopback bind (`127.0.0.1`) and `-np 1 -ctk q8_0 -ctv q8_0` for deep coding contexts. |
| AMD Ryzen AI NPU (Windows/Linux) | `AMD Lemonade` (NPU+iGPU hybrid HTTP server) | `ONNX Runtime GenAI` | Pin NPU/CPU fallback clean when context exceeds NPU SRAM budget. |
