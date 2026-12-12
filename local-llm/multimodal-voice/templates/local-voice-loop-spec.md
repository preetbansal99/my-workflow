# Local Multimodal & Voice Loop Architecture Spec (2026)

## 1. Zero-Contention Hardware Allocation
- **STT:** `moonshine-ai/moonshine` v2 (~250 MB) pinned to **CPU / Apple Neural Engine (ANE)** — NOT deprecated `ml-explore/mlx-examples/mlx-whisper`.
- **VAD + Echo Cancellation:** **WebRTC AEC3 MUST sit ahead of Silero VAD** so TTS speaker output does not trigger false barge-in interruptions.
- **TTS:** `Kokoro-82M` (`kokoro-onnx`, ~80–300 MB) pinned to **CPU / ANE** — NOT `rhasspy/piper` or `resemble-ai/chatterbox`. Sentence-stream TTS chunks directly as LLM tokens hit `.`, `!`, or `?`.
- **Reasoning LLM / VLM:** Dedicated GPU / Metal (`Neywa-Labs/mlx-vlm` or `llama-server --mmproj` running Gemma 4 / Qwen3-VL).
- **Image Gen (`mflux-community/mflux` / `Comfy-Org/ComfyUI`):** Swap cleanly onto GPU via `llama-swap` `ttl` unloading or `oMLX` LRU eviction so LLM KV cache and image diffusion never OOM concurrently.

## 2. Canonical Pipeline Graph (`Pipecat`)
```text
[Mic Audio] -> [WebRTC AEC3] -> [Silero VAD (barge-in gate)]
            -> [Moonshine v2 STT (CPU/ANE)]
            -> [Local LLM / Neywa-Labs/mlx-vlm (Metal/GPU)]
            -> [Sentence Chunker] -> [Kokoro-82M TTS (CPU/ANE)] -> [Speaker]
```

## 3. Target Latency Budget
- AEC3 + VAD + Moonshine v2 endpointing: `<= 180 ms`
- Local LLM / VLM warm TTFT (prefix-cached): `<= 250 ms`
- Kokoro-82M first audio chunk: `<= 90 ms`
- End-to-end voice turn latency target: **`<= 550 ms`**
