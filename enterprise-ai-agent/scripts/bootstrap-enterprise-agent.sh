#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
OVERLAYS_ROOT="$KIT_ROOT/overlays"

TARGET=""
OVERLAYS_RAW=""
OVERLAYS_PROVIDED=false

usage() {
  cat <<'EOF'
Usage:
  bootstrap-enterprise-agent.sh --target <dir> --overlays <comma-separated-list>

Options:
  --target <dir>        Destination project directory (required in non-interactive mode)
  --overlays <list>     Comma-separated overlay names from overlays/ (or "none" for core only)
  -h, --help            Show this help message

Available overlays:
  compliance-governance
  durable-orchestration
  identity-mcp-gateway
  k8s-gitops-sre
  permission-aware-rag
  sandbox-isolation

Examples:
  ./scripts/bootstrap-enterprise-agent.sh --target ../my-enterprise-agent --overlays durable-orchestration,identity-mcp-gateway,sandbox-isolation
  ./scripts/bootstrap-enterprise-agent.sh --target ../my-enterprise-agent --overlays none
EOF
}

discover_overlays() {
  local dir
  for dir in "$OVERLAYS_ROOT"/*/; do
    [[ -d "$dir" ]] || continue
    basename "${dir%/}"
  done | sort
}

trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

validate_overlay() {
  local name="$1"
  if [[ -z "$name" || "$name" == *"/"* || "$name" == *".."* ]]; then
    return 1
  fi
  [[ -d "$OVERLAYS_ROOT/$name" ]]
}

copy_tree_deref() {
  local src="$1"
  local dst="$2"
  mkdir -p "$dst"
  cp -RL "$src/." "$dst/"
}

emit_overlay_env() {
  local ov="$1"
  case "$ov" in
    durable-orchestration)
      cat <<'EOF'

# --- Overlay: durable-orchestration ---
ORCHESTRATION_ENGINE=temporal
TEMPORAL_ADDRESS=temporal.platform.svc.cluster.local:7233
TEMPORAL_NAMESPACE=enterprise-agents-prod
TEMPORAL_TASK_QUEUE=agent-workflows
TEMPORAL_TLS_CERT_PATH=/var/run/spire/svid.pem
TEMPORAL_TLS_KEY_PATH=/var/run/spire/svid.key
LANGGRAPH_CHECKPOINT_POSTGRES_URI=
HITL_APPROVAL_SIGNING_JWKS_URL=
HITL_APPROVAL_DEFAULT_TTL_SECONDS=14400
HITL_REQUIRE_DUAL_APPROVAL_USD=10000
EOF
      ;;
    identity-mcp-gateway)
      cat <<'EOF'

# --- Overlay: identity-mcp-gateway ---
MCP_GATEWAY_URL=https://mcp-gateway.internal.svc.cluster.local:8443
MCP_PROTOCOL_VERSION=2026-07-28
MCP_REGISTRY_MIRROR_URL=https://mcp-registry.internal/v1
SPIFFE_ENDPOINT_SOCKET=unix:///run/spire/sockets/agent.sock
RFC8693_TOKEN_EXCHANGE_URL=https://idp.corp.example/oauth2/v1/token
OPENFGA_API_URL=https://openfga.platform.svc.cluster.local:8080
OPENFGA_STORE_ID=
MCP_MAX_ACTIVE_TOOLS=25
EOF
      ;;
    permission-aware-rag)
      cat <<'EOF'

# --- Overlay: permission-aware-rag ---
RAG_TIER=1
RAG_POSTGRES_URI=postgresql://rag_reader@postgres.internal:5432/enterprise_rag
RAG_EMBEDDING_MODEL_VERSION=bge-m3@1.0
RAG_PARSER_VERSION=docling@2.14.0
RAG_ACTIVE_COLLECTION_ALIAS=kb_chunks_active
SPICEDB_GRPC_ENDPOINT=spicedb.platform.svc.cluster.local:50051
ACL_CHECK_TIMEOUT_MS=150
NLI_GATE_ENDPOINT=http://nli-verifier.inference.svc.cluster.local:8000/verify
NLI_ENTAILMENT_THRESHOLD=0.80
EOF
      ;;
    sandbox-isolation)
      cat <<'EOF'

# --- Overlay: sandbox-isolation ---
SANDBOX_RUNTIME_CLASS=gvisor
SANDBOX_NAMESPACE=agent-sandboxes
SANDBOX_ROUTER_URL=http://sandbox-router.agent-sandboxes.svc.cluster.local:8080
SANDBOX_EGRESS_PROXY_URL=http://agent-egress-proxy.agent-platform.svc.cluster.local:3128
SANDBOX_WARM_POOL_SIZE=5
SANDBOX_MAX_EXEC_SECONDS=120
BROWSER_SANDBOX_USER=pwuser
BROWSER_DISABLE_SITE_ISOLATION=false
EOF
      ;;
    compliance-governance)
      cat <<'EOF'

# --- Overlay: compliance-governance ---
GUARDRAILS_AGT_ENABLED=true
NEMO_GUARDRAILS_CONFIG_PATH=/etc/agent-config/rails
PROMPTGUARD_ENDPOINT=http://promptguard2.inference.svc.cluster.local:8080/classify
LLAMAFIREWALL_ALIGNMENT_CHECK=true
PRESIDIO_DLP_ENDPOINT=http://presidio-analyzer.platform.svc.cluster.local:5001
WORM_AUDIT_BUCKET_URI=s3://enterprise-worm-audit-prod
KMS_AUDIT_KEY_ARN=
GDPR_TOMBSTONE_HMAC_KEY_REF=vault:secret/data/compliance/gdpr-hmac
EU_AI_ACT_DISCLOSURE_BANNER=true
HIPAA_MODE=false
EOF
      ;;
    k8s-gitops-sre)
      cat <<'EOF'

# --- Overlay: k8s-gitops-sre ---
ARGOCD_SERVER=argocd.platform.internal
ARGOCD_APP_NAME=enterprise-agent-prod
KEDA_MIN_REPLICAS=2
KEDA_MAX_REPLICAS=20
VLLM_ENDPOINT=https://vllm.inference.svc.cluster.local:8000
VLLM_CACHE_SALT_HMAC_SECRET_REF=vault:secret/data/inference/cache-salt
KMS_ENVELOPE_KEY_ARN=
TMPFS_KEY_MOUNT_DIR=/dev/shm/tenant-keys
BACKSTAGE_CATALOG_URL=https://backstage.internal/api/catalog
AGENT_KILL_SWITCH_ENDPOINT=https://killswitch.platform.internal/v1/halt
AGENT_DOLLAR_PER_MIN_CEILING=5.00
EOF
      ;;
  esac
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      if [[ $# -lt 2 ]]; then
        echo "Error: --target requires a directory argument." >&2
        usage >&2
        exit 2
      fi
      TARGET="$2"
      shift 2
      ;;
    --overlays)
      if [[ $# -lt 2 ]]; then
        echo "Error: --overlays requires an argument (comma-separated list or 'none')." >&2
        usage >&2
        exit 2
      fi
      OVERLAYS_RAW="$2"
      OVERLAYS_PROVIDED=true
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'" >&2
      usage >&2
      exit 2
      ;;
  esac
done

AVAILABLE_OVERLAYS=()
while IFS= read -r ov_line; do
  [[ -n "$ov_line" ]] && AVAILABLE_OVERLAYS+=("$ov_line")
done < <(discover_overlays)

if [[ -z "$TARGET" || "$OVERLAYS_PROVIDED" == false ]]; then
  if [[ ! -t 0 ]]; then
    echo "Error: Missing required --target and/or --overlays in non-interactive mode." >&2
    usage >&2
    exit 2
  fi

  if [[ -z "$TARGET" ]]; then
    read -r -p "Target directory for Enterprise AI Agent: " TARGET
    TARGET="$(trim "$TARGET")"
    if [[ -z "$TARGET" ]]; then
      echo "Error: Target directory cannot be empty." >&2
      exit 2
    fi
  fi

  if [[ "$OVERLAYS_PROVIDED" == false ]]; then
    echo "Available overlays:"
    idx=1
    for ov in "${AVAILABLE_OVERLAYS[@]}"; do
      echo "  $idx) $ov"
      idx=$((idx + 1))
    done
    read -r -p "Select overlays (comma-separated names or numbers, or 'none'): " OVERLAYS_RAW
    OVERLAYS_PROVIDED=true
  fi
fi

# Parse and validate overlays
SELECTED_OVERLAYS=()
OVERLAYS_TRIMMED="$(trim "$OVERLAYS_RAW")"
if [[ -n "$OVERLAYS_TRIMMED" && "$OVERLAYS_TRIMMED" != "none" ]]; then
  IFS=',' read -ra RAW_ITEMS <<< "$OVERLAYS_TRIMMED"
  for item in "${RAW_ITEMS[@]}"; do
    item="$(trim "$item")"
    [[ -z "$item" ]] && continue

    if [[ "$item" =~ ^[0-9]+$ ]]; then
      num_idx=$((item - 1))
      if (( num_idx < 0 || num_idx >= ${#AVAILABLE_OVERLAYS[@]} )); then
        echo "Error: Overlay number '$item' is out of range (1..${#AVAILABLE_OVERLAYS[@]})." >&2
        exit 2
      fi
      item="${AVAILABLE_OVERLAYS[$num_idx]}"
    fi

    if ! validate_overlay "$item"; then
      echo "Error: Unknown or invalid overlay '$item'." >&2
      echo "Valid overlays: ${AVAILABLE_OVERLAYS[*]}" >&2
      exit 2
    fi

    already_added=false
    for existing in ${SELECTED_OVERLAYS[@]+"${SELECTED_OVERLAYS[@]}"}; do
      if [[ "$existing" == "$item" ]]; then
        already_added=true
        break
      fi
    done
    if [[ "$already_added" == false ]]; then
      SELECTED_OVERLAYS+=("$item")
    fi
  done
fi

# Verify kit source integrity
if [[ ! -f "$KIT_ROOT/AGENTS.md" || ! -f "$KIT_ROOT/CLAUDE.md" || ! -d "$KIT_ROOT/core" ]]; then
  echo "Error: Kit source missing AGENTS.md, CLAUDE.md, or core/ in '$KIT_ROOT'." >&2
  exit 1
fi

mkdir -p "$TARGET"

# Physical copies using cp -RL (zero symlinks)
cp -RL "$KIT_ROOT/AGENTS.md" "$TARGET/AGENTS.md"
cp -RL "$KIT_ROOT/CLAUDE.md" "$TARGET/CLAUDE.md"
copy_tree_deref "$KIT_ROOT/core" "$TARGET/core"

for ov in ${SELECTED_OVERLAYS[@]+"${SELECTED_OVERLAYS[@]}"}; do
  copy_tree_deref "$OVERLAYS_ROOT/$ov" "$TARGET/overlays/$ov"
done

# Strip macOS Finder metadata and any accidental .git directories
find "$TARGET" -name '.DS_Store' -delete 2>/dev/null || true
find "$TARGET" -name '.git' -type d -prune -exec rm -rf {} + 2>/dev/null || true

# Generate tailored starter .env.example (placeholder variable names only)
ENV_FILE="$TARGET/.env.example"
cat > "$ENV_FILE" <<'EOF'
# =============================================================================
# Enterprise AI Agent Environment Configuration
# Generated by scripts/bootstrap-enterprise-agent.sh
# NEVER commit populated secrets. Inject via Vault/KMS/ExternalSecrets/EgressProxy.
# =============================================================================

# --- Core: Inference Gateway, Telemetry & Kill Switch ---
ENTERPRISE_ENV=production
TENANT_ISOLATION_MODE=strict
LLM_GATEWAY_BASE_URL=https://llm-gateway.internal.svc.cluster.local:8443
LLM_GATEWAY_API_KEY=
OTEL_EXPORTER_OTLP_ENDPOINT=https://otel-collector.platform.svc.cluster.local:4317
AGENT_KILL_SWITCH_ENABLED=true
MAX_RUN_USD=2.50
DAILY_TENANT_SPEND_CAP_USD=250.00
POSTGRES_URI=postgresql://agent_app@postgres.internal:5432/enterprise_agent
REDIS_URL=rediss://redis.platform.svc.cluster.local:6379
EOF

for ov in ${SELECTED_OVERLAYS[@]+"${SELECTED_OVERLAYS[@]}"}; do
  emit_overlay_env "$ov" >> "$ENV_FILE"
done

# Verify zero symlinks in target
SYMLINK_COUNT="$(find "$TARGET" -type l | wc -l | tr -d ' ')"
if [[ "$SYMLINK_COUNT" -ne 0 ]]; then
  echo "Error: Symlinks detected in '$TARGET' ($SYMLINK_COUNT):" >&2
  find "$TARGET" -type l >&2
  exit 1
fi

TOTAL_FILES="$(find "$TARGET" -type f | wc -l | tr -d ' ')"
SKILL_COUNT="$(find "$TARGET" -name 'SKILL.md' | wc -l | tr -d ' ')"

echo "=== Enterprise AI Agent Bootstrapped ==="
echo "Target           : $TARGET"
echo "Selected overlays: ${SELECTED_OVERLAYS[*]:-none}"
echo "Total files      : $TOTAL_FILES"
echo "Skills copied    : $SKILL_COUNT"
echo "Symlinks         : $SYMLINK_COUNT"
echo "Env template     : $ENV_FILE"
echo ""
echo "Next steps:"
echo "  1. cp $ENV_FILE $TARGET/.env (or wire ExternalSecrets / Vault CSI)"
echo "  2. Review $TARGET/AGENTS.md, $TARGET/CLAUDE.md, and installed overlays/*/OVERLAY.md"
echo "  3. Complete overlays/compliance-governance/compliance-checklist.md & CI tests before enabling prod traffic"
