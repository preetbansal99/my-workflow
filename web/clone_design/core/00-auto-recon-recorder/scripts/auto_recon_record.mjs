#!/usr/bin/env node
/**
 * Phase 0 — Autonomous Playwright + CDP Recon Recorder
 * Records 1440x900 walkthrough video, timestamped interaction events,
 * internal route inventory, and HAR network capture.
 */

import fs from 'node:fs/promises';
import path from 'node:path';
import { createRequire } from 'node:module';

const VIEWPORT = { width: 1440, height: 900 };
const BLOCKER_STATUSES = new Set([401, 403, 429]);
const TURNSTILE_PATTERNS = [
  /cf-turnstile/i,
  /challenges\.cloudflare\.com/i,
  /cf_chl_opt/i,
  /Attention Required!\s*\|\s*Cloudflare/i,
  /Just a moment\.\.\./i,
];
const UNSAFE_ACTION_RE =
  /(\/logout|log[-_\s]?out|sign[-_\s]?out|delete|destroy|remove[-_\s]?account|unsubscribe|mailto:|tel:|javascript:)/i;
const ASSET_EXT_RE =
  /\.(png|jpe?g|gif|webp|avif|svg|ico|pdf|zip|tar|gz|woff2?|ttf|otf|mp4|webm|mp3|css|js|json|xml)(\?.*)?$/i;

function printHelp() {
  console.log(`Usage: auto_recon_record.mjs --url <url> [options]

Options:
  --url <url>          Target root URL to record (required)
  --run-id <id>        Run identifier (default: <host>-<timestamp>)
  --max-routes <n>     Maximum internal routes to visit (default: 10)
  --out <dir>          Base cache directory (default: .clone_cache)
  --help, -h           Show this help message and exit

Outputs (<out>/<run-id>/reference/):
  walkthrough.webm     1440x900 walkthrough recording
  events.jsonl         Timestamped scroll/hover/pointermove/click/toggle events
  routes.json          Discovered canonical/internal routes & robots/sitemap metadata
  network.har          Full HAR capture (serviceWorkers: 'block')
`);
}

function parseArgs(argv) {
  const opts = {
    url: '',
    runId: '',
    maxRoutes: 10,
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
    } else if (arg === '--max-routes' && argv[i + 1]) {
      opts.maxRoutes = Number.parseInt(argv[++i], 10);
    } else if (arg.startsWith('--max-routes=')) {
      opts.maxRoutes = Number.parseInt(arg.slice('--max-routes='.length), 10);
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

  if (!Number.isFinite(opts.maxRoutes) || opts.maxRoutes < 1) {
    opts.maxRoutes = 10;
  }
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

async function writeManifest(runDir, data) {
  await fs.mkdir(runDir, { recursive: true });
  const manifestPath = path.join(runDir, 'manifest.json');
  await fs.writeFile(manifestPath, `${JSON.stringify(data, null, 2)}\n`, 'utf8');
  return manifestPath;
}

async function safeFetchText(url, timeoutMs = 10000) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const res = await fetch(url, {
      redirect: 'follow',
      signal: controller.signal,
      headers: {
        'user-agent': 'clone-design-recon/1.0 (+respectful-audit)',
        accept: 'text/html,application/xml,text/plain;q=0.9,*/*;q=0.8',
      },
    });
    const text = await res.text();
    return { ok: res.ok, status: res.status, url: res.url, text };
  } catch (err) {
    return { ok: false, status: 0, url, text: '', error: String(err?.message || err) };
  } finally {
    clearTimeout(timer);
  }
}

function parseRobotsTxt(text) {
  const disallows = [];
  const sitemaps = [];
  let inWildcard = false;

  for (const rawLine of text.split(/\r?\n/)) {
    const line = rawLine.split('#')[0].trim();
    if (!line) continue;
    const colon = line.indexOf(':');
    if (colon === -1) continue;
    const key = line.slice(0, colon).trim().toLowerCase();
    const value = line.slice(colon + 1).trim();

    if (key === 'user-agent') {
      inWildcard = value === '*';
    } else if (key === 'disallow' && inWildcard && value) {
      disallows.push(value);
    } else if (key === 'sitemap' && value) {
      sitemaps.push(value);
    }
  }
  return { disallows, sitemaps };
}

function isDisallowedPath(pathname, disallows) {
  return disallows.some((prefix) => prefix === '/' || pathname.startsWith(prefix));
}

function normalizeInternalUrl(rawUrl, rootOrigin, disallows) {
  try {
    const u = new URL(rawUrl, rootOrigin);
    if (u.origin !== rootOrigin) return null;
    if (UNSAFE_ACTION_RE.test(u.href)) return null;
    if (ASSET_EXT_RE.test(u.pathname)) return null;
    if (isDisallowedPath(u.pathname, disallows)) return null;
    u.hash = '';
    return u.toString();
  } catch {
    return null;
  }
}

function extractXmlLocs(xmlText) {
  const locs = [];
  const re = /<loc>\s*([^<\s]+)\s*<\/loc>/gi;
  let match;
  while ((match = re.exec(xmlText)) !== null) {
    locs.push(match[1].trim());
  }
  return locs;
}

async function discoverRoutes(rootUrl, maxRoutes) {
  const root = new URL(rootUrl);
  const origin = root.origin;
  const routesSet = new Set([root.toString()]);

  const robotsRes = await safeFetchText(`${origin}/robots.txt`);
  if (BLOCKER_STATUSES.has(robotsRes.status) || detectTurnstile(robotsRes.text)) {
    return {
      blocker: {
        code: robotsRes.status || 403,
        reason: detectTurnstile(robotsRes.text) ? 'Cloudflare Turnstile challenge' : `HTTP ${robotsRes.status}`,
        url: `${origin}/robots.txt`,
      },
    };
  }

  const robots = robotsRes.ok ? parseRobotsTxt(robotsRes.text) : { disallows: [], sitemaps: [] };
  const sitemapCandidates = robots.sitemaps.length > 0 ? robots.sitemaps.slice(0, 3) : [`${origin}/sitemap.xml`];
  const sitemapUrls = [];

  for (const smUrl of sitemapCandidates) {
    const smRes = await safeFetchText(smUrl);
    if (BLOCKER_STATUSES.has(smRes.status) || detectTurnstile(smRes.text)) {
      return {
        blocker: {
          code: smRes.status || 403,
          reason: detectTurnstile(smRes.text) ? 'Cloudflare Turnstile challenge' : `HTTP ${smRes.status}`,
          url: smUrl,
        },
      };
    }
    if (smRes.ok && smRes.text.includes('<loc>')) {
      for (const loc of extractXmlLocs(smRes.text)) {
        if (loc.endsWith('.xml')) continue;
        const normalized = normalizeInternalUrl(loc, origin, robots.disallows);
        if (normalized) {
          sitemapUrls.push(normalized);
          if (routesSet.size < maxRoutes) routesSet.add(normalized);
        }
      }
    }
  }

  return {
    blocker: null,
    robots,
    sitemapUrls,
    routes: Array.from(routesSet).slice(0, maxRoutes),
  };
}

async function checkPageBlocker(page, response) {
  const status = response ? response.status() : 0;
  if (BLOCKER_STATUSES.has(status)) {
    return {
      code: status,
      reason: `HTTP ${status} on navigation`,
      url: page.url(),
    };
  }
  const html = await page.content().catch(() => '');
  if (detectTurnstile(html)) {
    return {
      code: status || 403,
      reason: 'Cloudflare Turnstile or bot-challenge detected in DOM',
      url: page.url(),
    };
  }
  return null;
}

async function sampleMotionState(page) {
  return page.evaluate(() => {
    const scrollTriggers =
      typeof window.ScrollTrigger?.getAll === 'function'
        ? window.ScrollTrigger.getAll().map((st) => ({
            trigger: st.trigger?.tagName || null,
            id: st.vars?.id || null,
            start: st.start,
            end: st.end,
            progress: Number((st.progress ?? 0).toFixed(3)),
            isActive: Boolean(st.isActive),
          }))
        : [];

    const animations =
      typeof document.getAnimations === 'function'
        ? document.getAnimations().slice(0, 40).map((anim) => ({
            id: anim.id || null,
            playState: anim.playState,
            currentTime: anim.currentTime === null ? null : Math.round(anim.currentTime),
            target: anim.effect?.target?.tagName || null,
          }))
        : [];

    return {
      scrollY: Math.round(window.scrollY),
      scrollHeight: document.documentElement.scrollHeight,
      scrollTriggers,
      animations,
    };
  });
}

async function runWarmupAndSteppedScroll(page, logEvent) {
  const totalHeight = await page.evaluate(() => document.documentElement.scrollHeight);
  const step = Math.round(VIEWPORT.height * 0.6);

  // (a) Full warmup scroll to trigger lazy media and intersection observers
  for (let y = 0; y <= totalHeight; y += VIEWPORT.height) {
    await page.evaluate((top) => window.scrollTo({ top, behavior: 'instant' }), y);
    await page.waitForTimeout(160);
  }
  await page.evaluate(() => window.scrollTo({ top: 0, behavior: 'instant' }));
  await page.waitForTimeout(250);
  await logEvent('scroll', { phase: 'warmup', scrollY: 0, scrollHeight: totalHeight });

  // (b) Bidirectional stepped scroll capturing ScrollTrigger + Web Animations state
  const maxScroll = Math.max(0, totalHeight - VIEWPORT.height);
  for (let y = 0; y <= maxScroll; y += step) {
    await page.evaluate((top) => window.scrollTo({ top, behavior: 'smooth' }), y);
    await page.waitForTimeout(280);
    const snap = await sampleMotionState(page);
    await logEvent('scroll', { phase: 'stepped', direction: 'down', ...snap });
  }
  for (let y = maxScroll; y >= 0; y -= step) {
    await page.evaluate((top) => window.scrollTo({ top, behavior: 'smooth' }), Math.max(0, y));
    await page.waitForTimeout(260);
    const snap = await sampleMotionState(page);
    await logEvent('scroll', { phase: 'stepped', direction: 'up', ...snap });
  }
  await page.evaluate(() => window.scrollTo({ top: 0, behavior: 'instant' }));
  await page.waitForTimeout(200);
}

async function runCdpPointerSweeps(page, context, logEvent) {
  const cdp = await context.newCDPSession(page);
  await cdp.send('DOM.enable');
  await cdp.send('Runtime.enable');

  const pointerEvents = new Set([
    'pointermove',
    'mousemove',
    'pointerenter',
    'mouseenter',
    'mouseover',
    'pointerover',
  ]);

  const evalRes = await cdp.send('Runtime.evaluate', {
    expression: `Array.from(document.querySelectorAll('a, button, [role="button"], [data-hover], section, article, div, canvas, svg')).filter(el => {
      const r = el.getBoundingClientRect();
      return r.width >= 24 && r.height >= 24 && r.width <= 1440 && r.height <= 900;
    }).slice(0, 60)`,
    returnByValue: false,
  });

  const arrayObjectId = evalRes?.result?.objectId;
  const pointerTargets = [];

  if (arrayObjectId) {
    const props = await cdp.send('Runtime.getProperties', {
      objectId: arrayObjectId,
      ownProperties: true,
    });

    for (const prop of props.result || []) {
      if (!/^\d+$/.test(prop.name) || !prop.value?.objectId) continue;
      const objId = prop.value.objectId;
      try {
        const { listeners } = await cdp.send('DOMDebugger.getEventListeners', {
          objectId: objId,
          depth: 1,
        });
        const matchedTypes = (listeners || [])
          .map((l) => l.type)
          .filter((t) => pointerEvents.has(t));

        if (matchedTypes.length > 0) {
          const boxRes = await cdp.send('Runtime.callFunctionOn', {
            objectId: objId,
            functionDeclaration: `function() {
              this.scrollIntoView({ block: 'center', behavior: 'instant' });
              const r = this.getBoundingClientRect();
              return {
                tag: this.tagName,
                id: this.id || null,
                x: r.left,
                y: r.top,
                width: r.width,
                height: r.height
              };
            }`,
            returnByValue: true,
          });
          const box = boxRes?.result?.value;
          if (box && box.width > 0 && box.height > 0) {
            pointerTargets.push({ ...box, listeners: [...new Set(matchedTypes)] });
          }
        }
      } catch {
        // Node may detach dynamically during inspection; skip cleanly.
      }
      if (pointerTargets.length >= 10) break;
    }
  }

  await cdp.detach().catch(() => {});

  // Sweep pointer across discovered CDP pointer-bound elements
  for (const target of pointerTargets) {
    const startX = Math.max(2, Math.min(VIEWPORT.width - 2, target.x + target.width * 0.2));
    const endX = Math.max(2, Math.min(VIEWPORT.width - 2, target.x + target.width * 0.8));
    const midY = Math.max(2, Math.min(VIEWPORT.height - 2, target.y + target.height * 0.5));

    await page.mouse.move(startX, midY, { steps: 15 });
    await logEvent('hover', {
      source: 'cdp',
      tag: target.tag,
      id: target.id,
      listeners: target.listeners,
      x: Math.round(startX),
      y: Math.round(midY),
    });

    await page.mouse.move(endX, midY, { steps: 15 });
    await logEvent('pointermove', {
      source: 'cdp',
      tag: target.tag,
      id: target.id,
      fromX: Math.round(startX),
      toX: Math.round(endX),
      y: Math.round(midY),
      steps: 15,
    });
    await page.waitForTimeout(160);
  }

  // Fallback hover sweep on top interactive controls if few CDP listeners existed
  if (pointerTargets.length < 3) {
    const fallbackBoxes = await page.evaluate(() => {
      return Array.from(document.querySelectorAll('nav a, button, [role="button"]'))
        .slice(0, 8)
        .map((el) => {
          const r = el.getBoundingClientRect();
          return {
            tag: el.tagName,
            text: (el.textContent || '').trim().slice(0, 40),
            x: r.left + r.width / 2,
            y: r.top + r.height / 2,
            w: r.width,
            h: r.height,
          };
        })
        .filter((b) => b.w > 0 && b.h > 0 && b.y >= 0 && b.y <= 900);
    });

    for (const box of fallbackBoxes) {
      await page.mouse.move(box.x, box.y, { steps: 15 });
      await logEvent('hover', { source: 'interactive-fallback', tag: box.tag, text: box.text, x: Math.round(box.x), y: Math.round(box.y) });
      await page.waitForTimeout(140);
    }
  }
}

async function runSafeClickAndToggleSweeps(page, rootOrigin, logEvent) {
  const selector = [
    '[role="tab"]',
    '[aria-expanded]',
    'details > summary',
    '[aria-haspopup="dialog"]',
    '[data-state]',
    '[aria-label*="theme" i]',
    '[data-theme-toggle]',
    'button[title*="theme" i]',
  ].join(', ');

  const candidates = await page.evaluate(
    ({ sel, origin }) => {
      const unsafeRe =
        /(\/logout|log[-_\s]?out|sign[-_\s]?out|delete|destroy|remove[-_\s]?account|unsubscribe|mailto:|tel:|javascript:)/i;
      const nodes = Array.from(document.querySelectorAll(sel));
      const results = [];
      for (let idx = 0; idx < nodes.length; idx += 1) {
        const el = nodes[idx];
        const rect = el.getBoundingClientRect();
        if (rect.width <= 0 || rect.height <= 0) continue;
        const text = (el.textContent || '').trim().slice(0, 60);
        const aria = el.getAttribute('aria-label') || '';
        const href = el.getAttribute('href') || '';
        if (unsafeRe.test(`${text} ${aria} ${href}`)) continue;
        if (href) {
          try {
            const resolved = new URL(href, window.location.href);
            if (resolved.origin !== origin) continue;
          } catch {
            continue;
          }
        }
        el.setAttribute('data-clone-recon-idx', String(idx));
        results.push({
          idx,
          tag: el.tagName,
          role: el.getAttribute('role') || null,
          ariaLabel: aria || null,
          text,
          isToggle:
            el.hasAttribute('aria-expanded') ||
            el.hasAttribute('data-state') ||
            /theme/i.test(`${aria} ${el.getAttribute('title') || ''}`) ||
            el.tagName === 'SUMMARY',
        });
        if (results.length >= 12) break;
      }
      return results;
    },
    { sel: selector, origin: rootOrigin }
  );

  const initialUrl = page.url();
  for (const item of candidates) {
    const locator = page.locator(`[data-clone-recon-idx="${item.idx}"]`).first();
    if (!(await locator.isVisible().catch(() => false))) continue;

    try {
      await locator.scrollIntoViewIfNeeded({ timeout: 2000 });
      await locator.click({ timeout: 2500 });
      await page.waitForTimeout(320);

      const postUrl = page.url();
      await logEvent(item.isToggle ? 'toggle' : 'click', {
        tag: item.tag,
        role: item.role,
        text: item.text,
        ariaLabel: item.ariaLabel,
        navigated: postUrl !== initialUrl,
      });

      // Close modal/drawer if one opened, or restore route if unexpected navigation occurred.
      if (postUrl !== initialUrl) {
        const currentOrigin = new URL(postUrl).origin;
        if (currentOrigin !== rootOrigin) {
          await page.goto(initialUrl, { waitUntil: 'domcontentloaded', timeout: 15000 });
        } else {
          await page.goBack({ waitUntil: 'domcontentloaded', timeout: 10000 }).catch(() => {});
        }
      } else {
        await page.keyboard.press('Escape').catch(() => {});
        await page.waitForTimeout(120);
      }
    } catch {
      // Element may be covered by an overlay or detached; move to next safe control.
    }
  }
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

  const runDir = path.resolve(opts.out, opts.runId);
  const refDir = path.join(runDir, 'reference');
  await fs.mkdir(refDir, { recursive: true });

  const eventsPath = path.join(refDir, 'events.jsonl');
  const routesPath = path.join(refDir, 'routes.json');
  const harPath = path.join(refDir, 'network.har');
  const videoDestPath = path.join(refDir, 'walkthrough.webm');

  await fs.writeFile(eventsPath, '', 'utf8');

  const discovery = await discoverRoutes(opts.url, opts.maxRoutes);
  if (discovery.blocker) {
    await writeManifest(runDir, {
      runId: opts.runId,
      url: opts.url,
      status: 'blocked',
      blocker: {
        ...discovery.blocker,
        phase: '00-auto-recon-recorder',
        detectedAt: new Date().toISOString(),
      },
    });
    console.error(`Halted cleanly on blocker (${discovery.blocker.code}): ${discovery.blocker.reason}`);
    process.exit(2);
  }

  const { chromium } = await loadPlaywright();
  const rootOrigin = new URL(opts.url).origin;
  const startTs = Date.now();
  const visitedRoutes = [];
  const discoveredLinks = new Set(discovery.routes);

  const logEvent = async (type, detail) => {
    const entry = {
      t_ms: Date.now() - startTs,
      iso: new Date().toISOString(),
      type,
      route: pageRef ? pageRef.url() : opts.url,
      ...detail,
    };
    await fs.appendFile(eventsPath, `${JSON.stringify(entry)}\n`, 'utf8');
  };

  let pageRef = null;
  let browser = null;
  let context = null;
  let blockerDetected = null;

  try {
    browser = await chromium.launch({ headless: true });
    context = await browser.newContext({
      viewport: VIEWPORT,
      serviceWorkers: 'block',
      recordVideo: { dir: refDir, size: VIEWPORT },
      recordHar: { path: harPath, content: 'embed' },
    });
    const page = await context.newPage();
    pageRef = page;
    const videoHandle = page.video();

    const queue = [...discovery.routes];
    let index = 0;

    while (index < queue.length && visitedRoutes.length < opts.maxRoutes) {
      const targetUrl = queue[index++];
      if (UNSAFE_ACTION_RE.test(targetUrl)) continue;

      const response = await page
        .goto(targetUrl, { waitUntil: 'networkidle', timeout: 30000 })
        .catch(() => page.goto(targetUrl, { waitUntil: 'domcontentloaded', timeout: 30000 }));

      blockerDetected = await checkPageBlocker(page, response);
      if (blockerDetected) break;

      await page.waitForTimeout(500);
      visitedRoutes.push({ url: page.url(), status: response ? response.status() : 0 });

      // Collect additional same-origin links on first few pages
      if (discoveredLinks.size < opts.maxRoutes) {
        const hrefs = await page.evaluate(() =>
          Array.from(document.querySelectorAll('a[href]')).map((a) => a.getAttribute('href'))
        );
        for (const href of hrefs) {
          if (!href) continue;
          const norm = normalizeInternalUrl(href, rootOrigin, discovery.robots.disallows);
          if (norm && !discoveredLinks.has(norm)) {
            discoveredLinks.add(norm);
            queue.push(norm);
            if (discoveredLinks.size >= opts.maxRoutes) break;
          }
        }
      }

      // Full choreography on entry route; scroll + pointer sweeps on secondary routes
      await runWarmupAndSteppedScroll(page, logEvent);
      await runCdpPointerSweeps(page, context, logEvent);
      if (visitedRoutes.length === 1) {
        await runSafeClickAndToggleSweeps(page, rootOrigin, logEvent);
      }
    }

    await page.close();
    await context.close();
    context = null;

    if (videoHandle) {
      await videoHandle.saveAs(videoDestPath);
      const rawPath = await videoHandle.path().catch(() => null);
      if (rawPath && path.resolve(rawPath) !== path.resolve(videoDestPath)) {
        await fs.unlink(rawPath).catch(() => {});
      }
    }
  } finally {
    if (context) await context.close().catch(() => {});
    if (browser) await browser.close().catch(() => {});
  }

  if (blockerDetected) {
    await writeManifest(runDir, {
      runId: opts.runId,
      url: opts.url,
      status: 'blocked',
      blocker: {
        ...blockerDetected,
        phase: '00-auto-recon-recorder',
        detectedAt: new Date().toISOString(),
      },
    });
    console.error(`Halted cleanly on blocker (${blockerDetected.code}): ${blockerDetected.reason}`);
    process.exit(2);
  }

  const routesPayload = {
    runId: opts.runId,
    rootUrl: opts.url,
    maxRoutes: opts.maxRoutes,
    robotsDisallows: discovery.robots.disallows,
    sitemapUrls: discovery.sitemapUrls,
    discoveredRoutes: Array.from(discoveredLinks).slice(0, opts.maxRoutes),
    visitedRoutes,
  };
  await fs.writeFile(routesPath, `${JSON.stringify(routesPayload, null, 2)}\n`, 'utf8');

  await writeManifest(runDir, {
    runId: opts.runId,
    url: opts.url,
    mode: 'url-only-auto-recon',
    status: 'ok',
    updatedAt: new Date().toISOString(),
    artifacts: {
      walkthroughVideo: videoDestPath,
      eventsLog: eventsPath,
      routesInventory: routesPath,
      harArchive: harPath,
    },
  });

  console.log(`Recon complete -> ${refDir}`);
}

main().catch((err) => {
  console.error(err?.stack || String(err));
  process.exit(1);
});
