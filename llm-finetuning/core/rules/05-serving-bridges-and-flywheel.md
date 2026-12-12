# Rule 05 — Production Serving, Bridges & Continuous Failure Flywheel

## 1. Inference Engine Discipline (No TGI)
- **GPU Data Center Serving:** Use **vLLM**, **SGLang**, or **TensorRT-LLM**. Never use `text-generation-inference` (`TGI`).
  - Enable multi-LoRA dynamic adapter loading (`--enable-lora`, `--max-lora-rank`, `--max-loras`) to serve multiple specialized adapters atop one shared base model.
  - Always turn on prefix caching (`--enable-prefix-caching` / RadixAttention in SGLang) and keep immutable system prompts at position `0` for `>= 75%` cache hit rates.
  - Enable exact tool-call & reasoning parsers (`--tool-call-parser`, `--reasoning-parser`) matching the locked `chat_template`.
- **Local Apple Silicon Serving:** Serve MLX adapters via `oMLX` or `vllm-mlx` (OpenAI-compatible local HTTP server, prompt/KV caching). Do not hardcode stale port assumptions; expose `--port` and `--model` via env config.

## 2. Cross-Workflow Bridges (`bridges/`)
Keep fine-tuning integrated cleanly without breaking sibling workflows:
- **Gateway & Cascading Routing (`bridges/BRIDGE_BACKEND.md` + `bridges/templates/gateway-cascade-routing.yaml`):** Route cheap/high-volume classifications, tool formatting, and routine queries to the fine-tuned 3B–14B model behind **Bifrost** or **LiteLLM**; fall back to frontier teacher models on low logprobs, schema failures, or explicit escalation flags. Enforce tenant isolation, budgets, and rate limits at the gateway/backend layer—never inside model weights.
- **RAG & Chatbot Synergy (`bridges/BRIDGE_CHATBOT.md`):** Keep factual knowledge, policies, and PII filtering outside the weights (`Presidio -> Hybrid BM25+Dense+Reranker -> Fine-tuned Citations/Tool Router`). Never bake rapidly changing tenant facts into LoRA weights.
- **Agent Harness Loops (`bridges/BRIDGE_HARNESS.md`):** Export compact behavioral LoRAs (tool grammar, `AGENTS.md` compliance, loop recovery) while keeping tool discovery and memory externalized.

## 3. Telemetry & Data Flywheel (OTel GenAI v1.37+ -> Langfuse / Arize Phoenix)
- Emit OpenTelemetry `gen_ai.*` semantic conventions (`gen_ai.system`, `gen_ai.request.model`, `gen_ai.usage.input_tokens`, `gen_ai.usage.output_tokens`, adapter ID, latency) via `bridges/templates/otel-collector-genai.yaml` to **Langfuse (`>=v3`)** or **Arize Phoenix**.
- **Failure Flywheel:** Weekly export verifier-failed or human-corrected production traces -> scrub PII -> add adversarial regression pairs to the held-out eval set -> curate SFT/DPO delta batch -> re-run Stages 1 -> 5 before promoting adapter `vN+1`.
