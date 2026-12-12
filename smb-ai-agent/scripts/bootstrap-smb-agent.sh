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
  bootstrap-smb-agent.sh --target <dir> --overlays <comma-separated-list>

Options:
  --target <dir>        Destination project directory (required in non-interactive mode)
  --overlays <list>     Comma-separated overlay names from overlays/ (or "none" for core only)
  -h, --help            Show this help message

Examples:
  ./scripts/bootstrap-smb-agent.sh --target ../client-bot --overlays whatsapp-chatwoot,crm-booking-payments
  ./scripts/bootstrap-smb-agent.sh --target ../client-bot --overlays none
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
    whatsapp-chatwoot)
      cat <<'EOF'

# --- Overlay: whatsapp-chatwoot ---
WHATSAPP_CLOUD_API_TOKEN=
WHATSAPP_PHONE_NUMBER_ID=
WHATSAPP_WABA_ID=
WHATSAPP_APP_SECRET=
WHATSAPP_VERIFY_TOKEN=
META_APP_ID=
META_APP_SECRET=
CHATWOOT_BASE_URL=
CHATWOOT_API_TOKEN=
CHATWOOT_ACCOUNT_ID=
RESEND_API_KEY=
RESEND_WEBHOOK_SECRET=
SMS_A2P_CAMPAIGN_ID=
TRAI_DLT_PE_ID=
TRAI_DLT_TEMPLATE_ID=
EOF
      ;;
    voice-receptionist)
      cat <<'EOF'

# --- Overlay: voice-receptionist ---
VOICE_PROVIDER=retell
RETELL_API_KEY=
VAPI_API_KEY=
LIVEKIT_URL=
LIVEKIT_API_KEY=
LIVEKIT_API_SECRET=
SIP_TRUNK_PROVIDER=telnyx
PLIVO_AUTH_ID=
PLIVO_AUTH_TOKEN=
TELNYX_API_KEY=
WARM_TRANSFER_TARGET_NUMBER=
VOICEMAIL_FALLBACK_TIMEOUT_SEC=25
EOF
      ;;
    crm-booking-payments)
      cat <<'EOF'

# --- Overlay: crm-booking-payments ---
CALCOM_API_KEY=
CALCOM_EVENT_TYPE_ID=
CALCOM_WEBHOOK_SECRET=
STRIPE_SECRET_KEY=
STRIPE_WEBHOOK_SECRET=
RAZORPAY_KEY_ID=
RAZORPAY_KEY_SECRET=
RAZORPAY_WEBHOOK_SECRET=
CRM_PROVIDER=hubspot
CRM_API_KEY=
DEFAULT_PHONE_COUNTRY_CODE=US
GOOGLE_OAUTH_CLIENT_ID=
GOOGLE_OAUTH_CLIENT_SECRET=
QUICKBOOKS_CLIENT_ID=
QUICKBOOKS_CLIENT_SECRET=
QUICKBOOKS_DISABLE_WRITE=true
XERO_CLIENT_ID=
XERO_CLIENT_SECRET=
XERO_TENANT_ID=
EOF
      ;;
    zero-ops-rag)
      cat <<'EOF'

# --- Overlay: zero-ops-rag ---
RAG_TIER=2
SUPABASE_URL=
SUPABASE_SERVICE_ROLE_KEY=
TURSO_DATABASE_URL=
TURSO_AUTH_TOKEN=
FIRECRAWL_API_KEY=
GOOGLE_DRIVE_WATCH_CHANNEL_URL=
NOTION_WEBHOOK_SECRET=
SHOPIFY_STORE_DOMAIN=
SHOPIFY_WEBHOOK_SECRET=
EOF
      ;;
    agency-multi-client)
      cat <<'EOF'

# --- Overlay: agency-multi-client ---
COOLIFY_API_URL=
COOLIFY_API_TOKEN=
UPTIME_KUMA_PUSH_URL=
BACKUP_S3_BUCKET=
BACKUP_S3_ENDPOINT=
BACKUP_S3_ACCESS_KEY_ID=
BACKUP_S3_SECRET_ACCESS_KEY=
BIFROST_BASE_URL=
OWNER_DIGEST_CHANNEL=whatsapp
OWNER_DIGEST_TARGET=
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
    read -r -p "Target directory for SMB agent: " TARGET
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

    # Support numeric selection in interactive mode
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
if [[ ! -f "$KIT_ROOT/AGENTS.md" || ! -d "$KIT_ROOT/core" ]]; then
  echo "Error: Kit source missing AGENTS.md or core/ in '$KIT_ROOT'." >&2
  exit 1
fi

mkdir -p "$TARGET"

# Physical copies using cp -RL (zero symlinks)
cp -RL "$KIT_ROOT/AGENTS.md" "$TARGET/AGENTS.md"
copy_tree_deref "$KIT_ROOT/core" "$TARGET/core"

for ov in ${SELECTED_OVERLAYS[@]+"${SELECTED_OVERLAYS[@]}"}; do
  copy_tree_deref "$OVERLAYS_ROOT/$ov" "$TARGET/overlays/$ov"
done

# Strip macOS Finder metadata if copied
find "$TARGET" -name '.DS_Store' -delete 2>/dev/null || true

# Generate tailored starter .env.example
ENV_FILE="$TARGET/.env.example"
cat > "$ENV_FILE" <<'EOF'
# =============================================================================
# SMB AI Agent Environment Configuration
# Generated by scripts/bootstrap-smb-agent.sh
# =============================================================================

# --- Core: LLM Gateway, Spend Caps & Kill Switch ---
OPENROUTER_API_KEY=
CLOUDFLARE_AI_GATEWAY_URL=
AGENT_ENABLED=true
MAX_RUN_USD=0.15
DAILY_SPEND_CAP_USD=2.00
REDIS_URL=redis://localhost:6379
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/smb_agent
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

echo "=== SMB AI Agent Bootstrapped ==="
echo "Target           : $TARGET"
echo "Selected overlays: ${SELECTED_OVERLAYS[*]:-none}"
echo "Total files      : $TOTAL_FILES"
echo "Skills copied    : $SKILL_COUNT"
echo "Symlinks         : $SYMLINK_COUNT"
echo "Env template     : $ENV_FILE"
echo ""
echo "Next steps:"
echo "  1. cp $ENV_FILE $TARGET/.env and populate credentials"
echo "  2. Review $TARGET/AGENTS.md and installed overlays/*/OVERLAY.md"
echo "  3. Run Promptfoo CI evals (core/templates/promptfooconfig.yaml) before enabling traffic"
