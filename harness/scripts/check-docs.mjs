#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';

const DEFAULT_DOCS = ['AGENTS.md', 'CLAUDE.md', 'PROJECT_BRAIN.md'];
const TEMPLATE_TARGETS = new Set(['PROJECT_BRAIN.md']);
const OPTIONAL_TIER_PATHS = new Set([
  'docs/index.md',
  'docs/adr',
  'docs/production.md',
]);
const KNOWN_EXT_RE =
  /\.(?:md|mdx|mjs|cjs|js|jsx|ts|tsx|json|yml|yaml|sh|bash|zsh|py|toml|sql|css|scss|html|txt|csv|lock)$/i;
const FRAMEWORK_NAMES_RE =
  /^(?:node|next|nuxt|vue|react|express|svelte|three|alpine|chart|reveal|ember|backbone|electron|socket|angular|deno|bun)\.js$/i;
const KNOWN_ROOT_DIRS = new Set([
  'src',
  'app',
  'lib',
  'docs',
  'test',
  'tests',
  'scripts',
  'harness',
  'packages',
  'apps',
  'supabase',
  'prisma',
  'public',
  'config',
  'components',
  'pages',
  'api',
  'skills',
  'commands',
]);
const SECRET_PATTERNS = [
  { label: 'sk- key', regex: /(?<![A-Za-z0-9])sk-[A-Za-z0-9_-]{16,}/ },
  { label: 'ghp_ token', regex: /(?<![A-Za-z0-9])ghp_[A-Za-z0-9_]{20,}/ },
  { label: 'AKIA key', regex: /\bAKIA[0-9A-Z]{16}\b/ },
  { label: 'AIza key', regex: /\bAIza[0-9A-Za-z_-]{30,}\b/ },
  { label: '-----BEGIN key block', regex: /-----BEGIN\b/ },
  { label: 'Bearer token', regex: /\bBearer\s+[A-Za-z0-9._~+/-]{16,}=*/ },
];

function parseArgs(argv) {
  let rootDir = process.cwd();
  let strictTemplates = false;
  const extraFiles = [];

  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    if (arg === '--strict-templates') {
      strictTemplates = true;
    } else if (arg === '--root') {
      const next = argv[i + 1];
      if (!next || next.startsWith('-')) {
        throw new Error('--root requires a directory argument');
      }
      rootDir = path.resolve(next);
      i += 1;
    } else if (arg.startsWith('--root=')) {
      rootDir = path.resolve(arg.slice('--root='.length));
    } else if (arg === '-h' || arg === '--help') {
      console.log(
        'Usage: node harness/scripts/check-docs.mjs [--root <dir>] [--strict-templates] [extra-doc.md ...]'
      );
      process.exit(0);
    } else if (arg.startsWith('-')) {
      throw new Error(`Unknown option: ${arg}`);
    } else {
      extraFiles.push(arg);
    }
  }

  return { rootDir, strictTemplates, extraFiles };
}

function countLines(content) {
  if (content.length === 0) return 0;
  const trimmed = content.endsWith('\n') ? content.slice(0, -1) : content;
  return trimmed.split(/\r?\n/).length;
}

function maskFencedCodeBlocks(lines) {
  let activeFence = null;
  return lines.map((line) => {
    const match = line.match(/^\s*(`{3,}|~{3,})(.*)$/);
    if (match) {
      const marker = match[1];
      const rest = match[2];
      if (!activeFence) {
        activeFence = { char: marker[0], len: marker.length };
        return '';
      }
      if (
        marker[0] === activeFence.char &&
        marker.length >= activeFence.len &&
        rest.trim() === ''
      ) {
        activeFence = null;
        return '';
      }
    }
    return activeFence ? '' : line;
  });
}

function isPlausibleRepoPath(token, rootDir) {
  if (!token || /\s/.test(token)) return false;
  if (/^[-@~/#]/.test(token)) return false;
  if (/^[a-zA-Z][a-zA-Z0-9+.-]*:\/\//.test(token) || /^mailto:/i.test(token)) {
    return false;
  }
  if (/->|=>|::|==|!=|<=|>=|\|\||&&|[();,'"\\=]/.test(token)) return false;

  const normalized = token.replace(/^\.\//, '');
  if (!normalized || normalized === '.' || normalized === '..') return false;
  if (!normalized.includes('/') && FRAMEWORK_NAMES_RE.test(normalized)) {
    return false;
  }
  if (KNOWN_EXT_RE.test(normalized)) return true;
  if (!normalized.includes('/')) return false;

  if (normalized.startsWith('.') || normalized.endsWith('/')) return true;
  const segments = normalized.split('/').filter(Boolean);
  if (segments.length >= 3) return true;

  const firstSeg = segments[0];
  if (KNOWN_ROOT_DIRS.has(firstSeg)) return true;
  const firstDirPath = path.join(rootDir, firstSeg);
  return fs.existsSync(firstDirPath) && fs.statSync(firstDirPath).isDirectory();
}

function main() {
  let opts;
  try {
    opts = parseArgs(process.argv.slice(2));
  } catch (err) {
    console.error(`Error: ${err.message}`);
    process.exit(1);
  }

  const { rootDir, strictTemplates, extraFiles } = opts;
  const errors = [];
  const warnings = [];
  const passes = [];
  const skips = [];

  // Check 1: Root AGENTS.md exists and is <= 100 lines (warn > 80)
  const agentsRel = 'AGENTS.md';
  const agentsPath = path.join(rootDir, agentsRel);
  if (!fs.existsSync(agentsPath)) {
    errors.push(`${agentsRel}:1 missing required root ${agentsRel}`);
  } else {
    const content = fs.readFileSync(agentsPath, 'utf8');
    const lineCount = countLines(content);
    if (lineCount > 100) {
      errors.push(`${agentsRel}:1-${lineCount} has ${lineCount} lines (max 100)`);
    } else if (lineCount > 80) {
      warnings.push(`${agentsRel}:1-${lineCount} has ${lineCount} lines (warn > 80)`);
      passes.push(`${agentsRel}:1-${lineCount} exists (${lineCount} lines <= 100)`);
    } else {
      passes.push(`${agentsRel}:1-${lineCount} exists (${lineCount} lines <= 80)`);
    }
  }

  // Check 2: Backticked repo file paths in AGENTS.md, CLAUDE.md, PROJECT_BRAIN.md (+ any extra files)
  const isTemplateRepo =
    !fs.existsSync(path.join(rootDir, 'PROJECT_BRAIN.md')) &&
    fs.existsSync(path.join(rootDir, 'PROJECT_BRAIN.template.md'));
  const docsToCheck = [...new Set([...DEFAULT_DOCS, ...extraFiles])];
  const handoffDirExists = fs.existsSync(path.join(rootDir, '.agents/handoffs'));

  for (const relDoc of docsToCheck) {
    const absDoc = path.resolve(rootDir, relDoc);
    if (!fs.existsSync(absDoc)) {
      if (relDoc !== 'AGENTS.md') {
        skips.push(`${relDoc}:1 not present (skipped)`);
      }
      continue;
    }

    const isTemplateFile = relDoc.endsWith('.template.md');
    const docContent = fs.readFileSync(absDoc, 'utf8');
    const docLineCount = countLines(docContent);
    const rawLines = docContent.split(/\r?\n/);
    const unmaskedLines = maskFencedCodeBlocks(rawLines);
    let verifiedCount = 0;

    for (let idx = 0; idx < unmaskedLines.length; idx += 1) {
      const lineNum = idx + 1;
      const lineText = unmaskedLines[idx];
      if (!lineText) continue;

      for (const match of lineText.matchAll(/`([^`\n]+)`/g)) {
        const token = match[1].trim();
        const hasPlaceholder = /[<>\[\]{}$*?]|\.\.\./.test(token);

        if (hasPlaceholder) {
          if (isTemplateFile && strictTemplates && (token.includes('/') || KNOWN_EXT_RE.test(token))) {
            errors.push(`${relDoc}:${lineNum} unfilled template placeholder \`${token}\``);
          }
          continue;
        }

        if (!isPlausibleRepoPath(token, rootDir)) continue;

        const normalized = token.replace(/^\.\//, '');
        const expectsDir = normalized.endsWith('/');
        const noTrail = normalized.replace(/\/+$/, '');

        if (!strictTemplates && noTrail === '.agents/handoffs/LATEST.md' && !handoffDirExists) {
          skips.push(`${relDoc}:${lineNum} optional runtime file \`${token}\` (.agents/handoffs/ absent)`);
          continue;
        }

        if (!strictTemplates && relDoc === 'AGENTS.md' && OPTIONAL_TIER_PATHS.has(noTrail) && !fs.existsSync(path.resolve(rootDir, noTrail))) {
          skips.push(`${relDoc}:${lineNum} optional tier path \`${token}\` (not required for <10k LOC repos)`);
          continue;
        }

        if (isTemplateRepo && !strictTemplates && TEMPLATE_TARGETS.has(noTrail)) {
          skips.push(`${relDoc}:${lineNum} template-target \`${token}\` (expected in template repo)`);
          continue;
        }

        const resolved = path.resolve(rootDir, noTrail);
        const insideRoot =
          resolved === rootDir || resolved.startsWith(rootDir + path.sep);

        if (!insideRoot || !fs.existsSync(resolved)) {
          errors.push(`${relDoc}:${lineNum} missing referenced path \`${token}\``);
        } else if (expectsDir && !fs.statSync(resolved).isDirectory()) {
          errors.push(`${relDoc}:${lineNum} expected directory for \`${token}\``);
        } else {
          verifiedCount += 1;
        }
      }
    }

    passes.push(`${relDoc}:1-${docLineCount} verified ${verifiedCount} referenced path(s)`);
  }

  // Check 3: Scan .agents/handoffs/LATEST.md (if present) for secret/key patterns
  const latestRel = '.agents/handoffs/LATEST.md';
  const latestAbs = path.join(rootDir, latestRel);
  if (!fs.existsSync(latestAbs)) {
    skips.push(`${latestRel}:1 not present (secret scan skipped)`);
  } else {
    const handoffContent = fs.readFileSync(latestAbs, 'utf8');
    const handoffLineCount = countLines(handoffContent);
    const handoffLines = handoffContent.split(/\r?\n/);
    let secretHits = 0;
    for (let idx = 0; idx < handoffLines.length; idx += 1) {
      const lineNum = idx + 1;
      const lineText = handoffLines[idx];
      for (const { label, regex } of SECRET_PATTERNS) {
        if (regex.test(lineText)) {
          errors.push(`${latestRel}:${lineNum} matched secret pattern (${label})`);
          secretHits += 1;
        }
      }
    }
    if (secretHits === 0) {
      passes.push(`${latestRel}:1-${handoffLineCount} clean (0 secret pattern matches)`);
    }
  }

  // Check 4: Clean, concise pass/fail summary
  console.log(`check-docs (${rootDir})${strictTemplates ? ' [strict-templates]' : ''}`);
  for (const msg of passes) console.log(`  PASS  ${msg}`);
  for (const msg of skips) console.log(`  SKIP  ${msg}`);
  for (const msg of warnings) console.log(`  WARN  ${msg}`);
  for (const msg of errors) console.log(`  FAIL  ${msg}`);

  const status = errors.length === 0 ? 'PASS' : 'FAIL';
  console.log(`Result: ${status} (${errors.length} error(s), ${warnings.length} warning(s))`);
  process.exit(errors.length === 0 ? 0 : 1);
}

main();
