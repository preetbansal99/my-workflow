# Browser Automation Rules

1. **API Before Browser:** Never automate a UI flow until you have verified no hidden JSON/GraphQL/REST endpoint serves the same data or mutation.
2. **CLI+Skills Over MCP:** Use `vercel-labs/agent-browser` or `playwright-cli` for routine driving. Attach `chrome-devtools-mcp` only for live network/console debugging.
3. **Compile After Exploration:** Never leave recurring browser workflows as open-ended LLM loops. Compile explored flows into deterministic Playwright/Stagehand scripts (`explore-to-script.ts`) and self-heal only on drift.
4. **Observation Ladder:** Follow `AX tree (@e1)` -> `DOM / Firecrawl MD` -> `screenshots last`. Never send full-page screenshots when AX refs suffice.
5. **Re-Snapshot After Mutations:** Stale `@eN` refs cause silent misclicks. Re-snapshot the accessibility tree after every click, navigation, input submission, or async DOM update.
6. **Session Verification:** Save auth with `storageState({ path, indexedDB: true })` and verify via `/api/me` (or equivalent auth endpoint) at startup instead of re-logging in blindly.
7. **Stealth Escalation Order:** Start with standard Playwright -> escalate to Patchright or Camoufox -> escalate to Steel or Browser Use Cloud only when blocked by fingerprinting/IP checks.
8. **Domain Allowlist & Write Gate:** Always configure `allowed_domains` (deny internal/link-local/cloud metadata hosts). Pause for explicit human approval before irreversible writes or financial/state-changing submits.
9. **Patched Dependencies:** Require `browser-use>=1.0.12` (CVE-2026-136452 fix). Never run unpinned browser-agent packages.
10. **Container Hardening:** Always run Playwright containers with `--user pwuser`, `--init`, `--ipc=host`, and `--security-opt seccomp=seccomp_profile.json` (or unprivileged user namespaces). **Never pass `--no-sandbox` to Chromium.**
