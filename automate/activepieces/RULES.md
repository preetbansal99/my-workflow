# Activepieces Hard Rules & Guardrails

1. **MIT Community Edition & TypeScript Piece Standard**
   - Use **Activepieces MIT Community Edition** for embeddable or multi-tenant commercial automation where SUL-licensed engines are prohibited.
   - Author custom integrations as typed **TypeScript pieces** (`@activepieces/pieces-framework`)—keep credentials in piece auth props, never hardcoded in flow JSON.

2. **Minimum Host Memory (`4 GB+ RAM`)**
   - Provision at least **4 GB+ RAM** (prefer 4–8 GB) before starting App + Postgres + Redis; smaller nodes OOM during piece installation or sandboxed code execution.

3. **Lock `AP_ENCRYPTION_KEY` (`chmod 600 .env`)**
   - Store `AP_ENCRYPTION_KEY` in `.env` with `chmod 600 .env` and back it up alongside database snapshots.
   - **Never rotate `AP_ENCRYPTION_KEY` in-place**: rotating it immediately invalidates every encrypted connection and credential in Postgres.

4. **Programmatic Flow Seeding (`POST /v1/flows`)**
   - Version flow templates in Git and seed them via `POST /v1/flows` during environment bootstrap rather than manual UI edits in production.

5. **External MCP Bridge Rules (`mcp-bridges.json`)**
   - **Make (25s timeout rule)**: Make MCP calls time out after **25 seconds**. Never run long-running scenarios synchronously over Make MCP—dispatch an async trigger/job ID and poll completion status.
   - **Zapier & Pipedream Connect**: Scope bridge tokens to least-privilege actions/tools and never pass raw end-user secrets through unauthenticated MCP URLs.
