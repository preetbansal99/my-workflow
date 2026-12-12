#!/usr/bin/env node
/**
 * Immutable 10-band vertical pixelmatch triage harness.
 * Compares reference vs candidate full-page PNGs with includeAA: false
 * and reports per-band match percentages and failing yRange slices as JSON.
 */

import fs from 'node:fs';
import path from 'node:path';

const BAND_COUNT = 10;
const DEFAULT_THRESHOLD_PCT = 95.0;
const DEFAULT_PIXEL_THRESHOLD = 0.1;

function printHelp() {
  const usage = `Usage: visual_diff.mjs <reference.png> <candidate.png> [options]

Options:
  --out <path>              Write combined visual diff PNG to <path>
  --threshold <pct>         Minimum overall & per-band match % (default: ${DEFAULT_THRESHOLD_PCT})
  --pixel-threshold <num>   pixelmatch color sensitivity 0..1 (default: ${DEFAULT_PIXEL_THRESHOLD})
  --help, -h                Show this help message

Outputs structured JSON to stdout. Exits 0 if all 10 bands and overall >= threshold, 1 otherwise.`;
  process.stdout.write(`${usage}\n`);
}

function parseArgs(argv) {
  const args = {
    refPath: '',
    candPath: '',
    outPath: '',
    thresholdPct: DEFAULT_THRESHOLD_PCT,
    pixelThreshold: DEFAULT_PIXEL_THRESHOLD,
    help: false,
  };

  const positional = [];
  for (let i = 0; i < argv.length; i += 1) {
    const token = argv[i];
    if (token === '--help' || token === '-h') {
      args.help = true;
      return args;
    }
    if (token === '--out') {
      args.outPath = argv[++i] ?? '';
    } else if (token === '--threshold') {
      args.thresholdPct = Number.parseFloat(argv[++i] ?? '');
    } else if (token === '--pixel-threshold') {
      args.pixelThreshold = Number.parseFloat(argv[++i] ?? '');
    } else if (token.startsWith('-')) {
      throw new Error(`Unknown option: ${token}`);
    } else {
      positional.push(token);
    }
  }

  [args.refPath, args.candPath] = positional;
  return args;
}

function normalizeImageBuffer(png, targetWidth, targetHeight, oobRgba) {
  const out = Buffer.allocUnsafe(targetWidth * targetHeight * 4);
  for (let y = 0; y < targetHeight; y += 1) {
    for (let x = 0; x < targetWidth; x += 1) {
      const dstIdx = (y * targetWidth + x) * 4;
      if (x < png.width && y < png.height) {
        const srcIdx = (y * png.width + x) * 4;
        out[dstIdx] = png.data[srcIdx];
        out[dstIdx + 1] = png.data[srcIdx + 1];
        out[dstIdx + 2] = png.data[srcIdx + 2];
        out[dstIdx + 3] = png.data[srcIdx + 3];
      } else {
        out[dstIdx] = oobRgba[0];
        out[dstIdx + 1] = oobRgba[1];
        out[dstIdx + 2] = oobRgba[2];
        out[dstIdx + 3] = oobRgba[3];
      }
    }
  }
  return out;
}

function roundPct(value) {
  return Math.round(value * 100) / 100;
}

async function main() {
  let args;
  try {
    args = parseArgs(process.argv.slice(2));
  } catch (err) {
    process.stderr.write(`Error: ${err instanceof Error ? err.message : String(err)}\n`);
    printHelp();
    process.exit(2);
  }

  if (args.help) {
    printHelp();
    process.exit(0);
  }

  if (!args.refPath || !args.candPath) {
    process.stderr.write('Error: Both <reference.png> and <candidate.png> are required.\n');
    printHelp();
    process.exit(2);
  }

  if (Number.isNaN(args.thresholdPct) || args.thresholdPct < 0 || args.thresholdPct > 100) {
    process.stderr.write('Error: --threshold must be a number between 0 and 100.\n');
    process.exit(2);
  }

  if (Number.isNaN(args.pixelThreshold) || args.pixelThreshold < 0 || args.pixelThreshold > 1) {
    process.stderr.write('Error: --pixel-threshold must be a number between 0 and 1.\n');
    process.exit(2);
  }

  let pixelmatch;
  let PNG;
  try {
    ({ default: pixelmatch } = await import('pixelmatch'));
    ({ PNG } = await import('pngjs'));
  } catch (err) {
    process.stderr.write(
      `Error: Missing runtime dependency (install 'pixelmatch' and 'pngjs'): ${
        err instanceof Error ? err.message : String(err)
      }\n`
    );
    process.exit(2);
  }

  const refPng = PNG.sync.read(fs.readFileSync(args.refPath));
  const candPng = PNG.sync.read(fs.readFileSync(args.candPath));

  const width = Math.max(refPng.width, candPng.width);
  const height = Math.max(refPng.height, candPng.height);

  const refData =
    refPng.width === width && refPng.height === height
      ? refPng.data
      : normalizeImageBuffer(refPng, width, height, [255, 0, 255, 255]);
  const candData =
    candPng.width === width && candPng.height === height
      ? candPng.data
      : normalizeImageBuffer(candPng, width, height, [0, 255, 0, 255]);

  const diffPng = args.outPath ? new PNG({ width, height }) : null;
  const bands = [];
  let totalMismatched = 0;

  for (let band = 0; band < BAND_COUNT; band += 1) {
    const yStart = Math.floor((band * height) / BAND_COUNT);
    const yEndExclusive = Math.floor(((band + 1) * height) / BAND_COUNT);
    const bandHeight = Math.max(0, yEndExclusive - yStart);

    if (bandHeight === 0) {
      bands.push({
        band,
        yRange: [yStart, yStart],
        matchPct: 100,
        mismatchedPixels: 0,
        totalPixels: 0,
        passed: true,
      });
      continue;
    }

    const byteStart = yStart * width * 4;
    const byteEnd = yEndExclusive * width * 4;
    const refSlice = refData.subarray(byteStart, byteEnd);
    const candSlice = candData.subarray(byteStart, byteEnd);
    const diffSlice = diffPng ? diffPng.data.subarray(byteStart, byteEnd) : null;

    const mismatched = pixelmatch(refSlice, candSlice, diffSlice, width, bandHeight, {
      threshold: args.pixelThreshold,
      includeAA: false,
    });

    const bandPixels = width * bandHeight;
    const matchPct = roundPct(((bandPixels - mismatched) / bandPixels) * 100);
    totalMismatched += mismatched;

    bands.push({
      band,
      yRange: [yStart, yEndExclusive - 1],
      matchPct,
      mismatchedPixels: mismatched,
      totalPixels: bandPixels,
      passed: matchPct >= args.thresholdPct,
    });
  }

  if (diffPng && args.outPath) {
    fs.mkdirSync(path.dirname(path.resolve(args.outPath)), { recursive: true });
    fs.writeFileSync(args.outPath, PNG.sync.write(diffPng));
  }

  const totalPixels = width * height;
  const overallMatchPct = totalPixels > 0 ? roundPct(((totalPixels - totalMismatched) / totalPixels) * 100) : 100;
  const failingBands = bands.filter((b) => !b.passed);
  const passed = overallMatchPct >= args.thresholdPct && failingBands.length === 0;

  const report = {
    passed,
    thresholdPct: args.thresholdPct,
    pixelThreshold: args.pixelThreshold,
    includeAA: false,
    dimensionsMatch: refPng.width === candPng.width && refPng.height === candPng.height,
    reference: { path: args.refPath, width: refPng.width, height: refPng.height },
    candidate: { path: args.candPath, width: candPng.width, height: candPng.height },
    overallMatchPct,
    overallMismatchedPixels: totalMismatched,
    totalPixels,
    diffOutPath: args.outPath || null,
    failingBands: failingBands.map((b) => ({
      band: b.band,
      yRange: b.yRange,
      matchPct: b.matchPct,
      mismatchedPixels: b.mismatchedPixels,
    })),
    bands,
  };

  process.stdout.write(`${JSON.stringify(report, null, 2)}\n`);
  process.exit(passed ? 0 : 1);
}

main().catch((err) => {
  process.stderr.write(`Fatal error: ${err instanceof Error ? err.stack || err.message : String(err)}\n`);
  process.exit(2);
});
