# n8n v3 Hard Rules & Guardrails

## 1. Native-First Transform Gatekeeper
- Always prefer built-in nodes (`Edit Fields (Set)`, `Filter`, `Switch`, `Merge`, `Aggregate`, `Split Out`, `Summarize`, `Date & Time`, `Extract from File`) over `Code` nodes.
- Only use a `Code` node when native nodes cannot express the transform cleanly.

## 2. Frozen I/O Contracts (`contracts/`)
- Freeze trigger, sub-workflow, and webhook schemas in `contracts/` before building nodes.
- Webhook payloads in v3 live under `$json.body`—validate against the frozen contract immediately after the trigger.

## 3. MCP Grounding & Validation
- Ground every node type, version, and parameter via `czlonkowski/n8n-mcp` (`.mcp.json`) or the n8n instance's built-in MCP.
- Validate all workflow JSON files via `npx n8n-workflow-validator --fix --json` (`ci/validate.sh`).

## 4. Banned v3.0 Nodes, Helpers, and Runtime Patterns
Never use any of the following in workflows or deployment scripts:
- **CLI installs**: `npm install -g n8n` / `npx n8n` (always run pinned Docker images via `docker-compose.v3-queue.yml`).
- **Removed/deprecated nodes**: `Function`, `Function Item`, `Item Lists`, `Cron`, `Interval`, `Start`, `HTML Extract`, `Read/Write Binary File` (`Read Binary File`, `Write Binary File`), `Read PDF`, `AI Transform`, and `AI Agent` v1 modes.
- **Removed/banned helpers & sub-workflow sources**: Pyodide `_input`, `$getPairedItem`, `$evaluateExpression()`, and `Local File` / `URL` sub-workflow sources.
- **Banned in Code nodes**: `process.env` and `$helpers` are prohibited inside Code nodes.
- **Python Code nodes**: Must use `pythonNative` task runner with `_items` / `_item` dicts only (never Pyodide `_input`).

## 5. State, Deduplication & Error Handling
- **Deduplication**: Always deduplicate incoming events in **Redis or Postgres** (unique key / `INSERT ... ON CONFLICT DO NOTHING`). Never use `$getWorkflowStaticData` for dedupe or shared state.
- **Error routing**: Use `continueErrorOutput` on sends, payments, and external API writes so failures route to explicit retry/DLQ branches. **Never** use `continueRegularOutput` on sends.

## 6. Graph Size Cap & Modularity
- Cap every workflow graph at **8–10 nodes**.
- Split larger pipelines into typed sub-workflows with explicit input/output schemas in `contracts/`.

## 7. Community Edition SUL Commercial Boundary
- n8n Community Edition is licensed under the **Sustainable Use License (SUL)**:
  - Allowed: internal business operations, internal automations, and consulting/custom builds hosted on the client's own infrastructure for their internal use.
  - **Prohibited without a commercial license**: multi-tenant SaaS resale, white-labeling n8n as a hosted product, or exposing n8n's backend/UI to external paying end-users as a service. Use **Activepieces (MIT)** for multi-tenant/commercial SaaS products.
