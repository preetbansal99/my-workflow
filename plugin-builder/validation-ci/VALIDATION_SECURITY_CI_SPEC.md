# Validation, Security Scanning & Multi-Registry CI Specification

> No universal plugin ships to registries until every manifest, skill, MCP tool schema, security scan, and eval benchmark passes cleanly.

## 1. Local & CI Validation Pipeline
1. **Manifest Drift Check:**
   - `node manifests/generate-manifests.mjs --check` verifies all generated target files match `plugin.source.json` byte-for-byte.
2. **Skill Format & Spec Validation (`skills-ref` / `skill-eval`):**
   - Run `skills-ref validate skills/*` to verify uppercase `SKILL.md`, valid YAML frontmatter (`name`, `description`), `< 500` lines, and matching folder slugs.
3. **MCP Protocol & Tool Verification (`@modelcontextprotocol/inspector`):**
   - Run `npx @modelcontextprotocol/inspector --cli node dist/server.js --stdio --method tools/list` (or `--verify` smoke test) guaranteeing clean `stdout` JSON-RPC framing and non-empty schemas.
4. **Static Security & Supply-Chain Scanning:**
   - **`cisco-ai-defense/skill-scanner`** — scans `SKILL.md` + `scripts/` for hidden prompt injection, exfiltration patterns, and risky shell constructs.
   - **`snyk/agent-scan`** (formerly `invariantlabs-ai/mcp-scan`) — checks MCP tool descriptions for tool-poisoning / rug-pull patterns and pin integrity.
   - Pair with **`trojan-skill-hunter`**, **`plugin-validator`**, and **`claude-mcp-sentinel`** agents/skills before release.
5. **Behavioral & Regression Evals (`skilljack-evals` / `promptfoo`):**
   - Verify skill trigger accuracy and positive benchmark lift over unassisted baseline.

## 2. Artifact Packaging & Tag-Gated OIDC Publishing
On version tag push (`v*`), CI builds and publishes deterministically using trusted **OIDC** (avoiding long-lived PATs where registries support OIDC):
- **`.mcpb` Bundle:** `npx @anthropic-ai/mcpb pack` -> attach `<slug>-vX.Y.Z.mcpb` to GitHub Release.
- **Per-Skill `.zip` Archives (`<= 100 MB`):** Zip each `skills/<name>/` for Gemini Web, Claude.ai web skill upload, and Cherry Studio.
- **Registries:** `mcp-publisher` (Official MCP Registry), **`clawhub`** (`skill-publish.yml` / `package-publish.yml`), **npm / PyPI** (`id-token: write` trusted publishing), **`skills.sh`**, and signed GitHub Releases.
