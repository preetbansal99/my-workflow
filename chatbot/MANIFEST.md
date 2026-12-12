# Enterprise Company Chatbot Workflow Kit — Source Manifest

Every file inside `/Users/preetbansal/Downloads/my-workflow/chatbot/` is a standalone physical copy (`cp -R` / `rsync -aL`) with **zero symlinks**.

## Inventory Summary

| Module | Skills | Agents | Rules | Specs | Templates | Workflows |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `core/` | 25 | 4 | 5 | 4 | 1 | 0 |
| `ts-saas/` | 31 | 0 | 0 | 0 | 1 | 0 |
| `python-enterprise/` | 3 | 0 | 0 | 0 | 0 | 0 |
| `omnichannel-handoff/` | 30 | 0 | 0 | 0 | 0 | 0 |
| `voice/` | 39 | 0 | 0 | 0 | 0 | 0 |
| `evals-security/` | 15 | 0 | 0 | 0 | 0 | 1 |
| **Total** | **143** | **4** | **5** | **4** | **2** | **1** |

## Local Sources Copied Physically

- **Rules (from `../../.agents/rules/`):** `loop-mode.md`, `ponytail.md`, `graphify.md` -> `core/rules/`
- **Template (from `../../PROJECT_BRAIN.template.md`):** `PROJECT_BRAIN.template.md` -> `core/PROJECT_BRAIN.template.md`
- **Skills (from `../../skills-library/`):**
  - `core/skills/`: `subagent-driven-development`, `dispatching-parallel-agents`, `verification-before-completion`, `architect-review`, `test-automator`, `api-design-principles`, `openapi-spec-generation`

## Upstream GitHub Sources & Fallback / Path Adaptation Log

All 46 upstream GitHub repositories were fetched cleanly into `/tmp/chatbot-kit-fetch/` and removed immediately after physical copying. Adapted or fallback upstream paths:

1. **`stripe/ai` (`upgrade-stripe`):**
   - **Fallback:** `skills/upgrade-stripe/` does not exist in upstream `stripe/ai`. Copied `skills/stripe-best-practices` as specified, plus `skills/stripe-pay` and `skills/stripe-docs` as verified replacements.
2. **`OnlyTerp/prompt-cache-skills` (`prompt-cache` + `tools/check_cache.py`):**
   - Upstream places harness patches under `skills/<slug>/SKILL.md` with `AGENTS.md` and `tools/check_cache.py` at repo root rather than a single top-level `prompt-cache/SKILL.md`. Bundled `AGENTS.md`, `tools/check_cache.py`, and all 13 non-template `skills/*` directories inside `core/skills/prompt-cache/` with an entrypoint `SKILL.md`.
3. **`trailofbits/skills` (`insecure-defaults` & `spec-to-code-compliance`):**
   - `spec-to-code-compliance` lives under `plugins/spec-to-code-compliance/skills/spec-to-code-compliance/`.
   - **Fallback (`insecure-defaults`):** Upstream `plugins/insecure-defaults/` contains `README.md`, `commands/audit.md`, `references/`, `tests/`, and `workflows/audit.js` at plugin root with no `skills/` folder. Copied the entire plugin folder into `python-enterprise/skills/insecure-defaults/` with a wrapper `SKILL.md`.
4. **`restatedev/agentlib` (`restate-agents`):**
   - **Adaptation:** Upstream organizes Restate agent skills under `plugins/restate-harness/skills/restate-harness/` and `plugins/restate-harness/skills/restate-gen-sdk/`. Copied `restate-harness` -> `ts-saas/skills/restate-agents/` and `restate-gen-sdk` -> `ts-saas/skills/restate-gen-sdk/`.
5. **`vercel/ai` (`.agents/skills` symlink & `packages/ai/AGENTS.md`):**
   - `.agents/skills` is a relative symlink to `../skills`; dereferenced and copied `skills/ai-sdk` (plus bundled `packages/ai/AGENTS.md`) and `skills/migrate-ai-sdk-v6-to-v7` directly.
6. **`assistant-ui/skills` (17 skills):**
   - Lives at `assistant-ui/skills/*`; normalized sub-skill directory names as `assistant-ui` and `assistant-ui-<name>` to avoid collisions with generic folders (`setup`, `cloud`, `tools`, `markdown`).
7. **`forcedotcom/sf-skills` (`salesforce-development` & `agentforce-adlc`):**
   - Upstream structures them as plugins under `plugins/builder/agentforce-adlc/skills/*` (7 atomic skills, copied directly into `omnichannel-handoff/skills/`) and `plugins/builder/salesforce-development/skills/*` (38 atomic skills, bundled under `omnichannel-handoff/skills/salesforce-development/skills/` with an entrypoint `salesforce-development/SKILL.md`).
8. **`RobStrayer/voice-agent-skills` (13 cross-provider voice skills):**
   - **Path discovery:** Cross-provider skills (`voice-stack-selection`, `voice-conversation-design`, `voice-turn-taking`, `voice-latency-audit`, `voice-call-reliability`, `voice-phone-compliance`, `voice-agent-security`, plus 6 sibling voice skills) reside at `plugins/voice-foundations/skills/voice-*/` rather than top-level `skills/`. All 13 were copied cleanly into `voice/skills/`.
9. **`pipecat-ai/skills` & `deepgram/skills`:**
   - Normalized `pipecat-ai/skills/skills/{init,deploy,talk}` -> `voice/skills/pipecat-{init,deploy,talk}` and `deepgram/skills/skills/{voice-agent,speech-to-text,text-to-speech}` -> `voice/skills/deepgram-*` to avoid naming collisions.
10. **`confident-ai/confident-skills` (`confident-eval-setup`, `confident-trace`, `confident-failure-modes`):**
    - Upstream stores these under `plugins/confident-eval-setup/skills/confident-eval-setup`, `plugins/confident-trace/skills/confident-tracing` (copied as `confident-trace`), and `plugins/confident-platform/skills/confident-failure-modes`.
11. **`Arize-ai/phoenix` (`docs/phoenix/skill.md` + `skills/phoenix-*`):**
    - Copied `docs/phoenix/skill.md` -> `evals-security/skills/arize-phoenix/SKILL.md`, plus `skills/{phoenix-evals,phoenix-experiments,phoenix-tracing,phoenix-judge-alignment,phoenix-error-analysis}`.
12. **`microsoft/postgres-skills`:**
    - Official plugin skills live at `plugin/skills/postgresql-best-practices` and `plugin/skills/pg-graph` (copied cleanly alongside `davila7/claude-code-templates` `saas-multi-tenant`).

## Full Upstream Mapping by Module

- **`core/`:** `docling-project/docling`, `qdrant/skills`, `cocoindex-io/cocoindex`, `firecrawl/cli`, `Goodnight77/rag-skills`, `markus41/claude`, `magnus919/agent-skills`, `microsoft/postgres-skills`, `davila7/claude-code-templates`, `sickn33/agentic-awesome-skills`, `OnlyTerp/prompt-cache-skills`, `semgrep/skills`, `patricio0312rev/skills`, `NickCrew/claude-cortex`, `VoltAgent/awesome-claude-code-subagents`.
- **`ts-saas/`:** `vercel/ai`, `assistant-ui/skills`, `CopilotKit/CopilotKit`, `vercel/streamdown`, `restatedev/agentlib`.
- **`python-enterprise/`:** `authzed/authzed-marketplace`, `trailofbits/skills`.
- **`omnichannel-handoff/`:** `stripe/ai`, `Shopify/agent-skills`, `TomGranot/hubspot-admin-skills`, `forcedotcom/sf-skills`, `andmarios/zendesk-skill`, `intercom/intercom-plugin`, `intercom/claude-plugin-external`, `resend/resend-skills`, `n8n-io/skills`, `composio-community/skills`, `roedyrustam/vibes-plug`, `lionelsimai/claude-skills-collection`.
- **`voice/`:** `livekit/agent-skills`, `pipecat-ai/skills`, `RobStrayer/voice-agent-skills`, `twilio/ai`, `deepgram/skills`.
- **`evals-security/`:** `promptfoo/promptfoo`, `PramodDutta/qaskills`, `langfuse/skills`, `confident-ai/confident-skills`, `braintrustdata/braintrust-skills`, `Arize-ai/phoenix`.
