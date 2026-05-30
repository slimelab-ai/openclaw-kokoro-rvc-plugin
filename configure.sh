#!/usr/bin/env bash
set -euo pipefail

PLUGIN_ID="kokoro-rvc"
CONFIG_PREFIX="plugins.entries.${PLUGIN_ID}.config"

if ! command -v openclaw >/dev/null 2>&1; then
  echo "Error: openclaw command not found in PATH"
  exit 1
fi

get_current() {
  local key="$1"
  openclaw config get "${CONFIG_PREFIX}.${key}" 2>/dev/null || echo ""
}

set_config() {
  local key="$1"
  local value="$2"
  if [[ -n "$value" ]]; then
    openclaw config set "${CONFIG_PREFIX}.${key}" "$value"
  fi
}

prompt_value() {
  local label="$1"
  local key="$2"
  local default="$3"
  local current value prompt_default
  current="$(get_current "$key")"
  prompt_default="${current:-$default}"
  read -rp "${label} [${prompt_default}]: " value
  echo "${value:-$prompt_default}"
}

echo "=== Kokoro-RVC Plugin Configuration ==="
echo ""

BASE_URL="$(prompt_value "Kokoro-RVC server URL" "baseUrl" "http://127.0.0.1:7862")"
VOICE="$(prompt_value "Default Kokoro voice" "defaultVoice" "am_eric")"
SPEED="$(prompt_value "Default speed" "defaultSpeed" "1.0")"
PITCH="$(prompt_value "Default RVC pitch shift" "defaultPitch" "0")"
INDEX_RATE="$(prompt_value "Default RVC index rate" "defaultIndexRate" "0.75")"
PROTECT="$(prompt_value "Default RVC protect" "defaultProtect" "0.33")"

openclaw config set "plugins.entries.${PLUGIN_ID}.enabled" true
set_config "baseUrl" "$BASE_URL"
set_config "defaultVoice" "$VOICE"
set_config "defaultSpeed" "$SPEED"
set_config "defaultPitch" "$PITCH"
set_config "defaultIndexRate" "$INDEX_RATE"
set_config "defaultProtect" "$PROTECT"

echo ""
echo "Configuration complete:"
echo "  Server URL: $BASE_URL"
echo "  Voice: $VOICE"
