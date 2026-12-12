# Rule 01 — 2026 Blocklist, Canonical Orgs & Runtime Selection

## 1. Mandatory 2026 Blocklist (Never Vendor or Recommend)
| Banned / Deprecated (2026 Blocklist) | Why Banned | Approved 2026 Replacement |
| :--- | :--- | :--- |
| `huggingface/text-generation-inference` (`TGI`) | Archived / superseded | `vllm`, `sglang`, `llama-server`, `oMLX` / `vllm-mlx` |
| `turboderp-org/exllamav2` | Superseded legacy EXL2 stack | `llama.cpp`, `vllm` / `sglang`, `llm-compressor` (`FP8`/`NVFP4`) |
| `janhq/cortex`, `nomic-ai/gpt4all` | Deprecated local daemon stacks | `llama-server` + `llama-swap`, `oMLX`, `LM Studio` 0.4.1+, `Ollama` |
| `RooCodeInc/Roo-Code`, `continuedev/continue` | Excluded coding IDE forks/clients | `Claude Code` (`ANTHROPIC_BASE_URL`), `OpenCode`, `Cline`, `aaif-goose/goose` |
| `rhasspy/piper`, `resemble-ai/chatterbox` | Excluded/superseded TTS stacks | `Kokoro-82M` (`kokoro-onnx`) |
| `ml-explore/mlx-examples` (`mlx-whisper`) | Stale location / mono-example | `moonshine-ai/moonshine` (v2 ~250 MB) for STT; `Neywa-Labs/mlx-audio` |
| `mark3labs/mcphost`, `NightTrek/Ollama-mcp` | Archived/unmaintained MCP tools | `developerscompany/lmstudio-mcp`, `rawveg/ollama-mcp`, `docling-project/docling-mcp`, `qdrant/mcp-server-qdrant`, `tobi/qmd`, `huggingface/hf-mcp-server` |
| `huggingface/candle-paged-attention` | Deprecated crate/experiment | `vllm`, `sglang`, `huggingface/candle`, `nano-vllm`, `mini-sglang` |
| `microsoft/graphrag` | Heavyweight / superseded RAG default | Hybrid SQLite FTS5 + `sqlite-vec` / `LanceDB` + `qmd` + `fastembed` |
| Unpinned `pip install litellm` | Uncontrolled dependency/routing bloat | Native OpenAI/Anthropic endpoints on `llama-server` / `vllm-mlx` / `oMLX`, or pinned gateway configs |

## 2. Canonical 2026 Organizations (Always Verify Upstream Slug)
- `Neywa-Labs/mlx-vlm`, `Neywa-Labs/mlx-audio`
- `mflux-community/mflux`
- `moonshine-ai/moonshine`
- `Comfy-Org/ComfyUI`
- `aaif-goose/goose`
- `ggml-org/ggml`, `ggml-org/llama.cpp`

## 3. Runtime Selection Matrix (Sidecar First)
1. **Apple Silicon Mac:** `vllm-mlx` or `oMLX` (unified memory, MLX continuous batching + prefix/KV cache) or `llama-server` (Metal GGUF). Use `LM Studio` 0.4.1+ when a visual model manager is desired.
2. **NVIDIA CUDA / AMD Vulkan / Linux Workstation:** `llama-server` paired with `llama-swap` (single-GPU hot-swapping + `ttl` unloading), or `vllm` / `sglang` for high-concurrency multi-user serving.
3. **AMD Ryzen AI NPU / Windows Edge:** `AMD Lemonade` (hybrid NPU+iGPU) or `Ollama` / `llama-server` Vulkan.
4. **Mobile / Browser / App Store Sandboxed Apps:** Only then drop from sidecar HTTP to embedded libraries (`embedded-sdks/templates/sidecar-vs-embedded-decision.md`): `mlx-swift-lm` (iOS/macOS), Apple `FoundationModels` (`<= 4K` context ceiling), `LiteRT-LM` / `ExecuTorch`, or `Transformers.js v4` / `wllama`.
