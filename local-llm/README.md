# Local LLM Implementations Workflow Kit (2026)

100% self-contained, zero-symlink modular workflow kit for sizing hardware, launching local HTTP sidecars (`oMLX` / `vllm-mlx` / `llama-server` + `llama-swap`), embedding SDKs (`mlx-swift-lm`, `Transformers.js v4`, `LiteRT-LM`), wiring coding agents (`Claude Code`, `OpenCode`, `Cline`, `Goose`), running offline hybrid RAG + low-contention voice loops, and verifying custom from-scratch inference engines.

---

## Modular Layout

```text
local-llm/
├── README.md
├── MANIFEST.md
├── PROJECT_BRAIN.local-llm.template.md
├── bootstrap-local-llm.sh             # Physical-copy installer into <target>/.agents/, scripts/, templates/, PROJECT_BRAIN.md
├── core/                              # Always installed (AGENTS.local-llm.md, 5 rules, 3 scripts, MCP template, 3 skills)
├── runtimes-sizing/                   # --runtimes : llama-server, llama-swap, oMLX/vllm-mlx, Ollama coding defaults (7 skills)
├── embedded-sdks/                     # --sdks     : Sidecar vs Embedded decision matrix, mlx-swift-lm, Transformers.js v4 (2 skills)
├── tool-calling-agents/               # --agents   : Claude Code / OpenCode / Cline / Goose local wiring + LLGuidance rules (2 skills)
├── offline-rag/                       # --rag      : Docling/Marker + SQLite FTS5/vector RRF + qmd + knowledge-rag pack (12 skills)
├── multimodal-voice/                  # --voice    : Pipecat + WebRTC AEC3 + Moonshine v2 + Kokoro-82M + Neywa-Labs/mlx-vlm (11 skills)
└── from-scratch/                      # --scratch  : Inference optimisation, TensorFold Zig, RoPE/FP32/QK-Norm golden_logit_gate (2 skills)
```

---

## Quick Start (Install Into Any Project)

```bash
# Preview core + runtimes + coding agents install
./local-llm/bootstrap-local-llm.sh /path/to/your-project --runtimes --agents --dry-run

# Physical install (zero symlinks) of all overlays
./local-llm/bootstrap-local-llm.sh /path/to/your-project --all
```

### Bootstrap Flags
| Flag | Installs |
| :--- | :--- |
| `(default)` | `core/` (`AGENTS.local-llm.md`, 5 rules, `hardware_probe.sh`, `verify_local_endpoint.py`, `airgap_audit.sh`, MCP template, 3 core skills, `PROJECT_BRAIN.md` if absent) |
| `--runtimes` | `runtimes-sizing/` (`llama-server-coding.sh`, `llama-swap-config.yaml`, `ollama-coding.Modelfile`, `mlx-llm`, `llama-cpp-upstream`, `llamacpp`, `ollama`, `vllm-*`) |
| `--sdks` | `embedded-sdks/` (`sidecar-vs-embedded-decision.md`, `mlx-swift-lm`, `transformers-js`) |
| `--agents` | `tool-calling-agents/` (`claude-code-local-settings.json`, `opencode-local.json`, `add-llama-cpp`, `cli-anything-ollama`) |
| `--rag` | `offline-rag/` (`local-rag-hybrid-rrf.py`, `qmd`, `knowledge-rag`) |
| `--voice` | `multimodal-voice/` (`local-voice-loop-spec.md`, `mlx-vlm`, `moonshine-voice`) |
| `--scratch` | `from-scratch/` (`golden_logit_gate.py`, `inference-optimisation`, `tensorfold-zig`) |
| `--all` | Enables all 6 optional overlays (`--runtimes --sdks --agents --rag --voice --scratch`) |
| `--dry-run` | Prints planned copy actions without modifying `<target>` |

---

## 5-Stage Workflow & Verification Gate
1. **Stage 1 — Hardware Probe & Sizing:** Run `bash scripts/hardware_probe.sh` (`llmfit` / `uvx hf-mem` / `gguf-parser-go`). Account for **total MoE weights** + quantized KV cache (`q8_0`) + 4–8 GB macOS WindowServer headroom.
2. **Stage 2 — Sidecar First:** Default to loopback `127.0.0.1` HTTP sidecars (`vllm-mlx` / `oMLX` on Apple Silicon; `llama-server` + `llama-swap` on CUDA/Vulkan/Linux; `AMD Lemonade` on Ryzen AI NPU).
3. **Stage 3 — Direct Agent Wiring:** Point Claude Code directly at `ANTHROPIC_BASE_URL` with `CLAUDE_CODE_ATTRIBUTION_HEADER=0`, `CLAUDE_CODE_TOTAL_TOKENS_REMINDER=off`, and `unset ANTHROPIC_API_KEY`. Pin `num_ctx >= 32768` on Ollama and `--jinja -fa on -np 1 -ctk q8_0 -ctv q8_0 --cache-ram 2048` on `llama-server`.
4. **Stage 4 — Contention-Free Auxiliary Pipelines:** Pin embeddings (`fastembed`), STT (`moonshine v2`), and TTS (`kokoro-onnx`) to CPU/ANE; put WebRTC AEC3 ahead of Silero VAD; pass `golden_logit_gate.py` (`>= 16` steps) for from-scratch kernels.
5. **Stage 5 — 5-Check Release Gate:** Integrity/SHA256 + `127.0.0.1` bind check -> `scripts/airgap_audit.sh` -> `scripts/verify_local_endpoint.py` -> cold vs. warm TTFT benchmark -> non-brittle schema/rubric evals.
