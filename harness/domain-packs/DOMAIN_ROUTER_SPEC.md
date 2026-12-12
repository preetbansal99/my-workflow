# Domain Router Specification (Isolated Subagent Packs)

> Inspired by `alirezarezvani/claude-skills` and `paperclipai/paperclip`: keep the main harness loop clean by routing specialized domain missions into isolated subagents carrying ONE matched `SKILL.md` pack at a time.

## 1. Dispatcher Architecture
1. **Never preload marketing, SEO, sales, or browser automation instructions into the base system prompt.**
2. Route domain work via:
   - Intent detection (`skill` / router table) -> spawns an isolated subagent (`task`) with scoped workspace access and the single target skill pack.
   - Return only structured deliverables or concise artifacts + file pointers back to the parent session.

## 2. Domain Subagent Routing Table

| Domain Lane | Trigger Signals | Bundled `SKILL.md` Packs | Output / Verification Expectation |
| --- | --- | --- | --- |
| **Marketing & CRO** | Landing copy, cold outbound, funnel conversion, GTM launch, tracking | `copywriting`, `cold-email`, `analytics`, `cro`, `content-strategy`, `launch` (`coreyhaines31/marketingskills`) | Real product truth only (zero invented stats/testimonials); clear CTA & measurable tracking events |
| **SEO & GEO** | Technical SEO audit, schema, internal linking, AI search visibility | `seo` (`AgriciDaniel/claude-seo` orchestrator) | Verified structured data, Core Web Vitals checks, real crawl findings |
| **Outbound & Sales** | Account research, prospecting, lead scoring, follow-up sequences | `sales-orchestrator` (`Salesably/salesably-marketplace`) | Structured account brief, deterministic CRM constraints, zero hallucinated contacts |
| **Deep Research** | Multi-source technical/market synthesis with citations | `deep-research` (`google-gemini/demolab`) | Multi-hop verified sources with inline URL citations stored in disk reports |
| **Browser & Web Crawl** | Interactive browser tasks, E2E UI verification, docs/site scraping | `browser-use`, `playwright-cli`, `agent-browser`, `firecrawl-crawl` (+ `stagehand`) | Headless/sandboxed execution; domain allowlist enforced; large scrapes written to `.harness/scratch/` |
