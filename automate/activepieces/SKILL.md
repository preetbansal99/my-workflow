---
name: activepieces-automation
description: Deploy and build MIT-licensed Activepieces TypeScript pieces, programmatic POST /v1/flows seeding, and MCP bridges for Make, Zapier, and Pipedream Connect.
---

# Activepieces Automation Sub-Kit (MIT Community Edition)

Use this sub-kit when building **MIT-licensed** workflow automation, custom TypeScript pieces, or commercial multi-tenant automation backends where n8n's SUL license cannot be used.

## Files in This Sub-Kit
- [RULES.md](file:///Users/preetbansal/Downloads/my-workflow/automate/activepieces/RULES.md) — Licensing, memory floor, `AP_ENCRYPTION_KEY` lock, flow seeding, and MCP bridge timeout rules.
- [docker-compose.yml](file:///Users/preetbansal/Downloads/my-workflow/automate/activepieces/docker-compose.yml) — Activepieces App + Postgres + Redis stack.
- [mcp-bridges.json](file:///Users/preetbansal/Downloads/my-workflow/automate/activepieces/mcp-bridges.json) — Bridge configuration templates for Zapier, Make, and Pipedream Connect.

## Operational Workflow

1. **Provision host & lock encryption key first**
   - Ensure **4 GB+ RAM** minimum on the host (App + Postgres + Redis + piece sandboxes).
   - Generate `AP_ENCRYPTION_KEY` (16-byte / 32-hex-char secret) into `.env` and lock permissions:
     ```bash
     chmod 600 .env
     ```
   - Never rotate `AP_ENCRYPTION_KEY` on a live database—doing so permanently breaks all stored OAuth/API connections.

2. **Author custom integrations as MIT TypeScript pieces**
   - Build custom actions/triggers using the TypeScript piece SDK (`@activepieces/pieces-framework`) with Zod/Property validation and explicit error handling.

3. **Seed flows programmatically**
   - Bootstrap environment flows via `POST /v1/flows` (authenticated with project API key / bearer token) rather than manual UI click-ops.

4. **Bridge external SaaS connectors via MCP (`mcp-bridges.json`)**
   - Connect Zapier, Make, or Pipedream Connect MCP bridges when an integration is missing locally.
   - For **Make** scenarios exceeding 25 seconds, trigger asynchronously and **poll status** instead of blocking on a single MCP tool call (Make enforces a 25s MCP timeout).
