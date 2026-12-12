# Local LLM Kit — Upstream Manifest & Integrity Log

All upstream skills inside `local-llm/` were shallow-cloned (`--depth 1 --filter=blob:none`) and copied as **physical files (`rsync -aL` / `cp -RL`)** with **zero symlinks**. Temp directories in `/tmp/local-llm-fetch/` were deleted after copying.

## Verified Upstream Sources & Commit SHAs

| Repository | Verified Commit SHA | Copied Target(s) | Path Adaptations & Notes |
| :--- | :--- | :--- | :--- |
| `https://github.com/panaversity/local-llm-agentic-coding` | `c9dcf2824dc4018e45470015a3c8a300ea479067` | `core/skills/local-llm-agentic-coding/` | Copied root `SKILL.md`, `scripts/`, and `references/`. |
| `https://github.com/huggingface/skills` | `b6c2970abe68217cdca8236c92c1cb82cbb1b0c7` | `core/skills/{hf-mem,hf-cli}`, `embedded-sdks/skills/transformers-js` | Exact `skills/*` paths. |
| `https://github.com/cavit99/mlx-LLM-cheatsheet` | `297a376583906b2e093f3abfd2d4fbc10d7b8599` | `runtimes-sizing/skills/mlx-llm/` | Copied `skills/mlx/` (includes `scripts/mlx_probe.sh`, `scripts/mlx_probe.py`, `references/`, `agents/`). |
| `https://github.com/ggml-org/llama.cpp` | `a48159cd9903ccaaa585f393ec086a0a921d89b5` | `runtimes-sizing/skills/llama-cpp-upstream/{AGENTS.md,SKILL.md}` | Wrapped upstream root `AGENTS.md` with local `SKILL.md` documenting `llama-server` coding/MCP/LLGuidance flags. |
| `https://github.com/datathings/marketplace` | `3c093bf5cf886ce1af6cd767733cfe89b357664d` | `runtimes-sizing/skills/{llamacpp,ollama}/` | Exact `plugins/{llamacpp,ollama}/skills/*`. |
| `https://github.com/vllm-project/vllm-skills` | `c99623410c1531148ff9b39fe1dcb27efbf4bf23` | `runtimes-sizing/skills/{vllm-deploy-simple,vllm-bench-serve,vllm-prefix-cache-bench}/` | Exact `plugins/vllm-skills/skills/*`. |
| `https://github.com/PicoMLX/mlx-swift-lm-skill` | `26344263828790dda11aca2c52b5064925eb2666` | `embedded-sdks/skills/mlx-swift-lm/` | Upstream `mlx-swift-lm/` already shipped uppercase `SKILL.md`. |
| `https://github.com/sliamh11/Deus` | `2f24c38a2ae42d3161492f0729975b286452f4b4` | `tool-calling-agents/skills/add-llama-cpp/` | Exact `.claude/skills/add-llama-cpp/`. |
| `https://github.com/HKUDS/CLI-Anything` | `34f519533bc175d2fe287ab8316b0dd99bb9cc43` | `tool-calling-agents/skills/cli-anything-ollama/` | Exact `skills/cli-anything-ollama/`. |
| `https://github.com/levineam/qmd-skill` | `a2daa499d21d672465af5852caebe68e94d917bc` | `offline-rag/skills/qmd/` | Copied root `SKILL.md`. |
| `https://github.com/lyonzin/knowledge-rag` | `6e3a74574b5789fc2a3a4d029f06ff6a5bda22ab` | `offline-rag/skills/knowledge-rag/` | Copied full `skills/` multi-category pack and added top-level `SKILL.md` router (`knowledge-rag/SKILL.md`). |
| `https://github.com/Neywa-Labs/mlx-vlm` | `502f350f3aa86d38e1bf34f2d6cc4884e432f04f` | `multimodal-voice/skills/mlx-vlm/` | Copied upstream `skills/skills/` sub-skills and added top-level `SKILL.md` router (`mlx-vlm/SKILL.md`). |
| `https://github.com/moonshine-ai/moonshine` | `d8d8fa29d05ca67441a7719e70099f9f48917a93` | `multimodal-voice/skills/moonshine-voice/` | Exact `.agents/skills/moonshine-voice/`. |
| `https://github.com/sybil-solutions/inference-optimisation-skill` | `fda968e7fc1996aa23c67139c755fe541c9d4be0` | `from-scratch/skills/inference-optimisation/` | Exact `skills/inference-optimisation/` (incl. `references/` & `scripts/`). |
| `https://github.com/ashhart/TensorFold` | `903c7d8b4918762d776f9add2da7bcb65461b6a5` | `from-scratch/skills/tensorfold-zig/{AGENTS.md,SKILL.md}` | Wrapped upstream root `AGENTS.md` with local `SKILL.md` referencing native parity gates. |

## Authored Kit Assets & 2026 Blocklist Compliance
- Authored [AGENTS.local-llm.md](file:///Users/preetbansal/Downloads/my-workflow/local-llm/core/AGENTS.local-llm.md) (`core/` router, <120 lines), 5 rules (`core/rules/01..05*.md`), 3 guardrail scripts (`hardware_probe.sh`, `verify_local_endpoint.py`, `airgap_audit.sh`), active MCP template (`mcp-servers.local-llm.template.json`), overlay templates, `golden_logit_gate.py`, `PROJECT_BRAIN.local-llm.template.md`, `README.md`, and `bootstrap-local-llm.sh`.
- **2026 Blocklist & Canonical Orgs Verified:** Zero vendored files or templates recommend `TGI`, `exllamav2`, `janhq/cortex`, `gpt4all`, `Roo-Code`, `continue`, `piper`, `chatterbox`, `mark3labs/mcphost`, `NightTrek/Ollama-mcp`, `ml-explore/mlx-examples` (`mlx-whisper`), `candle-paged-attention`, `microsoft/graphrag`, or unpinned `pip install litellm`. All org slugs use verified 2026 canonical owners (`Neywa-Labs/*`, `mflux-community/mflux`, `moonshine-ai/moonshine`, `Comfy-Org/ComfyUI`, `aaif-goose/goose`, `ggml-org/*`).
