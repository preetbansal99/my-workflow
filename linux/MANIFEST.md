# Linux Desktop Workflow Kit — Source Manifest

Every file inside `/Users/preetbansal/Downloads/my-workflow/linux/` is a standalone physical copy (`cp -R` / `rsync -aL`) with **zero symlinks**.

## Inventory Summary

| Module | Skills | Agents | Rules | Specs | Workflows |
| --- | ---: | ---: | ---: | ---: | ---: |
| `core/` | 32 | 4 | 4 | 4 | 0 |
| `gtk4/` | 5 | 0 | 0 | 0 | 0 |
| `qt6/` | 11 | 1 | 0 | 0 | 0 |
| `rust-native/` | 8 | 0 | 0 | 0 | 0 |
| `tauri/` | 16 | 1 | 0 | 0 | 0 |
| `electron/` | 3 | 1 | 0 | 0 | 0 |
| `macos-bridge/` | 0 | 0 | 0 | 0 | 1 |
| **Total** | **75** | **7** | **4** | **4** | **1** |

## Local Sources Copied Physically

- **Rules (from `../../.agents/rules/`):** `loop-mode.md`, `ponytail.md`, `graphify.md` -> `core/rules/`
- **Template (from `../../PROJECT_BRAIN.template.md`):** `PROJECT_BRAIN.template.md` -> `core/PROJECT_BRAIN.template.md`
- **Skills (from `../../skills-library/`):**
  - `core/skills/`: `subagent-driven-development`, `dispatching-parallel-agents`, `verification-before-completion`, `architect-review`, `test-automator`
  - `rust-native/skills/`: `rust-pro`, `rust-async-patterns`
  - `tauri/skills/`: `rust-pro`, `rust-async-patterns`
  - `electron/skills/`: `electron-development`

## Upstream GitHub Sources & Fallback Log

All listed upstream sources cloned cleanly via shallow sparse checkouts and `/tmp/linux-kit-fetch/` was deleted afterward. Upstream path adaptations/fallbacks:

1. **`trailofbits/skills` (`c-review`, `rust-review`, `zeroize-audit`, `address-sanitizer`, `libfuzzer`, `insecure-defaults`):**
   - `c-review`, `rust-review`, and `zeroize-audit` live under `plugins/<name>/skills/<name>/` (also copied `plugins/c-review/AGENTS.md` into `core/skills/c-review/`).
   - `address-sanitizer` and `libfuzzer` live under `plugins/testing-handbook-skills/skills/<name>/`.
   - **Fallback (`insecure-defaults`):** Upstream `plugins/insecure-defaults/` contains `README.md`, `commands/audit.md`, `references/`, `tests/`, and `workflows/audit.js` directly at the plugin root with no `skills/` subdirectory or `SKILL.md`. Copied the full plugin directory to `core/skills/insecure-defaults/` and added a thin `SKILL.md` wrapper referencing the bundled `commands/audit.md` and `references/`.
2. **`nhooey/nix-skills` (`nix-flakes` & `nix-language-packaging`):**
   - **Fallback (`nix-language-packaging`):** Upstream contains `skills/nix-flakes/SKILL.md` plus root `AGENTS.md`, while language packaging guidance resides inside `skills/nix-flakes/references/language-packaging.md` rather than a separate top-level `skills/nix-language-packaging/` folder. Preserved `references/language-packaging.md` and `AGENTS.md` inside `core/skills/nix-flakes/`.
3. **`patrickjaja/claude-desktop-extra` (`.claude/skills/linux`):**
   - Stored as `core/skills/linux-desktop/` for clarity alongside stack overlays.
4. **`vercel-labs/agent-browser` (`skill-data/electron`):**
   - Stored as `electron/skills/electron-agent-browser/` to keep naming unambiguous inside a merged `.agents/skills/` folder.
5. **`gist.github.com/james2doyle/20a45c2d3f853a1d6114d7bad7b2fafb`:**
   - Single-file gist `SKILL.md` saved into `gtk4/skills/gtk-blueprint/SKILL.md`.
6. **`cesarandreslopez/tauri-agent-tools`:**
   - Copied `.agents/skills/{tauri-agent-tools,tauri-bridge-setup,tauri-debug-quickstart}` into `tauri/skills/` and bundled its `AGENTS.md` as `tauri/AGENTS.tauri-agent-tools.md` (included automatically when bootstrapping `--stack tauri`).

## Full Upstream Mapping by Module

- **`core/`:** `patrickjaja/claude-desktop-extra`, `nightdevil00/Documentation`, `rknall/claude-skills`, `martinholovsky/SOTA-skills`, `FlorianBruniaux/claude-code-ultimate-guide` (`sandbox-status`, `ci-tests`), `trailofbits/skills`, `sickn33/agentic-awesome-skills`, `stas00/the-art-of-debugging`, `vercel-labs/agent-desktop` (`agent-desktop`, `agent-desktop-linux`), `AppImageCommunity/AppImagePackaging` (5 skills), `enihcam/aur-skills` (`aur-guides`, `aur-pkgbuild`, `aur-package-guidelines`, `aur-audit`, `aur-submission`), `nhooey/nix-skills`, and `VoltAgent/awesome-claude-code-subagents` (`security-auditor.md`, `qa-expert.md`, `test-automator.md`, `debugger.md`).
- **`gtk4/`:** `hanthor/gnome-gui-spec`, `eshanized/SysWright` (`gtk-engineering` + `references/libadwaita.md`), `james2doyle` Blueprint gist, `alex-oleshkevich/gtk-mcp`, `ekala-project/corepkgs` (`meson`).
- **`qt6/`:** `TheQtCompanyRnD/agent-skills` (8 skills), `CodeAtCode/oss-ai-skills` (`frameworks/pyqt`), `isac322/kwin-mcp`, `com55/pyside6-mcp`, `VoltAgent/awesome-claude-code-subagents` (`cpp-pro.md`).
- **`rust-native/`:** `slint-ui/ai-plugins`, `Lucas-BRT/rupicola`, `longbridge/gpui-kit` (`gpui-kit`, `gpui-kit-design-guides`), `Josmolmor/skills` (`rust-egui-guidelines`), `fusengine/codex` (`rust-testing-quality`).
- **`tauri/`:** `full-stack-skills/tauri-skills` (10 skills), `dchuk/claude-code-tauri-skills`, `nodnarbnitram/claude-code-extensions` (`tauri-v2-expert.md`), `cesarandreslopez/tauri-agent-tools`.
- **`electron/`:** `OpenHands/OpenHands` (`desktop-electron`), `vercel-labs/agent-browser` (`electron`), `VoltAgent/awesome-claude-code-subagents` (`electron-pro.md`).
