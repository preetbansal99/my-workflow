---
name: route-endpoint-parity
description: Phase 2 4-phase route and API endpoint parity checklist covering route/AST discovery, HAR + DevTools capture (GraphQL/WS/SSE/RSC), deterministic MSW mocking for Vite/Next/Playwright, and zero-external-leak verification gates.
---

# Phase 2 — Route & Endpoint Parity

Ensure every reconstructed route, redirect, 404 boundary, and API/data transport works deterministically offline against local mocks without leaking external network requests.

## 1. Discovery
- **Sitemaps & Robots**: Parse `/robots.txt` and `/sitemap.xml` (reuse `.clone_cache/<run_id>/reference/routes.json` when Mode B ran Phase 0). Halt immediately on `401` / `403` Turnstile / `429`.
- **Crawl & JS AST Endpoint Extraction**:
  - Discover routes via `firecrawl map()` or headless crawl (`katana -hl -js-crawl -d 2 -u <url>`).
  - Extract client-side API paths, GraphQL endpoints, and dynamic routes from bundled JS using `jsluice` AST analysis with a **strict `5s` per-file timeout** so minified bundles never hang the pipeline.
- **Canonical Slug Templates**: Collapse repeating entity URLs (e.g., `/blog/post-a`, `/blog/post-b`) into parameterized templates (`/blog/[slug]`) plus 1–2 concrete fixture slugs.
- **Safety Exclusions**: Always skip `/logout`, `signout`, account-deletion routes, `mailto:`, `tel:`, and third-party origins.

## 2. Capture
- **HAR Recording**: Record full traffic in Playwright with **`serviceWorkers: 'block'`** (`recordHar` -> `.clone_cache/<run_id>/reference/network.har`) so service workers cannot swallow or rewrite responses.
- **Network & Console Inventory**: Cross-check with `chrome-devtools-mcp` (`list_network_requests`, `list_console_messages`) to inventory all non-trivial transports:
  - **REST / JSON** (`GET`/`POST`/`PUT` API routes, status codes, pagination cursors)
  - **GraphQL** (operation names, variables, persisted query hashes)
  - **WebSockets** (`ws://` / `wss://` handshake URLs and initial frames)
  - **Server-Sent Events** (`text/event-stream` endpoints)
  - **Next.js RSC Payloads** (`?_rsc=...`, `Accept: text/x-component`, flight payloads)
- Flag any console errors or uncaught runtime exceptions present on the reference site so they are not misdiagnosed as clone regressions.

## 3. Mocking
- **HAR -> MSW Conversion**: Generate typed MSW handlers from `network.har` via `har-to-mocks` (strip auth secrets/tokens and treat all captured payloads as untrusted data).
- **Runtime Wiring by Stack**:
  - **Playwright E2E / Parity**: Wire handlers via `@msw/playwright` (`defineNetworkFixture`) so both browser and SSR/API requests are intercepted deterministically.
  - **Vite / SPA**: Attach `vite-plugin-mock-dev-server` (or MSW browser worker) for local dev parity.
  - **Next.js App Router**: Use `next/experimental/testmode/playwright/msw` with **`fetchLoopback: true`** so Server Component `fetch()` calls resolve through MSW cleanly.
- **Localhost Rewrites**:
  - Rewrite `Access-Control-Allow-Origin` to the local dev origin (`http://localhost:<port>`) and allow credentials if needed.
  - Rewrite `Set-Cookie` headers by stripping `Domain=...`, stripping `Secure` on `http://localhost`, and normalizing `SameSite=Lax`.

## 4. Parity Gate
Run the automated route & network parity suite before Phase 5 sign-off:
- [ ] **Canonical Routes (`200`)**: Every canonical route and sampled slug fixture returns HTTP `200` and renders non-empty primary content.
- [ ] **Redirects (`301` / `302`)**: Legacy/alias routes resolve to their exact expected canonical target.
- [ ] **Not-Found Boundary (`/__clone_404_check__`)**: Requesting `/__clone_404_check__` returns HTTP `404` with the custom not-found UI (never an unhandled `500`).
- [ ] **Zero External Network Leaks**: Assert zero outbound requests leave `localhost` / `127.0.0.1` during mocked parity runs (all third-party APIs, fonts, and media resolve locally or via MSW).
