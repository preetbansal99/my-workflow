---
name: llama-cpp-upstream
description: Upstream ggml-org/llama.cpp conventions and production llama-server flags (--jinja, -fa on, -np 1, q8_0 KV cache, --cache-ram 2048, --mcp-servers-config, -DLLAMA_LLGUIDANCE=ON).
---

# llama.cpp Upstream Reference & `llama-server` Flags

See [AGENTS.md](./AGENTS.md) for upstream `ggml-org/llama.cpp` contributor guidelines.

## Production Local Coding `llama-server` Defaults
```bash
llama-server \
  -m ./models/model-Q4_K_M.gguf \
  --host 127.0.0.1 \
  --port 8080 \
  --jinja \
  -fa on \
  -np 1 \
  -ctk q8_0 -ctv q8_0 \
  --cache-ram 2048 \
  -c 32768
```

## Critical Flags & Build Notes
- `--jinja`: Use GGUF embedded Jinja chat template for strict tool-calling and reasoning tags.
- `-fa on`: Enable FlashAttention kernel (required with quantized KV cache).
- `-np 1`: Single parallel slot so full context RAM serves one agent session without splitting context.
- `-ctk q8_0 -ctv q8_0`: Quantize K/V cache to 8-bit (~50% KV savings). Never use `q4_0` KV cache on tool-calling workloads.
- `--cache-ram 2048`: Retain prompt prefix cache across multi-turn agent calls.
- `--mcp-servers-config <path.json>`: Built-in MCP tool server configuration on supported builds.
- `-DLLAMA_LLGUIDANCE=ON`: CMake build flag enabling LLGuidance high-speed CFG/JSON structured decoding; do NOT mix raw custom `--grammar` flags with OpenAI `tools` requests.
