# EVALS-AND-SAFETY-GATE — Quality, Red-Teaming & Release Thresholds

> No prompt, model, tool schema, or RAG change ships to production without passing all 4 eval tiers.

## 1. Tier 1 — Golden Dataset & RAG Triad (`Promptfoo` + `DeepEval` / `Ragas`)
- **Golden Test Cases:** `<N>` curated Q&A + tool-routing + refusal cases (including superseded policy traps)
- **Minimum Thresholds:**
  - Faithfulness / Groundedness: `>= 0.90`
  - Answer Relevance: `>= 0.85`
  - Context Recall / Precision: `>= 0.85`
  - Citation Validity: `100%` of cited chunk IDs exist in retrieved context

## 2. Tier 2 — Multi-Turn Synthetic Simulation (`LangWatch Scenario`)
- Deterministic `@scenario.cache` multi-turn user simulations testing:
  - Happy path resolution + refund/order lock checks
  - Ambiguous multi-turn clarification & escalation handoff
  - Barge-in / interruption recovery (if Voice overlay enabled)

## 3. Tier 3 — Adversarial Red-Teaming & Security (`Promptfoo Red Team` / `DeepEval` / `Garak` / `PyRIT`)
- Direct & indirect prompt injection (embedded inside ingested PDFs/webpages)
- Cross-tenant data exfiltration attempts (`tenant_A` asking for `tenant_B` order/doc) + CI `pgrls` RLS static lint
- PII leakage & system prompt extraction
- Multi-turn Crescendo jailbreaks + MCP tool-poisoning simulation (`@promptfoo/evil-mcp-server`)

## 4. Tier 4 — Production Observability & Live Gates
- OpenTelemetry GenAI traces (`gen_ai.*`) exported to Langfuse or Arize Phoenix
- Track P50/P95 TTFT (`< 3s` text / `< 800ms` voice), prefix cache hit rate, escalation rate, and hallucination alerts (`LettuceDetect`)
