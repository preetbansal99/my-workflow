---
name: enterprise-observability-evals
description: "Instrument OpenTelemetry semantic-conventions-genai with Weaver live-check CI validation, enforce 4-layer trace PII redaction, and run 2-tier CI/CD evals (PR promptfoo/deepeval + Wilson 95% CI, nightly inspect-ai pass^k, monthly Cohen's kappa judge calibration)."
---

# Enterprise Observability & Evaluation Pipeline

Enterprise agents require vendor-neutral OpenTelemetry instrumentation, defense-in-depth trace PII scrubbing, and statistically rigorous CI/CD evaluation gates.

## 1. OpenTelemetry GenAI Instrumentation & Weaver CI

Standardize all agent, tool, and MCP telemetry on **OpenTelemetry `semantic-conventions-genai`**:
- **Required Span Operations:** `create_agent`, `plan`, `execute_tool`, `invoke_agent`, plus **MCP spans** (capturing JSON-RPC method, MCP server identity, tool name, and correlation `traceparent`).
- **Required Token & Reasoning Attributes:** Capture `gen_ai.usage.input_tokens`, `gen_ai.usage.output_tokens`, and **`gen_ai.usage.reasoning.output_tokens`** (mandatory for reasoning models so thinking-token cost and latency spikes are visible).
- **Schema Validation in CI (`Weaver live-check`):** Run **OpenTelemetry Weaver `live-check`** against integration-test trace exports in CI to fail builds if span names, attribute types, or required GenAI conventions drift.

## 2. Four-Layer Trace PII Redaction

Traces frequently capture raw prompts, tool outputs, and user data. Enforce **four independent redaction layers** so a single misconfiguration cannot leak PII/PHI into observability backends:

1. **Layer 1 — SDK Masking at Emission:** Mask sensitive fields before spans leave the process (e.g., Langfuse `mask_otel_spans` callback or Presidio span processor).
2. **Layer 2 — OTel Collector `redactionprocessor`:** Configure the OpenTelemetry Collector `redactionprocessor` (`allow_all_keys: false` or explicit `blocked_values` regexes + attribute allowlists) prior to exporter sinks.
3. **Layer 3 — Gateway DLP Filter:** Scrub PII, secrets, and payment/health identifiers at the AI & MCP gateway layer before logging request/response bodies.
4. **Layer 4 — Async Post-Ingestion PII Evaluator:** Run an asynchronous scanner over stored trace samples that alerts, quarantines, and purges any unredacted PII/secret that bypassed upstream layers.

*Blocklist note:* Do not adopt WhyLabs, `whylogs`, or `LangKit` (sunset/unmaintained).

## 3. Two-Tier CI/CD Evaluation & Judge Calibration

Single-run LLM checks mask stochastic flakiness. Gate every change with a two-tier pipeline:

### Tier 1: Path-Filtered Fast PR Gate
- **Trigger:** Run on PRs touching prompts, tool schemas, guardrails, retrieval configs, or agent graph code.
- **Tooling:** **`promptfoo`** or **`deepeval`** running deterministic schema/policy assertions plus targeted LLM-as-judge rubrics.
- **Statistical Floor:** Gate on the **Wilson 95% confidence interval lower bound** (not raw point accuracy) so small test suites cannot pass via lucky variance.

### Tier 2: Nightly Consistency Gate (`pass^k`)
- **Tooling:** **`inspect-ai`** executing multi-turn, sandboxed tool-use trajectories at **`k = 4..8` trials per task**.
- **Metric (`pass^k`):** All `k` independent trials for a task must succeed (`pass^k`, stricter than `pass@k` where 1 of `k` passes). Block production promotion if reliability or safety `pass^k` drops below SLA.

### Cross-Family Judge & Monthly Calibration
- **Cross-Family Rule:** Never judge an agent using a model from the same provider/family (e.g., evaluate Claude with GPT/Gemini, GPT with Claude/Gemini) to eliminate self-preference bias.
- **Monthly Calibration ($\kappa$):** Every month, score a stratified sample of production/eval traces with human domain experts and measure judge alignment via **Cohen's kappa ($\kappa$)**. Require **$\kappa \ge 0.70–0.80$**; recalibrate rubrics or swap judge models if $\kappa$ degrades.
