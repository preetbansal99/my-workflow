import fs from 'node:fs';
import path from 'node:path';
import { test, expect, type Page } from '@playwright/test';

interface ViewportSpec {
  name: string;
  width: number;
  height: number;
}

const VIEWPORTS: readonly ViewportSpec[] = [
  { name: 'mobile-375', width: 375, height: 812 },
  { name: 'tablet-768', width: 768, height: 1024 },
  { name: 'desktop-1440', width: 1440, height: 900 },
];

const BASE_URL = (process.env.BASE_URL ?? 'http://localhost:4173').replace(/\/+$/, '');
const ROUTES = (process.env.PARITY_ROUTES ?? '/')
  .split(',')
  .map((r) => r.trim())
  .filter(Boolean);
const SCREENSHOT_DIR = process.env.SCREENSHOT_DIR ?? path.resolve('.parity', 'cand');
const VIDEO_DIR = process.env.VIDEO_DIR ?? path.resolve('.parity', 'cand-video');
const SKIN_MODE = process.env.SKIN_MODE ?? 'audit';
const CAPTURE_MOTION_VIDEO = process.env.CAPTURE_MOTION_VIDEO === '1';

function sanitizeRoute(route: string): string {
  const clean = route.replace(/^\/+|\/+$/g, '').replace(/[^a-zA-Z0-9_-]+/g, '_');
  return clean || 'home';
}

async function settleScrollTriggers(page: Page): Promise<void> {
  await page.evaluate(async () => {
    const doc = document.documentElement;
    const totalHeight = Math.max(doc.scrollHeight, document.body.scrollHeight);
    const step = Math.max(160, Math.floor(window.innerHeight * 0.35));

    for (let y = 0; y <= totalHeight; y += step) {
      window.scrollTo({ top: y, behavior: 'instant' as ScrollBehavior });
      await new Promise((resolve) => setTimeout(resolve, 80));
    }
    window.scrollTo({ top: totalHeight, behavior: 'instant' as ScrollBehavior });
    await new Promise((resolve) => setTimeout(resolve, 150));

    window.scrollTo({ top: 0, behavior: 'instant' as ScrollBehavior });
    await new Promise((resolve) => setTimeout(resolve, 150));
  });
}

async function waitForAssets(page: Page): Promise<void> {
  await page.evaluate(async () => {
    await document.fonts.ready;
    const images = Array.from(document.querySelectorAll('img'));
    await Promise.all(
      images.map((img) => {
        if (img.complete) return Promise.resolve();
        return new Promise<void>((resolve) => {
          img.addEventListener('load', () => resolve(), { once: true });
          img.addEventListener('error', () => resolve(), { once: true });
          setTimeout(resolve, 4000);
        });
      })
    );
  });
}

// CRITICAL: Never set reducedMotion: 'reduce' during pixel-diff QA.
test.use({ reducedMotion: 'no-preference' });

test.describe('Parity Matrix — Layout Mode (375 / 768 / 1440)', () => {
  for (const route of ROUTES) {
    for (const vp of VIEWPORTS) {
      test(`${route} @ ${vp.name}`, async ({ page }) => {
        await page.setViewportSize({ width: vp.width, height: vp.height });

        const consoleErrors: string[] = [];
        const pageErrors: string[] = [];
        const networkErrors: string[] = [];

        page.on('console', (msg) => {
          if (msg.type() === 'error') {
            consoleErrors.push(msg.text());
          }
        });
        page.on('pageerror', (err) => {
          pageErrors.push(err.message);
        });
        page.on('requestfailed', (req) => {
          networkErrors.push(`FAILED ${req.method()} ${req.url()}: ${req.failure()?.errorText ?? 'unknown'}`);
        });
        page.on('response', (res) => {
          if (res.status() >= 400) {
            networkErrors.push(`HTTP ${res.status()} ${res.url()}`);
          }
        });

        await page.addInitScript((skin) => {
          if (document.documentElement) {
            document.documentElement.dataset.skin = skin;
          }
          window.addEventListener('DOMContentLoaded', () => {
            document.documentElement.dataset.skin = skin;
          });
        }, SKIN_MODE);

        const targetUrl = `${BASE_URL}${route.startsWith('/') ? route : `/${route}`}`;
        const response = await page.goto(targetUrl, { waitUntil: 'networkidle' });

        expect(response, `Expected HTTP response for ${targetUrl}`).not.toBeNull();
        expect(response!.status(), `Expected HTTP 200 for ${targetUrl}`).toBe(200);

        await waitForAssets(page);
        await settleScrollTriggers(page);

        // Verify scroll-triggered sections & reveal targets settled visibly (opacity > 0)
        const invisibleSections = await page.evaluate(() => {
          const candidates = Array.from(
            document.querySelectorAll('main > section, [data-reveal], [data-animate], section')
          );
          const failures: string[] = [];
          for (const el of candidates) {
            const style = window.getComputedStyle(el);
            if (style.display === 'none' || style.visibility === 'hidden') continue;
            const rect = el.getBoundingClientRect();
            if (rect.width === 0 || rect.height === 0) continue;
            const opacity = Number.parseFloat(style.opacity);
            if (Number.isNaN(opacity) || opacity <= 0) {
              const id = el.id ? `#${el.id}` : el.tagName.toLowerCase();
              failures.push(`${id} (opacity=${style.opacity})`);
            }
          }
          return failures;
        });

        expect(
          invisibleSections,
          `Scroll-trigger settlement failed (opacity <= 0): ${invisibleSections.join(', ')}`
        ).toEqual([]);

        // Verify zero horizontal overflow
        const overflow = await page.evaluate(() => ({
          scrollWidth: document.documentElement.scrollWidth,
          innerWidth: window.innerWidth,
        }));
        expect(
          overflow.scrollWidth,
          `Horizontal overflow detected: scrollWidth=${overflow.scrollWidth} > innerWidth=${overflow.innerWidth}`
        ).toBeLessThanOrEqual(overflow.innerWidth);

        // Assert zero runtime & network errors
        expect(consoleErrors, `Console errors:\n${consoleErrors.join('\n')}`).toEqual([]);
        expect(pageErrors, `Page errors:\n${pageErrors.join('\n')}`).toEqual([]);
        expect(networkErrors, `Network errors:\n${networkErrors.join('\n')}`).toEqual([]);

        // Capture frozen Layout Mode screenshot
        fs.mkdirSync(SCREENSHOT_DIR, { recursive: true });
        const fileName = `${sanitizeRoute(route)}__${vp.name}.png`;
        const outPath = path.join(SCREENSHOT_DIR, fileName);

        await page.screenshot({
          path: outPath,
          fullPage: true,
          animations: 'disabled',
          caret: 'hide',
          scale: 'css',
        });
      });
    }
  }
});

test.describe('Parity Matrix — Motion Mode (Live Animation Recording)', () => {
  test.skip(!CAPTURE_MOTION_VIDEO, 'Set CAPTURE_MOTION_VIDEO=1 to record Motion Mode video');

  test('desktop-1440 motion capture', async ({ browser }) => {
    fs.mkdirSync(VIDEO_DIR, { recursive: true });
    const context = await browser.newContext({
      viewport: { width: 1440, height: 900 },
      reducedMotion: 'no-preference',
      recordVideo: { dir: VIDEO_DIR, size: { width: 1440, height: 900 } },
    });

    const page = await context.newPage();
    await page.addInitScript((skin) => {
      document.addEventListener('DOMContentLoaded', () => {
        document.documentElement.dataset.skin = skin;
      });
    }, SKIN_MODE);

    const route = ROUTES[0] ?? '/';
    const targetUrl = `${BASE_URL}${route.startsWith('/') ? route : `/${route}`}`;
    const response = await page.goto(targetUrl, { waitUntil: 'networkidle' });
    expect(response?.status()).toBe(200);
    await waitForAssets(page);

    // Exercise interpolated pointer sweep & bidirectional smooth scroll with animations allowed
    const interactive = page.locator('a, button').first();
    if ((await interactive.count()) > 0) {
      const box = await interactive.boundingBox();
      if (box) {
        await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2, { steps: 12 });
        await page.waitForTimeout(250);
      }
    }

    const totalHeight = await page.evaluate(() => document.documentElement.scrollHeight);
    for (let y = 0; y <= totalHeight; y += 220) {
      await page.evaluate((top) => window.scrollTo({ top, behavior: 'smooth' }), y);
      await page.waitForTimeout(160);
    }
    await page.evaluate(() => window.scrollTo({ top: 0, behavior: 'smooth' }));
    await page.waitForTimeout(400);

    const video = page.video();
    await context.close();
    const recordedPath = await video?.path();
    expect(recordedPath).toBeTruthy();
  });
});
