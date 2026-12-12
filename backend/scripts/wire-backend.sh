#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGET=""
CLIENT=""
FORCE=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage:
  ./wire-backend.sh --target <path-to-project> --client <web|apple|android-app|windows|linux|chatbot|harness|all> [--force] [--dry-run]

Options:
  --target <dir>   Target project root directory (required)
  --client <type>  Client target: web | apple | android-app | windows | linux | chatbot | harness | all (required)
  --force          Overwrite existing rules, skills, or CI templates inside target
  --dry-run        Print planned operations without writing any files
  -h, --help       Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET="${2:-}"
      shift 2
      ;;
    --client)
      CLIENT="${2:-}"
      shift 2
      ;;
    --force)
      FORCE=true
      shift
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$TARGET" || -z "$CLIENT" ]]; then
  echo "Error: --target and --client are required." >&2
  usage >&2
  exit 1
fi

case "$CLIENT" in
  web|apple|android-app|windows|linux|chatbot|harness|all) ;;
  *)
    echo "Error: Invalid --client '$CLIENT'. Must be one of: web, apple, android-app, windows, linux, chatbot, harness, all." >&2
    exit 1
    ;;
esac

run_cmd() {
  if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] $*"
  else
    "$@"
  fi
}

copy_item() {
  local src="$1"
  local dst="$2"
  [[ -e "$src" ]] || { echo "Error: Missing kit asset: $src" >&2; exit 1; }
  if [[ -e "$dst" && "$FORCE" != true ]]; then
    echo "[KEEP] Existing path preserved (pass --force to overwrite): $dst"
    return
  fi
  if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] cp -R \"$src\" \"$dst\""
  else
    mkdir -p "$(dirname "$dst")"
    rm -rf "$dst"
    cp -R "$src" "$dst"
  fi
}

CORE_SKILLS=(
  writing-plans
  test-driven-development
  systematic-debugging
  verification-before-completion
  requesting-code-review
  postgres-best-practices
  supabase-postgres-best-practices
  postgres
  schema-exploration
  design-postgres-tables
  atlas
  saas-multi-tenant
  postgres-security-review
  plan-rls-audit
  supabase-rls-policies
  gdpr-compliant
  backup-and-disaster-recovery
  api-design
  api-security-review
  owasp-security
  security-and-hardening
  observability-and-instrumentation
  insecure-defaults
  otel-instrumentation
  otel-collector
  logging-observability
  docker-project-foundations
  docker-compose-patterns
  api-test-suite-builder
  k6-load-testing
)

CLIENT_EXTRA_SKILLS=()
CLIENT_SDK_ADVICE=""

case "$CLIENT" in
  web)
    CLIENT_EXTRA_SKILLS=(
      hono trpc-conventions trpc-openapi better-auth-best-practices organization-best-practices
      upstash upstash-ratelimit-js trigger-setup trigger-tasks inngest-events inngest-durable-functions
      webhook-handler-patterns stripe-webhooks better-upload arcjet workers-best-practices
    )
    CLIENT_SDK_ADVICE="web/ -> Generate typed API client from OpenAPI 3.1 with '@hey-api/openapi-ts' (never 'openapi-typescript') or 'oRPC' + TanStack Query."
    ;;
  apple)
    CLIENT_EXTRA_SKILLS=(
      better-upload file-uploads mux-docs litestream trigger-realtime inngest-realtime fastapi-best-practices
    )
    CLIENT_SDK_ADVICE="apple/ -> Generate Swift 6 client from OpenAPI 3.1 with 'apple/swift-openapi-generator' or ConnectRPC ('connect-swift')."
    ;;
  android-app)
    CLIENT_EXTRA_SKILLS=(
      better-upload file-uploads mux-docs litestream trigger-realtime inngest-realtime fastapi-best-practices
    )
    CLIENT_SDK_ADVICE="android-app/ -> Generate Kotlin Ktor/Retrofit client via OpenAPI Generator ('kotlin') or ConnectRPC ('connect-kotlin')."
    ;;
  windows|linux)
    CLIENT_EXTRA_SKILLS=(
      litestream dimah-s3 file-uploads dbos-python building-restate-services testcontainers-go
    )
    CLIENT_SDK_ADVICE="${CLIENT}/ -> Generate Rust ('progenitor'/openapi) client for Tauri/Rust, C# Kiota for .NET, or ConnectRPC client."
    ;;
  chatbot|harness)
    CLIENT_EXTRA_SKILLS=(
      postgres-hybrid-text-search paradedb-skill clickhouse-best-practices motherduck-explore
      motherduck-query motherduck-connect trigger-setup trigger-tasks inngest-steps
      inngest-durable-functions dbos-typescript dbos-python building-restate-services
      upstash-qstash-js upstash-workflow-js valkey redis-best-practices durable-objects
      sentry-fix-issues sharp-edges differential-review
    )
    CLIENT_SDK_ADVICE="${CLIENT}/ -> Wire shared PostgreSQL + RLS + pgvector/pgvectorscale + ParadeDB pg_search BM25 + Trigger.dev/Inngest/DBOS/Restate + OTel collector."
    ;;
  all)
    CLIENT_SDK_ADVICE="all clients -> Emit OpenAPI 3.1 + ConnectRPC Protobuf: @hey-api/openapi-ts (web), swift-openapi-generator (apple), Kotlin OpenAPI (android), progenitor/Kiota (desktop), shared PG RLS + ParadeDB + OTel (chatbot/harness)."
    ;;
esac

echo "=== Backend Engineering Kit Wiring ==="
echo "Kit Root : $KIT_ROOT"
echo "Target   : $TARGET"
echo "Client   : $CLIENT"
echo "Force    : $FORCE"
echo "Dry Run  : $DRY_RUN"
echo ""

run_cmd mkdir -p "$TARGET/.agents/rules" "$TARGET/.agents/skills" "$TARGET/.agents/ci" "$TARGET/.github/workflows"

# 1. Copy 4 always-on rules + mcp.template.json + AGENTS.md + PROJECT_BRAIN.md
for rule in \
  01-postgres-rls-and-migrations.md \
  02-api-security-and-banned-packages.md \
  03-multi-client-contract.md \
  04-observability-and-resilience.md; do
  copy_item "$KIT_ROOT/.agents/rules/$rule" "$TARGET/.agents/rules/$rule"
done

copy_item "$KIT_ROOT/.agents/mcp.template.json" "$TARGET/.agents/mcp.backend.template.json"
copy_item "$KIT_ROOT/AGENTS.md" "$TARGET/.agents/AGENTS.backend.md"
copy_item "$KIT_ROOT/PROJECT_BRAIN.backend.template.md" "$TARGET/PROJECT_BRAIN.md"

# 2. Copy CI templates
copy_item "$KIT_ROOT/ci/squawk.toml" "$TARGET/.agents/ci/squawk.toml"
copy_item "$KIT_ROOT/ci/Dockerfile.distroless.template" "$TARGET/.agents/ci/Dockerfile.distroless.template"
copy_item "$KIT_ROOT/ci/backend-security-and-db.yml" "$TARGET/.github/workflows/backend-security-and-db.yml"

# 3. Physically copy targeted skill folders (zero symlinks)
if [[ "$CLIENT" == "all" ]]; then
  for skill_dir in "$KIT_ROOT/.agents/skills"/*; do
    [[ -d "$skill_dir" ]] || continue
    copy_item "$skill_dir" "$TARGET/.agents/skills/$(basename "$skill_dir")"
  done
else
  for skill_name in "${CORE_SKILLS[@]}" "${CLIENT_EXTRA_SKILLS[@]}"; do
    copy_item "$KIT_ROOT/.agents/skills/$skill_name" "$TARGET/.agents/skills/$skill_name"
  done
fi

echo ""
echo "=== Next Client SDK Contract Step ==="
echo "$CLIENT_SDK_ADVICE"
echo "Done."
