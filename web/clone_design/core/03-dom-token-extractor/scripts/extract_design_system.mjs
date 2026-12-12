#!/usr/bin/env node
/**
 * Phase 2 — DOM, CSSOM & Raw CSS/WOFF2 Design System Extractor
 * Intercepts raw .css & .woff2 responses (preserving clamp(), @font-face, @media, :root vars)
 * and samples computed styles, backdrop-filter, and ::before/::after across
 * 390px, 768px, 1440px, and desktopDark (800ms settle + toggle fallback).
 */

import crypto from 'node:crypto';
import fs from 'node:fs/promises';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const FALLBACKS_PATH = path.resolve(__dirname, '..', 'font_fallbacks.json');

const BLOCKER_STATUSES = new Set([401, 403, 429]);
const TURNSTILE_PATTERNS = [
  /cf-turnstile/i,
  /challenges\.cloudflare\.com/i,
  /cf_chl_opt/i,
  /Attention Required!\s*\|\s*Cloudflare/i,
  /Just a moment\.\.\./i,
];

const VIEWPORT_TARGETS = [
  { key: '390px', width: 390, height: 844, colorScheme: 'light' },
  { key: '768px', width: 768, height: 1024, colorScheme: 'light' },
  { key: '1440px', width: 1440, height: 900, colorScheme: 'light' },
  { key: 'desktopDark', width: 1440, height: 900, colorScheme: 'dark', isDark: true },
];

function printHelp() {
  console.log(`Usage: extract_design_system.mjs --url <url> [options]

Options:
  --url <url>      Target URL to inspect (required)
  --run-id <id>    Run identifier (default: <host>-<timestamp>)
  --out <dir>      Base cache directory (default: .clone_cache)
  --help, -h       Show this help message and exit

Outputs (<out>/<run-id>/dom/):
  design_tokens.json     Multi-viewport weighted tokens, backdrop-filter & ::before/::after
  raw_css_manifest.json  Preserved clamp(), @font-face, @media, and :root custom properties
  fonts_manifest.json    Intercepted .woff2/.woff font assets + fallback mappings
  theme.css              Tailwind v4 @theme + @theme inline token scaffold
`);
}

function parseArgs(argv) {
  const opts = {
    url: '',
    runId: '',
    out: '.clone_cache',
    help: false,
  };

  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    if (arg === '--help' || arg === '-h') {
      opts.help = true;
      return opts;
    }
    if (arg === '--url' && argv[i + 1]) {
      opts.url = argv[++i];
    } else if (arg.startsWith('--url=')) {
      opts.url = arg.slice('--url='.length);
    } else if (arg === '--run-id' && argv[i + 1]) {
      opts.runId = argv[++i];
    } else if (arg.startsWith('--run-id=')) {
      opts.runId = arg.slice('--run-id='.length);
    } else if (arg === '--out' && argv[i + 1]) {
      opts.out = argv[++i];
    } else if (arg.startsWith('--out=')) {
      opts.out = arg.slice('--out='.length);
    } else {
      throw new Error(`Unknown or incomplete argument: ${arg}`);
    }
  }

  if (!opts.url) {
    throw new Error('Missing required --url <url> argument.');
  }
  const parsed = new URL(opts.url);
  if (!['http:', 'https:'].includes(parsed.protocol)) {
    throw new Error(`Unsupported protocol: ${parsed.protocol}`);
  }
  opts.url = parsed.toString();

  if (!opts.runId) {
    const hostSlug = parsed.hostname.replace(/[^a-z0-9.-]+/gi, '-');
    const stamp = new Date().toISOString().replace(/[:.]/g, '-');
    opts.runId = `${hostSlug}-${stamp}`;
  }
  return opts;
}

async function loadPlaywright() {
  try {
    return await import('playwright');
  } catch {
    const require = createRequire(import.meta.url);
    try {
      return require('playwright');
    } catch {
      throw new Error(
        'Playwright is not installed. Run `bash scripts/bootstrap-clone-design.sh` or `npm install playwright`.'
      );
    }
  }
}

function detectTurnstile(html = '') {
  return TURNSTILE_PATTERNS.some((re) => re.test(html));
}

function parseRawCssText(cssText, sourceUrl) {
  const rootVars = {};
  const clampExprs = new Set();
  const fontFaces = [];
  const mediaQueries = new Set();

  // Extract :root / html / [data-theme] custom properties
  const varBlockRe = /(?::root|html|\[data-theme[^\]]*\]|@theme(?:\s+inline)?)\s*\{([^}]*)\}/gi;
  let blockMatch;
  while ((blockMatch = varBlockRe.exec(cssText)) !== null) {
    const body = blockMatch[1];
    const propRe = /(--[a-zA-Z0-9_-]+)\s*:\s*([^;]+);/g;
    let propMatch;
    while ((propMatch = propRe.exec(body)) !== null) {
      rootVars[propMatch[1]] = propMatch[2].trim();
    }
  }

  // Extract clamp(...) declarations with surrounding property name when available
  const clampDeclRe = /([a-zA-Z-]+)\s*:\s*([^;{}]*clamp\([^;{}]+\)[^;{}]*)/gi;
  let clampMatch;
  while ((clampMatch = clampDeclRe.exec(cssText)) !== null) {
    clampExprs.add(`${clampMatch[1].trim()}: ${clampMatch[2].trim()}`);
  }

  // Extract @font-face declarations
  const fontFaceRe = /@font-face\s*\{([^}]*)\}/gi;
  let ffMatch;
  while ((ffMatch = fontFaceRe.exec(cssText)) !== null) {
    const block = ffMatch[1];
    const getProp = (name) => {
      const m = new RegExp(`${name}\\s*:\\s*([^;]+);`, 'i').exec(block);
      return m ? m[1].trim() : null;
    };
    fontFaces.push({
      sourceUrl,
      fontFamily: getProp('font-family')?.replace(/^['"]|['"]$/g, '') || null,
      fontWeight: getProp('font-weight'),
      fontStyle: getProp('font-style'),
      fontDisplay: getProp('font-display'),
      src: getProp('src'),
    });
  }

  // Extract @media conditions
  const mediaRe = /@media\s*([^{]+)\{/gi;
  let mediaMatch;
  while ((mediaMatch = mediaRe.exec(cssText)) !== null) {
    const cond = mediaMatch[1].trim().replace(/\s+/g, ' ');
    if (cond) mediaQueries.add(cond);
  }

  return {
    rootVars,
    clampExprs: Array.from(clampExprs),
    fontFaces,
    mediaQueries: Array.from(mediaQueries),
  };
}

function parseRgbLuminance(colorStr = '') {
  const m = /rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)/i.exec(colorStr);
  if (!m) return null;
  const [r, g, b] = [Number(m[1]), Number(m[2]), Number(m[3])].map((c) => c / 255);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

async function sampleDomSnapshot(page) {
  return page.evaluate(() => {
    const regions = [
      { name: 'body', selector: 'body', weight: 1.0, limit: 1 },
      { name: 'header', selector: 'header, nav', weight: 1.2, limit: 4 },
      { name: 'hero', selector: 'main > section:first-of-type, main h1, [class*="hero" i]', weight: 1.5, limit: 6 },
      { name: 'section', selector: 'main section, main article', weight: 1.2, limit: 8 },
      { name: 'heading', selector: 'h1, h2, h3, h4', weight: 1.3, limit: 12 },
      { name: 'text', selector: 'p, li, blockquote', weight: 1.0, limit: 12 },
      { name: 'card', selector: '[class*="card" i], article', weight: 1.0, limit: 8 },
      { name: 'button', selector: 'button, [role="button"], a[class*="btn" i], a[class*="button" i]', weight: 0.9, limit: 10 },
      { name: 'input', selector: 'input, textarea, select', weight: 0.8, limit: 6 },
      { name: 'footer', selector: 'footer', weight: 0.8, limit: 3 },
    ];

    const seen = new WeakSet();
    const samples = [];
    const pseudoElements = [];
    const backdropFilters = [];

    const readPseudo = (el, pseudoName, regionName, weight) => {
      const ps = window.getComputedStyle(el, pseudoName);
      const hasContent = ps.content && ps.content !== 'none' && ps.content !== '""' && ps.content !== "''";
      const hasBg = ps.backgroundColor && ps.backgroundColor !== 'rgba(0, 0, 0, 0)' && ps.backgroundColor !== 'transparent';
      const hasImg = ps.backgroundImage && ps.backgroundImage !== 'none';
      const hasBackdrop = (ps.backdropFilter && ps.backdropFilter !== 'none') || (ps.webkitBackdropFilter && ps.webkitBackdropFilter !== 'none');
      if (!hasContent && !hasBg && !hasImg && !hasBackdrop) return;

      pseudoElements.push({
        region: regionName,
        weight,
        tag: el.tagName,
        pseudo: pseudoName,
        content: ps.content.slice(0, 80),
        position: ps.position,
        backgroundColor: ps.backgroundColor,
        backgroundImage: ps.backgroundImage !== 'none' ? ps.backgroundImage.slice(0, 180) : null,
        backdropFilter: ps.backdropFilter || ps.webkitBackdropFilter || 'none',
        borderRadius: ps.borderRadius,
        boxShadow: ps.boxShadow !== 'none' ? ps.boxShadow : null,
        opacity: ps.opacity,
      });
    };

    for (const group of regions) {
      const nodes = Array.from(document.querySelectorAll(group.selector)).slice(0, group.limit);
      for (const el of nodes) {
        if (seen.has(el)) continue;
        seen.add(el);
        const rect = el.getBoundingClientRect();
        if (group.name !== 'body' && (rect.width <= 0 || rect.height <= 0)) continue;

        const cs = window.getComputedStyle(el);
        const bf = cs.backdropFilter && cs.backdropFilter !== 'none'
          ? cs.backdropFilter
          : cs.webkitBackdropFilter && cs.webkitBackdropFilter !== 'none'
            ? cs.webkitBackdropFilter
            : 'none';

        if (bf !== 'none') {
          backdropFilters.push({
            region: group.name,
            tag: el.tagName,
            backdropFilter: bf,
            backgroundColor: cs.backgroundColor,
            borderRadius: cs.borderRadius,
          });
        }

        readPseudo(el, '::before', group.name, group.weight);
        readPseudo(el, '::after', group.name, group.weight);

        samples.push({
          region: group.name,
          weight: group.weight,
          tag: el.tagName,
          rect: {
            width: Math.round(rect.width),
            height: Math.round(rect.height),
          },
          fontFamily: cs.fontFamily,
          fontSize: cs.fontSize,
          fontWeight: cs.fontWeight,
          lineHeight: cs.lineHeight,
          letterSpacing: cs.letterSpacing,
          color: cs.color,
          backgroundColor: cs.backgroundColor,
          borderColor: cs.borderColor,
          borderWidth: cs.borderWidth,
          borderRadius: cs.borderRadius,
          boxShadow: cs.boxShadow !== 'none' ? cs.boxShadow : null,
          backdropFilter: bf,
          padding: cs.padding,
          gap: cs.gap,
          maxWidth: cs.maxWidth,
          zIndex: cs.zIndex,
        });
      }
    }

    // Inline CSSOM rules (catches <style> and CSS-in-JS sheets)
    const inlineCssTexts = [];
    for (const sheet of Array.from(document.styleSheets)) {
      if (sheet.href) continue;
      try {
        const rules = Array.from(sheet.cssRules || []).map((r) => r.cssText);
        if (rules.length > 0) inlineCssTexts.push(rules.join('\n'));
      } catch {
        // Cross-origin stylesheet; handled by network interceptor
      }
    }

    const bodyBg = window.getComputedStyle(document.body).backgroundColor;
    const htmlBg = window.getComputedStyle(document.documentElement).backgroundColor;
    const bodyColor = window.getComputedStyle(document.body).color;

    return {
      viewport: { width: window.innerWidth, height: window.innerHeight },
      rootColors: { bodyBg, htmlBg, bodyColor },
      samples,
      pseudoElements: pseudoElements.slice(0, 60),
      backdropFilters: backdropFilters.slice(0, 40),
      inlineCssText: inlineCssTexts.join('\n'),
    };
  });
}

function summarizeWeightedTokens(samples) {
  const tally = (picker) => {
    const scores = new Map();
    for (const s of samples) {
      const val = picker(s);
      if (!val || val === 'none' || val === 'normal' || val === 'rgba(0, 0, 0, 0)') continue;
      scores.set(val, (scores.get(val) || 0) + s.weight);
    }
    return Array.from(scores.entries())
      .sort((a, b) => b[1] - a[1])
      .slice(0, 12)
      .map(([value, weight]) => ({ value, weight: Number(weight.toFixed(2)) }));
  };

  return {
    fontFamilies: tally((s) => s.fontFamily),
    textColors: tally((s) => s.color),
    surfaceColors: tally((s) => s.backgroundColor),
    fontSizes: tally((s) => s.fontSize),
    borderRadii: tally((s) => (s.borderRadius !== '0px' ? s.borderRadius : null)),
    shadows: tally((s) => s.boxShadow),
  };
}

function resolveFontFallbacks(fontFamilies, fallbackConfig) {
  const resolved = [];
  const mappings = fallbackConfig?.mappings || {};

  for (const entry of fontFamilies) {
    const firstFamily = entry.value.split(',')[0].replace(/^['"]|['"]$/g, '').trim();
    let matched = null;
    for (const [key, spec] of Object.entries(mappings)) {
      const candidates = [key, ...(spec.aliases || [])].map((x) => x.toLowerCase());
      if (candidates.some((c) => firstFamily.toLowerCase().includes(c))) {
        matched = {
          detected: firstFamily,
          mappedGroup: key,
          primaryFallback: spec.primaryFallback,
          secondaryFallback: spec.secondaryFallback,
          genericFamily: spec.genericFamily,
          metricOverrides: spec.metricOverrides,
        };
        break;
      }
    }
    resolved.push(
      matched || {
        detected: firstFamily,
        mappedGroup: null,
        primaryFallback: /mono/i.test(firstFamily) ? 'JetBrains Mono' : 'Inter',
        genericFamily: /mono/i.test(firstFamily) ? 'monospace' : 'sans-serif',
      }
    );
  }
  return resolved;
}

function buildTailwindV4ThemeCss(summary, rootVars, darkRootColors, fontMappings) {
  const primaryBg = summary.surfaceColors[0]?.value || '#ffffff';
  const primaryFg = summary.textColors[0]?.value || '#111111';
  const primaryRadius = summary.borderRadii[0]?.value || '0.5rem';
  const sansFont = fontMappings.find((f) => f.genericFamily !== 'monospace')?.primaryFallback || 'Inter';
  const monoFont = fontMappings.find((f) => f.genericFamily === 'monospace')?.primaryFallback || 'JetBrains Mono';

  const varLines = Object.entries(rootVars)
    .slice(0, 30)
    .map(([k, v]) => `  ${k}: ${v};`)
    .join('\n');

  return `/* Auto-generated by core/03-dom-token-extractor/scripts/extract_design_system.mjs */
:root {
  --clone-bg: ${primaryBg};
  --clone-fg: ${primaryFg};
  --clone-radius: ${primaryRadius};
  --clone-font-sans: "${sansFont}", system-ui, sans-serif;
  --clone-font-mono: "${monoFont}", monospace;
${varLines ? `${varLines}\n` : ''}}

[data-theme="dark"],
.dark {
  --clone-bg: ${darkRootColors?.bodyBg || '#0a0a0a'};
  --clone-fg: ${darkRootColors?.bodyColor || '#fafafa'};
}

@theme {
  --radius-base: ${primaryRadius};
}

@theme inline {
  --color-background: var(--clone-bg);
  --color-foreground: var(--clone-fg);
  --font-sans: var(--clone-font-sans);
  --font-mono: var(--clone-font-mono);
}
`;
}

async function main() {
  let opts;
  try {
    opts = parseArgs(process.argv.slice(2));
  } catch (err) {
    console.error(`Error: ${err.message}`);
    printHelp();
    process.exit(1);
  }

  if (opts.help) {
    printHelp();
    process.exit(0);
  }

  const fallbackConfig = JSON.parse(await fs.readFile(FALLBACKS_PATH, 'utf8'));
  const runDir = path.resolve(opts.out, opts.runId);
  const domDir = path.join(runDir, 'dom');
  const rawCssDir = path.join(domDir, 'raw_css');
  await fs.mkdir(rawCssDir, { recursive: true });

  const { chromium } = await loadPlaywright();
  const capturedCss = [];
  const capturedFonts = [];
  const mergedRootVars = {};
  const mergedClamps = new Set();
  const mergedFontFaces = [];
  const mergedMedia = new Set();

  let browser = null;
  let blockerDetected = null;
  const viewportResults = {};

  try {
    browser = await chromium.launch({ headless: true });

    for (const vp of VIEWPORT_TARGETS) {
      const context = await browser.newContext({
        viewport: { width: vp.width, height: vp.height },
        colorScheme: vp.colorScheme,
        serviceWorkers: 'block',
      });
      const page = await context.newPage();

      // Intercept raw .css and .woff2 responses on primary desktop pass
      if (vp.key === '1440px') {
        page.on('response', async (res) => {
          try {
            const url = res.url();
            const headers = res.headers();
            const ct = (headers['content-type'] || '').toLowerCase();

            if (ct.includes('text/css') || /\.css(\?|$)/i.test(url)) {
              const text = await res.text().catch(() => '');
              if (!text) return;
              const hash = crypto.createHash('sha1').update(url).digest('hex').slice(0, 10);
              const fileName = `${capturedCss.length.toString().padStart(2, '0')}-${hash}.css`;
              await fs.writeFile(path.join(rawCssDir, fileName), text, 'utf8');

              const parsed = parseRawCssText(text, url);
              Object.assign(mergedRootVars, parsed.rootVars);
              parsed.clampExprs.forEach((c) => mergedClamps.add(c));
              mergedFontFaces.push(...parsed.fontFaces);
              parsed.mediaQueries.forEach((m) => mergedMedia.add(m));

              capturedCss.push({
                url,
                status: res.status(),
                bytes: Buffer.byteLength(text, 'utf8'),
                savedAs: `raw_css/${fileName}`,
                varCount: Object.keys(parsed.rootVars).length,
                clampCount: parsed.clampExprs.length,
                fontFaceCount: parsed.fontFaces.length,
              });
            } else if (
              ct.includes('font/') ||
              ct.includes('application/font') ||
              /\.(woff2?|ttf|otf)(\?|$)/i.test(url)
            ) {
              const buf = await res.body().catch(() => null);
              capturedFonts.push({
                url,
                status: res.status(),
                contentType: ct || null,
                bytes: buf ? buf.length : null,
              });
            }
          } catch {
            // Ignore transient response stream errors on aborted subresources
          }
        });
      }

      const response = await page
        .goto(opts.url, { waitUntil: 'networkidle', timeout: 30000 })
        .catch(() => page.goto(opts.url, { waitUntil: 'domcontentloaded', timeout: 30000 }));

      const status = response ? response.status() : 0;
      const html = await page.content().catch(() => '');
      if (BLOCKER_STATUSES.has(status) || detectTurnstile(html)) {
        blockerDetected = {
          code: status || 403,
          reason: detectTurnstile(html) ? 'Cloudflare Turnstile challenge' : `HTTP ${status}`,
          url: page.url(),
          phase: '03-dom-token-extractor',
          detectedAt: new Date().toISOString(),
        };
        await context.close();
        break;
      }

      let darkModeStrategy = 'not-applicable';
      if (vp.isDark) {
        // 800ms dark-mode settle
        await page.waitForTimeout(800);
        const preBg = await page.evaluate(() => window.getComputedStyle(document.body).backgroundColor);
        const lum = parseRgbLuminance(preBg);
        if (lum !== null && lum > 0.55) {
          // Toggle fallback if prefers-color-scheme alone kept light surface
          const toggle = page
            .locator('[data-theme-toggle], [aria-label*="theme" i], [aria-label*="dark" i], button[title*="theme" i]')
            .first();
          if (await toggle.isVisible().catch(() => false)) {
            await toggle.click({ timeout: 2000 }).catch(() => {});
            await page.waitForTimeout(800);
            darkModeStrategy = 'toggle-fallback';
          } else {
            darkModeStrategy = 'unchanged-light';
          }
        } else {
          darkModeStrategy = 'prefers-color-scheme';
        }
      } else {
        await page.waitForTimeout(400);
      }

      const snapshot = await sampleDomSnapshot(page);
      if (vp.key === '1440px' && snapshot.inlineCssText) {
        const inlineParsed = parseRawCssText(snapshot.inlineCssText, 'inline:<style>');
        Object.assign(mergedRootVars, inlineParsed.rootVars);
        inlineParsed.clampExprs.forEach((c) => mergedClamps.add(c));
        mergedFontFaces.push(...inlineParsed.fontFaces);
        inlineParsed.mediaQueries.forEach((m) => mergedMedia.add(m));
      }

      viewportResults[vp.key] = {
        viewport: snapshot.viewport,
        darkModeStrategy,
        rootColors: snapshot.rootColors,
        weightedSummary: summarizeWeightedTokens(snapshot.samples),
        sampleCount: snapshot.samples.length,
        samples: snapshot.samples,
        pseudoElements: snapshot.pseudoElements,
        backdropFilters: snapshot.backdropFilters,
      };

      await context.close();
    }
  } finally {
    if (browser) await browser.close().catch(() => {});
  }

  if (blockerDetected) {
    await fs.mkdir(runDir, { recursive: true });
    await fs.writeFile(
      path.join(runDir, 'manifest.json'),
      `${JSON.stringify({ runId: opts.runId, url: opts.url, status: 'blocked', blocker: blockerDetected }, null, 2)}\n`,
      'utf8'
    );
    console.error(`Halted cleanly on blocker (${blockerDetected.code}): ${blockerDetected.reason}`);
    process.exit(2);
  }

  const desktopSummary = viewportResults['1440px']?.weightedSummary || {
    fontFamilies: [],
    textColors: [],
    surfaceColors: [],
    borderRadii: [],
  };
  const fontMappings = resolveFontFallbacks(desktopSummary.fontFamilies, fallbackConfig);

  const designTokensPayload = {
    runId: opts.runId,
    url: opts.url,
    extractedAt: new Date().toISOString(),
    viewports: viewportResults,
    fontMappings,
  };

  const rawCssManifestPayload = {
    runId: opts.runId,
    stylesheets: capturedCss,
    rootCustomProperties: mergedRootVars,
    clampExpressions: Array.from(mergedClamps),
    fontFaces: mergedFontFaces,
    mediaQueries: Array.from(mergedMedia),
  };

  const fontsManifestPayload = {
    runId: opts.runId,
    capturedFontResponses: capturedFonts,
    fontFaces: mergedFontFaces,
    recommendedFallbacks: fontMappings,
    metricOverrideChecklist: fallbackConfig.fontFaceMetricOverrideChecklist,
  };

  const themeCss = buildTailwindV4ThemeCss(
    desktopSummary,
    mergedRootVars,
    viewportResults.desktopDark?.rootColors,
    fontMappings
  );

  const designTokensPath = path.join(domDir, 'design_tokens.json');
  const rawCssManifestPath = path.join(domDir, 'raw_css_manifest.json');
  const fontsManifestPath = path.join(domDir, 'fonts_manifest.json');
  const themeCssPath = path.join(domDir, 'theme.css');

  await Promise.all([
    fs.writeFile(designTokensPath, `${JSON.stringify(designTokensPayload, null, 2)}\n`, 'utf8'),
    fs.writeFile(rawCssManifestPath, `${JSON.stringify(rawCssManifestPayload, null, 2)}\n`, 'utf8'),
    fs.writeFile(fontsManifestPath, `${JSON.stringify(fontsManifestPayload, null, 2)}\n`, 'utf8'),
    fs.writeFile(themeCssPath, themeCss, 'utf8'),
  ]);

  console.log(`Design tokens extracted -> ${domDir}`);
}

main().catch((err) => {
  console.error(err?.stack || String(err));
  process.exit(1);
});
