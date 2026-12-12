# Rule: Prompt Prefix Caching & Proactive Structured Compaction

> Long-horizon agent harnesses fail from two silent causes: KV-cache thrashing (cost + latency explosion) and late, lossy prose compaction ("context rot").

## 1. Prefix Cache Stability (Zero Thrash)
- Keep the prefix byte-identical across turns:
  1. Static system prompt
  2. Deterministic JSON-serialized tool definitions (sorted keys, fixed descriptions, stable ordering)
  3. Static workspace rules / repo index
- **Ban volatile values from prefixes:** NEVER embed `Date.now()`, per-turn clocks, git HEAD timestamps, random request UUIDs, or live memory counters in the system prompt or tool schema descriptions. Inject current timestamps or ephemeral state ONLY inside the newest user/event message or runtime footer.
- **Fixed Model + Effort Routing:** Select one model per workflow/subagent role and tune reasoning effort rather than randomly hopping models mid-session (which drops KV cache completely).

## 2. Proactive Structured Compaction at 60–70% Context
- **NEVER wait until 95–100% emergency overflow** (or rely on generic opaque prose summaries that forget exact file paths, constraints, and resolved decisions).
- Trigger compaction proactively at **`60–70%`** of the active model's effective context budget using structured disk artifacts:
  1. **`progress.txt` (or session checkpoint note):** Exact goal, decisions made, commands verified, current blockers, and next concrete step.
  2. **Structured JSON Feature / Task State:** Machine-readable checklist (`id`, `status`, `files`, `verified_by`) preserved untouched across compactions.
  3. **"What NOT to Re-Read" Exclusion List:** Explicitly record large files/specs already audited and settled (with brief extracted invariants) so the post-compaction agent stops burning 30k tokens re-reading static boilerplate.

## 3. Offloading & Just-in-Time Retrieval
- Store long terminal traces, subagent reports, and raw crawl payloads in `.harness/scratch/` and cite exact line ranges on demand rather than retaining them verbatim across 20 turns.
