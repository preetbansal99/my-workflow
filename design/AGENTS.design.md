# Design & Anti-Slop Overlay Routing (`AGENTS.design.md`)

Use this router to pick the exact design skill pipeline for each UI surface while respecting `design-quality-gates.md`.

---

## Mode 1: Web App / Dashboard / Tauri / Electron UI
1. **Primitives & App Chrome:** Build UI components and page templates with **Astryx** (`astryx-guide` skill — React 19+, pre-built CSS imports, 7 built-in themes, `swizzle` when custom internals are needed).
2. **Technical Diagrams (Only If Needed):** Use **Hairline** (`hairline-create` / `hairline-adopt`) exclusively for crisp, interactive isometric architecture/pipeline diagrams—never use generic stock/AI illustrations for technical flows.
3. **Final Polish & Token Unification:** Run **Unslop** (`/unslop`) across every finished screen in a real browser/WebView to eliminate spacing drift, contrast issues, and AI-slop tells.

---

## Mode 2: Landing / Marketing / Launch Page
1. **Material, Layout & Job-First Build:** Start with **Hallmark** (`/hallmark`, `/hallmark redesign <path>`, or `/hallmark audit <path>`) to select a coherent material/theme and structure the page around the visitor's primary action.
2. **Interactive Technical Diagrams:** Add custom isometric/flow diagrams with **Hairline** (`hairline-create` / `hairline-adopt`) where technical explanation helps conversion.
3. **Optional Interactive Blocks (`21st.dev`):** Pull **at most 1–2** high-impact interactive components via **21st.dev** (`21st search` / `21st add` or `mcp.21st.template.json`), **never** dumping mismatched third-party styles unadapted.
4. **Final Unification:** Run **Unslop** (`/unslop`) to unify all tokens, typography, spacing, and responsiveness across Hallmark, Hairline, and 21st blocks.

---

## Mode 3: Existing / Vibecoded UI Cleanup
- Run **Unslop** (`/unslop`) pass-by-pass on the rendered pages to fix visual hierarchy, token consistency, spacing, contrast, and AI-slop artifacts **without rewriting underlying business logic, API calls, or state wiring**.
