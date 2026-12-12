---
name: n8n-automation
description: Build, ground, validate, and operate n8n v3 queue-mode workflows with native-first transforms, frozen I/O contracts, MCP grounding, and Community SUL compliance.
---

# n8n Automation Sub-Kit (v3 Queue Mode)

Use this sub-kit when designing, validating, and deploying **n8n v3** workflows in queue mode (`n8nio/n8n` + `n8nio/runners` + Postgres + Redis).

## Files in This Sub-Kit
- [RULES.md](file:///Users/preetbansal/Downloads/my-workflow/automate/n8n/RULES.md) — Hard v3.0 bans, native-first gatekeeper, dedupe, and Community SUL licensing boundary.
- [.mcp.json](file:///Users/preetbansal/Downloads/my-workflow/automate/n8n/.mcp.json) — Dev/prod `czlonkowski/n8n-mcp` configuration template.
- [ci/validate.sh](file:///Users/preetbansal/Downloads/my-workflow/automate/n8n/ci/validate.sh) — CI validator running `npx n8n-workflow-validator --fix --json` plus v3.0 ban & node-cap checks.
- [docker-compose.v3-queue.yml](file:///Users/preetbansal/Downloads/my-workflow/automate/n8n/docker-compose.v3-queue.yml) — Pinned `n8nio/n8n` + `n8nio/runners` + Postgres + Redis stack with `~/.n8n/storage`.

## Build & Validation Workflow

1. **Freeze I/O contracts first (`contracts/`)**
   - Define input/output JSON schemas or typed payloads in `contracts/` before creating or editing workflow JSON.
2. **Ground every node via MCP**
   - Query `czlonkowski/n8n-mcp` (`.mcp.json`) or the built-in instance MCP to verify exact `type`, `typeVersion`, and parameters. Never guess node schemas.
3. **Pass the Native-First Transform Gatekeeper**
   - Use native nodes (`Edit Fields (Set)`, `Filter`, `Switch`, `Merge`, `Aggregate`, `Split Out`, `Summarize`, `Date & Time`, `HTML`) before adding any `Code` node.
   - Read webhook payloads via `$json.body` (not top-level `$json`).
4. **Cap complexity & isolate side effects**
   - Keep each workflow graph at **8–10 nodes max**; extract sub-steps into typed sub-workflows (`Execute Sub-workflow` by ID/database, never `Local File`/`URL`).
   - Use `continueErrorOutput` on side-effecting send/API nodes (never `continueRegularOutput`).
   - Deduplicate webhooks/events in **Redis or Postgres** (never `$getWorkflowStaticData`).
5. **Validate before commit or import**
   ```bash
   ./ci/validate.sh workflows/
   ```
   - Runs `npx n8n-workflow-validator --fix --json` and enforces all v3.0 node/helper bans.
