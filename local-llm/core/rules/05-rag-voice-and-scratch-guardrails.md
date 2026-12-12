# Rule 05 — RAG, Voice Contention & From-Scratch Logit Guardrails

## 1. Zero GPU/Metal Contention for RAG & Voice Pipelines
- **Pin Lightweight Auxiliary Models to CPU/ANE:** Keep dense embeddings (`fastembed` ONNX), STT (`moonshine-ai/moonshine` v2 ~250 MB), and TTS (`kokoro-onnx` ~80–300 MB) on CPU or Apple Neural Engine (ANE) so the unified/discrete GPU remains uncontested for LLM/VLM token generation and KV cache residency.
- **Single-GPU Swap Hygiene:** When running heavy auxiliary models on GPU (e.g., `mflux`, `Comfy-Org/ComfyUI`, or large rerankers), manage VRAM lifecycle cleanly via `llama-swap` (`ttl: 300` eviction) or `oMLX` LRU model cache eviction—never run two unthrottled GPU servers simultaneously on <48 GB memory.

## 2. Offline Hybrid RAG Standards (`--rag`)
- Parse messy PDFs/tables deterministically with **Docling** or **Marker** (prefer local OCR/layout over cloud Vision calls). Never default to `microsoft/graphrag` for ordinary local knowledge bases.
- Pair dense retrieval (`sqlite-vec` or `LanceDB`) with lexical **BM25 / SQLite FTS5** fused via **Reciprocal Rank Fusion (RRF)** (`offline-rag/templates/local-rag-hybrid-rrf.py`), or delegate personal markdown/codebase indexing to `tobi/qmd`.

## 3. Real-Time Local Voice Pipeline (`--voice`)
- Pipeline order: `Mic -> WebRTC AEC3 Echo Cancellation -> Silero VAD -> Moonshine v2 STT -> Local LLM / VLM (streamed sentences) -> Kokoro-82M TTS -> Speaker`.
- Never place Silero VAD ahead of **WebRTC AEC3** (speaker bleed triggers false barge-in interruptions).
- Keep TTS sentence-chunked on streaming LLM output for sub-500ms first-audio latency.

## 4. From-Scratch Inference Engine Guardrails (`--scratch`)
- Verify **interleaved vs. split-half RoPE** (Llama/HuggingFace rotary vs. GGML pairs) across **`>= 16` generated tokens**—bugs often stay hidden at `pos=0` (`cos(0)=1, sin(0)=0`) and only explode at `pos >= 1`!
- Keep **RMSNorm**, **softmax**, and **RoPE** trig accumulation in **FP32** even when weights/activations are `BF16` or `FP16`.
- Store KV caches in **unexpanded `[n_kv_heads]`** shape (GQA repeat only virtually/inside attention kernel—never materialize `[n_heads]` KV copies).
- Implement **QK-Norm** (per-head RMSNorm on Q and K before RoPE/attention) whenever targeting Qwen3 or Gemma 3–4 architectures.
- Gate every custom kernel or forward pass against a HuggingFace/MLX reference with `from-scratch/templates/golden_logit_gate.py`.
