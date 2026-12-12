#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";

const args = process.argv.slice(2);
let sourcePath = path.resolve(process.cwd(), "plugin.source.json");
let outRoot = process.cwd();
let checkOnly = false;

for (let i = 0; i < args.length; i += 1) {
  const arg = args[i];
  if (arg === "--source" && args[i + 1]) {
    sourcePath = path.resolve(args[++i]);
  } else if (arg === "--out" && args[i + 1]) {
    outRoot = path.resolve(args[++i]);
  } else if (arg === "--check") {
    checkOnly = true;
  } else if (arg === "-h" || arg === "--help") {
    console.log("Usage: node generate-manifests.mjs [--source plugin.source.json] [--out .] [--check]");
    process.exit(0);
  } else {
    console.error(`Unknown argument: ${arg}`);
    process.exit(1);
  }
}

if (!fs.existsSync(sourcePath)) {
  console.error(`Missing source manifest: ${sourcePath}`);
  process.exit(1);
}

const src = JSON.parse(fs.readFileSync(sourcePath, "utf8"));
const requiredFields = ["slug", "displayName", "version", "description", "author", "license", "repository"];
for (const field of requiredFields) {
  if (!src[field]) {
    console.error(`Invalid plugin.source.json: missing required field '${field}'`);
    process.exit(1);
  }
}

const slug = src.slug;
const skills = Array.isArray(src.skills) && src.skills.length > 0 ? src.skills : [`skills/${slug}`];
const mcp = src.mcpServer || null;
const envVars = Array.isArray(mcp?.envVars) ? mcp.envVars : [];
const targets = src.targets || {};

const envPlaceholderMap = Object.fromEntries(
  envVars.map((v) => [v.name, `\${${v.name}}`])
);
const mcpbUserConfig = Object.fromEntries(
  envVars.map((v) => [
    v.name,
    {
      type: "string",
      title: v.name,
      description: v.description || v.name,
      required: Boolean(v.required),
      sensitive: v.secret !== false
    }
  ])
);
const mcpbEnvMap = Object.fromEntries(
  envVars.map((v) => [v.name, `\${user_config.${v.name}}`])
);

const json = (obj) => `${JSON.stringify(obj, null, 2)}\n`;
const qYaml = (s) => JSON.stringify(String(s));

const outputs = new Map();

// 1. Agent Plugins 1.0 (strict closed schema at root plugin.json)
if (targets.agentPlugins !== false) {
  const rootPlugin = {
    name: slug,
    version: src.version,
    description: src.description,
    skills
  };
  if (mcp) {
    rootPlugin.mcp = "./mcp.json";
    outputs.set("mcp.json", json({
      mcpServers: {
        [slug]: {
          command: mcp.command,
          args: mcp.args || [],
          ...(Object.keys(envPlaceholderMap).length ? { env: envPlaceholderMap } : {})
        }
      }
    }));
  }
  outputs.set("plugin.json", json(rootPlugin));
}

// 2. Claude Code (.claude-plugin/plugin.json, .mcp.json, .claude-plugin/marketplace.json)
if (targets.claude !== false) {
  outputs.set(".claude-plugin/plugin.json", json({
    name: slug,
    version: src.version,
    description: src.description,
    author: src.author,
    license: src.license,
    repository: src.repository,
    skills: "./skills",
    ...(mcp ? { mcpServers: "./.mcp.json" } : {})
  }));
  outputs.set(".claude-plugin/marketplace.json", json({
    name: `${slug}-marketplace`,
    owner: src.author,
    plugins: [
      {
        name: slug,
        source: "./",
        description: src.description,
        version: src.version
      }
    ]
  }));
  if (mcp) {
    outputs.set(".mcp.json", json({
      mcpServers: {
        [slug]: {
          command: mcp.command,
          args: mcp.args || [],
          ...(Object.keys(envPlaceholderMap).length ? { env: envPlaceholderMap } : {})
        }
      }
    }));
  }
}

// 3. OpenAI Codex CLI (.codex-plugin/plugin.json + .agents/plugins/marketplace.json)
if (targets.codex !== false) {
  outputs.set(".codex-plugin/plugin.json", json({
    name: slug,
    displayName: src.displayName,
    version: src.version,
    description: src.description,
    author: src.author,
    skills,
    ...(mcp ? { mcp: "./mcp.json" } : {})
  }));
  outputs.set(".agents/plugins/marketplace.json", json({
    name: `${slug}-codex-marketplace`,
    plugins: [
      {
        name: slug,
        version: src.version,
        description: src.description,
        path: "."
      }
    ]
  }));
}

// 4. Cursor (.cursor-plugin/plugin.json)
if (targets.cursor !== false) {
  outputs.set(".cursor-plugin/plugin.json", json({
    name: slug,
    displayName: src.displayName,
    version: src.version,
    description: src.description,
    author: typeof src.author === "string" ? src.author : src.author.name,
    license: src.license,
    repository: src.repository,
    skills,
    ...(mcp ? { mcpServers: "./mcp.json" } : {})
  }));
}

// 5. Google Antigravity (.antigravity-plugin/plugin.json + mcp_config.json using serverUrl)
if (targets.antigravity !== false) {
  outputs.set(".antigravity-plugin/plugin.json", json({
    name: slug,
    displayName: src.displayName,
    version: src.version,
    description: src.description,
    skills,
    ...(mcp ? { mcpConfig: "./mcp_config.json" } : {})
  }));
  if (mcp) {
    const agServers = {
      [slug]: {
        command: mcp.command,
        args: mcp.args || [],
        ...(Object.keys(envPlaceholderMap).length ? { env: envPlaceholderMap } : {})
      }
    };
    if (mcp.httpUrl) {
      agServers[`${slug}-remote`] = {
        serverUrl: mcp.httpUrl,
        disabled: true
      };
    }
    outputs.set("mcp_config.json", json({ mcpServers: agServers }));
  }
}

// 6. Gemini CLI (gemini-extension.json — explicit settings.envVar required)
if (targets.gemini !== false) {
  const gem = {
    name: slug,
    version: src.version,
    description: src.description,
    contextFileName: "AGENTS.md",
    ...(mcp ? {
      mcpServers: {
        [slug]: {
          command: mcp.command,
          args: mcp.args || [],
          ...(Object.keys(envPlaceholderMap).length ? { env: envPlaceholderMap } : {})
        }
      }
    } : {}),
    ...(envVars.length ? {
      settings: envVars.map((v) => ({
        name: v.name,
        description: v.description || v.name,
        envVar: v.name,
        sensitive: v.secret !== false
      }))
    } : {})
  };
  outputs.set("gemini-extension.json", json(gem));
}

// 7. Hermes Agent (plugin.yaml)
if (targets.hermes !== false) {
  const hermesYaml = [
    `name: ${qYaml(slug)}`,
    `version: ${qYaml(src.version)}`,
    `description: ${qYaml(src.description)}`,
    `entrypoint: "hermes_plugin:register"`,
    `skills:`,
    ...skills.map((s) => `  - ${qYaml(s)}`),
    `hooks: []`,
    ""
  ].join("\n");
  outputs.set("plugin.yaml", hermesYaml);
}

// 8. OpenClaw (openclaw.plugin.json — routes MCP via mcporter bridge, zero native mcpServers)
if (targets.openclaw !== false) {
  outputs.set("openclaw.plugin.json", json({
    id: slug,
    name: src.displayName,
    version: src.version,
    description: src.description,
    skills,
    mcpBridge: mcp ? {
      provider: "mcporter",
      serverName: slug,
      command: mcp.command,
      args: mcp.args || []
    } : undefined,
    configSchema: {
      type: "object",
      additionalProperties: false,
      properties: Object.fromEntries(
        envVars.map((v) => [v.name, { type: "string", description: v.description || v.name }])
      )
    }
  }));
}

// 9. Claude Desktop MCPB v0.4 (manifest.json)
if (targets.mcpb !== false && mcp) {
  const mcpbRuntime = mcp.runtime === "python" ? "python" : mcp.runtime === "binary" ? "binary" : "node";
  const mcpbArgs = mcp.entryPoint
    ? [mcp.entryPoint.startsWith("${__dirname}") ? mcp.entryPoint : `\${__dirname}/${mcp.entryPoint}`, "--stdio"]
    : (mcp.args || []);
  outputs.set("manifest.json", json({
    manifest_version: "0.4",
    name: slug,
    display_name: src.displayName,
    version: src.version,
    description: src.description,
    author: typeof src.author === "string" ? { name: src.author } : src.author,
    license: src.license,
    repository: { type: "git", url: src.repository },
    server: {
      type: mcpbRuntime,
      entry_point: mcp.entryPoint || "dist/server.js",
      mcp_config: {
        command: mcp.command,
        args: mcpbArgs,
        ...(Object.keys(mcpbEnvMap).length ? { env: mcpbEnvMap } : {})
      }
    },
    ...(Object.keys(mcpbUserConfig).length ? { user_config: mcpbUserConfig } : {})
  }));
}

// 10. LibreChat & Open WebUI (config/librechat.mcp.yaml + config/mcpo.config.json)
if (targets.chatClients !== false && mcp) {
  const lcLines = [
    "mcpServers:",
    `  ${slug}:`,
    mcp.httpUrl ? `    type: streamable-http` : `    type: stdio`,
    ...(mcp.httpUrl
      ? [`    url: ${qYaml(mcp.httpUrl)}`]
      : [
          `    command: ${qYaml(mcp.command)}`,
          `    args:`,
          ...(mcp.args || []).map((a) => `      - ${qYaml(a)}`)
        ]),
    ...(envVars.length
      ? [
          `    env:`,
          ...envVars.map((v) => `      ${v.name}: ${qYaml(`\${${v.name}}`)}`)
        ]
      : []),
    ""
  ].join("\n");
  outputs.set("config/librechat.mcp.yaml", lcLines);

  outputs.set("config/mcpo.config.json", json({
    mcpServers: {
      [slug]: {
        command: mcp.command,
        args: mcp.args || [],
        ...(Object.keys(envPlaceholderMap).length ? { env: envPlaceholderMap } : {})
      }
    }
  }));
}

let driftCount = 0;
for (const [relPath, expectedContent] of outputs.entries()) {
  const absPath = path.resolve(outRoot, relPath);
  if (checkOnly) {
    if (!fs.existsSync(absPath)) {
      console.error(`[DRIFT] Missing generated manifest: ${relPath}`);
      driftCount += 1;
      continue;
    }
    const current = fs.readFileSync(absPath, "utf8");
    if (current !== expectedContent) {
      console.error(`[DRIFT] Out-of-sync manifest: ${relPath}`);
      driftCount += 1;
    } else {
      console.log(`[OK] ${relPath}`);
    }
  } else {
    fs.mkdirSync(path.dirname(absPath), { recursive: true });
    fs.writeFileSync(absPath, expectedContent, "utf8");
    console.log(`[WRITE] ${relPath}`);
  }
}

if (checkOnly && driftCount > 0) {
  console.error(`\nManifest drift detected in ${driftCount} file(s). Run: node manifests/generate-manifests.mjs`);
  process.exit(1);
}
