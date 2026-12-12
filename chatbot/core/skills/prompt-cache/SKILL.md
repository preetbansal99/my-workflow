---
name: prompt-cache
description: "Prompt caching & KV-cache hygiene for LLM harnesses and gateways. Bundles prefix-stability skills plus tools/check_cache.py verification."
---

# Prompt Cache Skills & Checker

> Packaged from `OnlyTerp/prompt-cache-skills`.

- Consult `AGENTS.md` in this directory for harness detection and prefix-caching patch patterns.
- Run `python3 tools/check_cache.py` against prompt traces or payloads to audit volatile prefix mutations and cache breakpoints.
- Individual harness patches live under `skills/` inside this directory.
