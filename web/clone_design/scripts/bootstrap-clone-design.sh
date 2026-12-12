#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
KIT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd -P)"

DRY_RUN=false
FORCE=false
INSTALL_CLIS=false
MODE="auto"
TARGET_DIR=""

usage() {
  cat <<'EOF'
Usage: bootstrap-clone-design.sh [OPTIONS]

Bootstrap a target project with clone-design verification tools, dual-skin/content
scaffolding, and motion blueprint stubs (physical files only, zero symlinks).

Options:
  --target <dir>             Target project directory to scaffold
  --mode <auto|video|url-only>
                             Extraction mode stored in .clone_cache/config.json (default: auto)
  --install-clis             Check/install @playwright/cli, agent-browser, dembrandt,
                             chrome-devtools-mcp and check ffmpeg, ffprobe, python3
  --force                    Overwrite existing scaffolded files and verify/
  --dry-run                  Print every planned action and exit 0 without modifying disk
                             (works even when --target is omitted)
  -h, --help                 Show this help message and exit
EOF
}

log_info() {
  printf '[info] %s\n' "$*"
}

log_warn() {
  printf '[warn] %s\n' "$*" >&2
}

log_err() {
  printf '[error] %s\n' "$*" >&2
}

log_action() {
  if [[ "$DRY_RUN" == true ]]; then
    printf '[dry-run] %s\n' "$*"
  else
    printf '[ok] %s\n' "$*"
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --force)
      FORCE=true
      shift
      ;;
    --install-clis)
      INSTALL_CLIS=true
      shift
      ;;
    --target)
      [[ $# -ge 2 ]] || { log_err "Missing value for --target"; exit 1; }
      TARGET_DIR="$2"
      shift 2
      ;;
    --target=*)
      TARGET_DIR="${1#*=}"
      [[ -n "$TARGET_DIR" ]] || { log_err "Empty value for --target"; exit 1; }
      shift
      ;;
    --mode)
      [[ $# -ge 2 ]] || { log_err "Missing value for --mode"; exit 1; }
      MODE="$2"
      shift 2
      ;;
    --mode=*)
      MODE="${1#*=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      log_err "Unknown option: $1"
      usage >&2
      exit 1
      ;;
  esac
done

case "$MODE" in
  auto|video|url-only) ;;
  *)
    log_err "Invalid --mode '$MODE'. Expected one of: auto, video, url-only"
    exit 1
    ;;
esac

if [[ -z "$TARGET_DIR" && "$INSTALL_CLIS" == false && "$DRY_RUN" == false ]]; then
  log_err "Specify --target <dir>, --install-clis, or --dry-run."
  usage >&2
  exit 1
fi

check_and_install_clis() {
  local npm_pkgs=("@playwright/cli" "agent-browser" "dembrandt" "chrome-devtools-mcp")
  local sys_tools=("ffmpeg" "ffprobe" "python3")
  local missing_sys=0

  log_info "Checking system tools: ${sys_tools[*]}"
  for tool in "${sys_tools[@]}"; do
    if command -v "$tool" >/dev/null 2>&1; then
      local tool_path
      tool_path="$(command -v "$tool")"
      log_action "System tool present: $tool ($tool_path)"
    else
      missing_sys=1
      if [[ "$DRY_RUN" == true ]]; then
        log_action "System tool missing: $tool (install e.g. via 'brew install $tool')"
      else
        log_warn "System tool missing: $tool (install e.g. via 'brew install $tool')"
      fi
    fi
  done

  log_info "Checking Node/npm CLI packages: ${npm_pkgs[*]}"
  if ! command -v npm >/dev/null 2>&1; then
    if [[ "$DRY_RUN" == true ]]; then
      log_action "npm not found on PATH; would require Node.js/npm to install: ${npm_pkgs[*]}"
      return 0
    else
      log_err "npm is required for --install-clis but was not found on PATH."
      exit 1
    fi
  fi

  local installed_globals
  installed_globals="$(npm list -g --depth=0 2>/dev/null || true)"

  for pkg in "${npm_pkgs[@]}"; do
    local bin_guess="${pkg##*/}"
    if printf '%s\n' "$installed_globals" | grep -qF "${pkg}@" || command -v "$bin_guess" >/dev/null 2>&1; then
      log_action "NPM CLI already available: $pkg"
    else
      if [[ "$DRY_RUN" == true ]]; then
        log_action "Would install global npm package: npm install -g $pkg"
      else
        log_info "Installing $pkg globally..."
        npm install -g "$pkg"
        log_action "Installed global npm package: $pkg"
      fi
    fi
  done

  if [[ "$missing_sys" -ne 0 && "$DRY_RUN" == false ]]; then
    log_warn "One or more recommended system tools (ffmpeg, ffprobe, python3) are missing."
  fi
}

write_scaffold_file() {
  local dest="$1"
  local content="$2"

  if [[ -e "$dest" && "$FORCE" == false ]]; then
    if [[ "$DRY_RUN" == true ]]; then
      log_action "Would skip existing file (pass --force to overwrite): $dest"
    else
      log_info "[skip] Existing file preserved (use --force to overwrite): $dest"
    fi
    return 0
  fi

  if [[ "$DRY_RUN" == true ]]; then
    if [[ -e "$dest" ]]; then
      log_action "Would overwrite file (--force): $dest"
    else
      log_action "Would create file: $dest"
    fi
    return 0
  fi

  mkdir -p "$(dirname "$dest")"
  printf '%s\n' "$content" > "$dest"
  log_action "Wrote $dest"
}

copy_physical_file() {
  local src="$1"
  local dest="$2"

  if [[ ! -f "$src" ]]; then
    return 1
  fi

  if [[ -e "$dest" && "$FORCE" == false ]]; then
    if [[ "$DRY_RUN" == true ]]; then
      log_action "Would skip existing file (pass --force to overwrite): $dest"
    else
      log_info "[skip] Existing file preserved (use --force to overwrite): $dest"
    fi
    return 0
  fi

  if [[ "$DRY_RUN" == true ]]; then
    log_action "Would copy physical file: $src -> $dest"
    return 0
  fi

  mkdir -p "$(dirname "$dest")"
  cp -L "$src" "$dest"
  log_action "Copied $src -> $dest"
}

copy_verify_dir() {
  local src_verify="${KIT_ROOT}/verify"
  local dest_verify="${1}/verify"

  if [[ ! -d "$src_verify" ]]; then
    log_warn "Kit verify/ directory not found at $src_verify; skipping verify/ copy."
    return 0
  fi

  if [[ -e "$dest_verify" && "$FORCE" == false ]]; then
    if [[ "$DRY_RUN" == true ]]; then
      log_action "Would skip existing directory (pass --force to overwrite): $dest_verify"
    else
      log_info "[skip] Existing directory preserved (use --force to overwrite): $dest_verify"
    fi
    return 0
  fi

  if [[ "$DRY_RUN" == true ]]; then
    log_action "Would physically copy (cp -RL, zero symlinks): $src_verify -> $dest_verify"
    return 0
  fi

  if [[ -e "$dest_verify" && "$FORCE" == true ]]; then
    rm -rf "$dest_verify"
  fi

  cp -RL "$src_verify" "$dest_verify"
  find "$dest_verify" \( -name '.git' -o -name '.DS_Store' \) -exec rm -rf {} + 2>/dev/null || true
  log_action "Physically copied $src_verify -> $dest_verify (zero symlinks)"
}

scaffold_target() {
  local raw_target="$1"
  local resolved_target

  if [[ "$DRY_RUN" == true ]]; then
    if [[ -z "$raw_target" ]]; then
      resolved_target="<target-dir>"
    elif [[ -d "$raw_target" ]]; then
      resolved_target="$(cd "$raw_target" && pwd -P)"
    else
      resolved_target="$raw_target"
    fi
  else
    mkdir -p "$raw_target"
    resolved_target="$(cd "$raw_target" && pwd -P)"
  fi

  log_info "Kit location: $KIT_ROOT"
  log_info "Target directory: $resolved_target (mode: $MODE)"

  if [[ "$DRY_RUN" == true ]]; then
    log_action "Would ensure directories: $resolved_target/.clone_cache $resolved_target/src/blueprint $resolved_target/src/skins $resolved_target/src/content"
  else
    mkdir -p \
      "${resolved_target}/.clone_cache" \
      "${resolved_target}/src/blueprint" \
      "${resolved_target}/src/skins" \
      "${resolved_target}/src/content"
    log_action "Ensured directories under $resolved_target"
  fi

  copy_verify_dir "$resolved_target"

  local timestamp
  timestamp="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

  local config_json
  config_json="$(cat <<EOF
{
  "schemaVersion": 1,
  "mode": "${MODE}",
  "kitRoot": "${KIT_ROOT}",
  "bootstrappedAt": "${timestamp}",
  "paths": {
    "motionBlueprint": "src/blueprint/motion.ts",
    "auditSkin": "src/skins/audit.css",
    "brandSkin": "src/skins/brand.css",
    "auditContent": "src/content/audit.json",
    "brandContent": "src/content/brand.json",
    "verifyDir": "verify"
  }
}
EOF
)"

  local motion_ts
  motion_ts="$(cat <<'EOF'
export type MotionTrigger =
  | 'mount'
  | 'whileInView'
  | 'scrollLinked'
  | 'hover'
  | 'click'
  | 'continuous';

export interface MotionStep {
  id: string;
  section: string;
  trigger: MotionTrigger;
  durationMs: number;
  delayMs?: number;
  easing: [number, number, number, number] | string;
  initial?: Record<string, string | number>;
  animate?: Record<string, string | number>;
  reducedMotionFallback?: Record<string, string | number>;
  notes?: string;
}

export interface MotionBlueprint {
  sourceMode: 'auto' | 'video' | 'url-only';
  reducedMotionPolicy: 'respect-system';
  steps: MotionStep[];
}

export const motionBlueprint: MotionBlueprint = {
  sourceMode: '${MODE}',
  reducedMotionPolicy: 'respect-system',
  steps: [],
};
EOF
)"

  local audit_css
  audit_css="$(cat <<'EOF'
/* Source-extracted visual audit tokens (populated during Phase 1 extraction). */
:root {
  --bg-canvas: #ffffff;
  --surface-primary: #f8fafc;
  --text-primary: #0f172a;
  --text-muted: #475569;
  --accent-primary: #2563eb;
  --border-subtle: #e2e8f0;
  --font-display: system-ui, -apple-system, sans-serif;
  --font-body: system-ui, -apple-system, sans-serif;
  --radius-card: 12px;
}
EOF
)"

  local brand_css
  brand_css="$(cat <<'EOF'
/* Target brand skin tokens (re-authored from audit.css without upstream brand leakage). */
:root {
  --bg-canvas: #ffffff;
  --surface-primary: #f8fafc;
  --text-primary: #0f172a;
  --text-muted: #475569;
  --accent-primary: #2563eb;
  --border-subtle: #e2e8f0;
  --font-display: system-ui, -apple-system, sans-serif;
  --font-body: system-ui, -apple-system, sans-serif;
  --radius-card: 12px;
}
EOF
)"

  local audit_json
  audit_json="$(cat <<EOF
{
  "schemaVersion": 1,
  "kind": "audit",
  "source": {
    "url": null,
    "mode": "${MODE}",
    "platform": "unknown"
  },
  "sections": []
}
EOF
)"

  local brand_json
  brand_json="$(cat <<'EOF'
{
  "schemaVersion": 1,
  "kind": "brand",
  "brandName": "",
  "sections": []
}
EOF
)"

  write_scaffold_file "${resolved_target}/.clone_cache/config.json" "$config_json"
  write_scaffold_file "${resolved_target}/src/blueprint/motion.ts" "$motion_ts"
  write_scaffold_file "${resolved_target}/src/skins/audit.css" "$audit_css"
  write_scaffold_file "${resolved_target}/src/skins/brand.css" "$brand_css"
  write_scaffold_file "${resolved_target}/src/content/audit.json" "$audit_json"
  write_scaffold_file "${resolved_target}/src/content/brand.json" "$brand_json"

  local doc_copied=false
  for doc_file in AGENTS.md CLAUDE.md; do
    if [[ -f "${KIT_ROOT}/${doc_file}" ]]; then
      copy_physical_file "${KIT_ROOT}/${doc_file}" "${resolved_target}/${doc_file}"
      doc_copied=true
    fi
  done

  if [[ "$doc_copied" == false ]]; then
    log_info "Kit AGENTS.md / CLAUDE.md not present yet at ${KIT_ROOT}; reference ${KIT_ROOT} directly if added later."
  fi
}

if [[ "$INSTALL_CLIS" == true ]]; then
  check_and_install_clis
fi

if [[ -n "$TARGET_DIR" || "$DRY_RUN" == true ]]; then
  if [[ -n "$TARGET_DIR" || "$INSTALL_CLIS" == false ]]; then
    scaffold_target "$TARGET_DIR"
  fi
fi

log_info "Done."
