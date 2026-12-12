# Bridge: Multi-Tenant Serving, Routing & Security with `backend/`

Production deployments wrap fine-tuned adapters behind a resilient API gateway (`Bifrost` / `LiteLLM`), strict tenant isolation, and observability before any client app connects.

## Architecture Contract
```text
Client -> backend/ Auth + Tenant Rate Limit -> Bifrost / LiteLLM Cascade Gateway
                                                  |-- Tier 1: Fine-Tuned Multi-LoRA (vLLM / SGLang / oMLX)
                                                  |-- Tier 2 (Fallback): Frontier Teacher Model
                                                  `-- OTel GenAI Spans -> Langfuse v3 / Arize Phoenix
```

## Non-Negotiable Production Rules
1. **No Tenant Secrets in Adapter Weights:** Use `backend/` Postgres RLS (`ENABLE` + `FORCE ROW LEVEL SECURITY`) and runtime system-context injection—never share sensitive tenant-specific data inside a cross-tenant LoRA. (For strict single-tenant adapters, enforce per-tenant API-key-to-LoRA-name mapping in the backend proxy, never trusting a client-supplied `model` header directly.)
2. **Cascading Fallback (`gateway-cascade-routing.yaml`):** Route high-frequency requests to fine-tuned `vLLM` / `SGLang` adapters; automatically retry against the frontier teacher only when JSON schema validation fails, tool-call syntax errors occur, or latency/circuit-breaker trips.
3. **Immutable Prefix Order:** Keep system instructions + JSON tool schemas static at the start of `messages` so `--enable-prefix-caching` / RadixAttention preserves `>= 75%` KV cache hits across turns.
4. **OTel GenAI Semantic Telemetry:** Export `gen_ai.*` traces + adapter version tags (`gen_ai.request.model`, `adapter.version`) through `otel-collector-genai.yaml` (never store unredacted user PII in span attributes unless encrypted & compliance-approved).
