---
name: astryx-guide
description: "Guide for Meta's Astryx design system (@astryxdesign/core, @astryxdesign/cli, themes) — React 19+ primitives, pre-built CSS imports, 7 built-in CSS custom property themes, Tailwind/CSS className overrides, and swizzle ejection."
---

# Astryx Design System Guide (`meta/astryx`)

Use Astryx as the primary component primitive and layout foundation for **Web Apps, Dashboards, Tauri, and Electron UIs** (React 19+).

---

## 1. Requirements & Caveats

- **React:** `react` and `react-dom` **>= 19.0.0** (peer dependencies of `@astryxdesign/core`).
- **Node.js:** **>= 22.13.0** for `@astryxdesign/cli` in consumer projects.
- **Beta / Canary Caveat:** Astryx is currently in **Beta**:
  - `@astryxdesign/charts` and `@astryxdesign/vega` are published **only** under the `@canary` dist-tag (no stable release yet).
  - `@astryxdesign/lab` is internal-only and not published to npm.

---

## 2. Installation & Initialization

Install Core, a theme package, and the CLI:

```bash
npm install @astryxdesign/core @astryxdesign/theme-neutral @stylexjs/stylex
npm install -D @astryxdesign/cli
npx @astryxdesign/cli init
```

> **Always use the scoped `@astryxdesign/cli` package** before the CLI is installed locally (`astryx` unscoped resolves to an unrelated npm package).

Add a reliable `package.json` script so humans and coding agents invoke the exact project-pinned CLI binary without path errors:

```json
"scripts": {
  "astryx": "node node_modules/@astryxdesign/cli/clients/cli/bin/astryx.mjs"
}
```

Then run CLI lookups via:

```bash
npm run astryx -- component --list
npm run astryx -- component Button
npm run astryx -- build "<what you are building>"
npm run astryx -- template --list
npm run astryx -- docs tokens
npm run astryx -- doctor --built .
```

---

## 3. Pre-Built CSS Imports & Theme Provider (Zero Build Plugin)

No StyleX compiler plugin, Babel plugin, or PostCSS setup is required in consumer apps. Import Astryx's pre-built stylesheets in exact cascade order (`reset.css` → `astryx.css` → `theme.css`) and wrap your app in `<Theme>`:

```css
/* src/app/globals.css (or main stylesheet) */
@import '@astryxdesign/theme-neutral/fonts.css';
@import '@astryxdesign/core/reset.css';
@import '@astryxdesign/core/astryx.css';
@import '@astryxdesign/theme-neutral/theme.css';
```

*(Note: If you wire themes via `astryx theme add` and its generated `astryx-themes` module, omit duplicate `theme.css`/`fonts.css` imports in CSS so font faces are not registered twice.)*

```tsx
import { Theme } from '@astryxdesign/core/theme';
import { neutralTheme } from '@astryxdesign/theme-neutral/built';

export function Providers({ children }: { children: React.ReactNode }) {
  return <Theme theme={neutralTheme}>{children}</Theme>;
}
```

---

## 4. Theming, `className` Overrides & `swizzle`

- **7 Built-In Themes (`@astryxdesign/theme-*`):** `neutral`, `butter`, `chocolate`, `matcha`, `stone`, `gothic`, `y2k`.
- **CSS Custom Property Overrides:** Customize brand tokens via CSS custom properties (`theme.css` / `defineTheme`) without wrapping or forking component source (`astryx docs theme` and `astryx theme build src/theme.ts`).
- **Styling Freedom (`className`):** Consumers never need to write StyleX. Pass standard `className` overrides using Tailwind CSS, CSS Modules, or plain CSS alongside Astryx components.
- **Full Source Ejection (`swizzle`):** When a component needs custom behavior beyond props and tokens, eject its full source directly into your project:
  ```bash
  npx @astryxdesign/cli swizzle Button
  ```
