---
name: browser-automation
description: Hardened browser automation kit using CLI-first tools (agent-browser, playwright-cli), AX-tree observation, deterministic script compilation, stealth escalation, and sandboxed Playwright execution.
---

# Browser Automation Skill

Use browser automation only after checking for a direct HTTP/JSON API. Prefer stateless CLI + Skills over heavy MCP tool schemas, compile explorations into deterministic Playwright scripts, and isolate every session in a hardened non-root container.

## Workflow Decision Tree

1. **Hidden JSON API Check First**
   - Inspect DevTools Network (or run a quick `chrome-devtools-mcp` trace) for XHR/fetch JSON endpoints, GraphQL queries, or RSS/feeds.
   - If a clean JSON/HTTP endpoint exists, use `curl`/`httpx`/a `data-pipelines` script instead of driving a browser.
2. **CLI + Skills First (Before MCP)**
   - Default to `vercel-labs/agent-browser` or `playwright-cli` invoked via shell/skills for navigation, snapshots, and form actions.
   - Reserve `chrome-devtools-mcp` strictly for live network request inspection, console error debugging, or performance traces.
3. **3-Stage Lifecycle: Explore -> Compile -> Self-Heal**
   - **Stage 1 (Explore Once):** Use `agent-browser` / `playwright-cli` to discover selectors, state transitions, and auth flows.
   - **Stage 2 (Compile):** Emit a deterministic Playwright (or Stagehand-cached) script (`explore-to-script.ts`) with explicit timeouts, locator fallbacks, and assertions. Zero LLM tokens per run in steady state.
   - **Stage 3 (Self-Heal on Drift):** On selector/layout drift, fall back to a bounded AI repair pass (Stagehand / `browser-use>=1.0.12`), update the compiled script, and re-verify.

## 3-Tier Observation Ladder

Always observe at the lowest token cost tier that provides sufficient signal:
1. **Tier 1 — Accessibility Tree (`@e1` refs):** Snapshot the AX tree (`agent-browser snapshot -i`) and interact via compact `@eN` element refs. **Always re-snapshot after any DOM mutation** (clicks, submits, route changes, modal opens).
2. **Tier 2 — DOM / Markdown Extract:** Use targeted DOM queries or Firecrawl Markdown extraction when reading long-form content not exposed cleanly in the AX tree.
3. **Tier 3 — Screenshots (Last Resort):** Capture viewport screenshots only for canvas/WebGL/visual verification or when Tiers 1–2 cannot disambiguate layout.

## Authentication & Session Persistence

- Persist sessions with Playwright `storageState({ path, indexedDB: true })` so cookies, `localStorage`, and `IndexedDB` tokens survive restarts.
- Validate session health before running workflow steps by probing an identity endpoint (e.g., `GET /api/me` returning HTTP 200 and expected user claims) before falling back to interactive login.

## Stealth & Anti-Bot Escalation Ladder

Escalate only as needed:
1. Standard Playwright (`playwright-cli` / compiled Playwright) with realistic viewport & locale.
2. Local stealth engines: **Patchright** (CDP leak fixes) or **Camoufox** (anti-detect Firefox).
3. Managed cloud stealth: **Steel** or **Browser Use Cloud** when residential proxies, TLS fingerprint rotation, or managed CAPTCHA/session infrastructure is legitimately required.

## Security & Supply Chain

- Enforce `allowed_domains` allowlists on every agent-driven browser session; block `file://`, `chrome://`, and metadata IPs (`169.254.169.254`).
- Require explicit human confirmation before any destructive or external write action (purchases, deletes, form submissions with side effects, credential changes).
- Pin `browser-use>=1.0.12` to remediate **CVE-2026-136452** (domain/navigation bypass and unsafe execution vectors).
- Run containerized browsers via `Dockerfile.playwright-hardened` (`--user pwuser`, `--init`, `--ipc=host`, seccomp profile, never `--no-sandbox`).
