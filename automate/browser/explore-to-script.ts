/**
 * Deterministic Playwright starter compiled from an exploratory browser session.
 * Features:
 *  - Explicit navigation & action timeouts
 *  - allowed_domains enforcement on every request/navigation
 *  - storageState persistence with indexedDB: true
 *  - Pre-flight /api/me session health check before interactive auth
 *  - Bounded execution (never uses --no-sandbox)
 *
 * Validate syntax with Node 22+:
 *   node --experimental-strip-types explore-to-script.ts --help
 */

import fs from "node:fs";
import path from "node:path";

interface RunConfig {
  baseUrl: string;
  apiMePath: string;
  storageStatePath: string;
  allowedDomains: string[];
  timeoutMs: number;
  headless: boolean;
  dryRun: boolean;
}

function parseArgs(argv: string[]): RunConfig | "help" {
  if (argv.includes("--help") || argv.includes("-h")) {
    return "help";
  }

  const baseUrl = process.env.TARGET_BASE_URL ?? "https://example.com";
  const parsedHost = new URL(baseUrl).hostname;
  const allowedEnv = process.env.ALLOWED_DOMAINS;
  const allowedDomains = allowedEnv
    ? allowedEnv.split(",").map((d) => d.trim()).filter(Boolean)
    : [parsedHost];

  return {
    baseUrl,
    apiMePath: process.env.API_ME_PATH ?? "/api/me",
    storageStatePath: process.env.STORAGE_STATE_PATH ?? path.resolve(".auth/storage-state.json"),
    allowedDomains,
    timeoutMs: Number(process.env.PW_TIMEOUT_MS ?? 15_000),
    headless: process.env.PW_HEADLESS !== "false",
    dryRun: argv.includes("--dry-run"),
  };
}

function isAllowedUrl(rawUrl: string, allowedDomains: string[]): boolean {
  try {
    const u = new URL(rawUrl);
    if (u.protocol !== "https:" && u.protocol !== "http:") {
      return false;
    }
    return allowedDomains.some(
      (domain) => u.hostname === domain || u.hostname.endsWith(`.${domain}`),
    );
  } catch {
    return false;
  }
}

async function main(): Promise<void> {
  const cfg = parseArgs(process.argv.slice(2));
  if (cfg === "help") {
    console.log(
      [
        "Usage: node --experimental-strip-types explore-to-script.ts [--dry-run] [--help]",
        "Env vars: TARGET_BASE_URL, API_ME_PATH, STORAGE_STATE_PATH, ALLOWED_DOMAINS, PW_TIMEOUT_MS, PW_HEADLESS",
      ].join("\n"),
    );
    return;
  }

  if (cfg.dryRun) {
    console.log(JSON.stringify({ status: "dry-run", config: cfg }, null, 2));
    return;
  }

  // Lazy import keeps CLI --help / --dry-run runnable without playwright installed
  const { chromium } = await import("playwright");

  const hasState = fs.existsSync(cfg.storageStatePath);
  const browser = await chromium.launch({
    headless: cfg.headless,
    // Never pass --no-sandbox; use hardened container seccomp/userns instead
    args: ["--disable-dev-shm-usage"],
  });

  try {
    const context = await browser.newContext({
      viewport: { width: 1280, height: 720 },
      storageState: hasState ? cfg.storageStatePath : undefined,
    });
    context.setDefaultTimeout(cfg.timeoutMs);
    context.setDefaultNavigationTimeout(cfg.timeoutMs);

    // Enforce allowed_domains across all top-level and subresource network requests
    await context.route("**/*", async (route) => {
      const reqUrl = route.request().url();
      if (!isAllowedUrl(reqUrl, cfg.allowedDomains)) {
        await route.abort("blockedbyclient");
        return;
      }
      await route.continue();
    });

    const page = await context.newPage();

    // 1. Pre-flight auth check via /api/me before driving login UI
    const meUrl = new URL(cfg.apiMePath, cfg.baseUrl).toString();
    const meResp = await page.request.get(meUrl, { timeout: cfg.timeoutMs });
    if (meResp.status() !== 200) {
      console.error(`Session invalid (${meResp.status()}) at ${meUrl}; perform interactive auth first.`);
      process.exitCode = 2;
      return;
    }

    // 2. Deterministic navigation & extraction steps (replace with compiled selectors)
    await page.goto(cfg.baseUrl, { waitUntil: "domcontentloaded", timeout: cfg.timeoutMs });
    const title = await page.title();
    console.log(JSON.stringify({ url: page.url(), title, sessionValid: true }));

    // 3. Persist storageState including IndexedDB
    fs.mkdirSync(path.dirname(cfg.storageStatePath), { recursive: true });
    await context.storageState({ path: cfg.storageStatePath, indexedDB: true });
  } finally {
    await browser.close();
  }
}

await main();
