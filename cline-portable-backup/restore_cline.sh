#!/usr/bin/env bash
set -euo pipefail

# Restore Cline portable backup on Linux
# Usage: ./restore_cline.sh /absolute/path/to/cline_backup_YYYYMMDD_HHMMSS.tar.gz

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 /absolute/path/to/cline_backup_YYYYMMDD_HHMMSS.tar.gz"
  exit 1
fi

ARCHIVE="$1"
if [[ ! -f "$ARCHIVE" ]]; then
  echo "[ERROR] Archive not found: $ARCHIVE"
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

tar -xzf "$ARCHIVE" -C "$TMP_DIR"
EXTRACT_ROOT="$(find "$TMP_DIR" -maxdepth 1 -type d -name 'cline_backup_*' | head -n 1)"

if [[ -z "$EXTRACT_ROOT" ]]; then
  echo "[ERROR] Invalid archive format"
  exit 1
fi

mkdir -p "$HOME/.cline/data"
mkdir -p "$HOME/Documentos/Cline"
mkdir -p "$HOME/.var/app/com.visualstudio.code/config/Code/User/globalStorage/saoudrizwan.claude-dev/settings"

copy_if_exists() {
  local src="$1"
  local dst="$2"
  if [[ -e "$src" ]]; then
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
  else
    echo "[WARN] Missing in archive: $src"
  fi
}

copy_if_exists "$EXTRACT_ROOT/home_cline/globalState.json" "$HOME/.cline/data/globalState.json"
copy_if_exists "$EXTRACT_ROOT/home_cline/Rules" "$HOME/Documentos/Cline/Rules"
copy_if_exists "$EXTRACT_ROOT/home_cline/Workflows" "$HOME/Documentos/Cline/Workflows"
copy_if_exists "$EXTRACT_ROOT/home_cline/Hooks" "$HOME/Documentos/Cline/Hooks"
copy_if_exists "$EXTRACT_ROOT/home_cline/MCP" "$HOME/Documentos/Cline/MCP"
copy_if_exists "$EXTRACT_ROOT/vscode_global_storage/cline_mcp_settings.json" "$HOME/.var/app/com.visualstudio.code/config/Code/User/globalStorage/saoudrizwan.claude-dev/settings/cline_mcp_settings.json"

if [[ -d "$EXTRACT_ROOT/vscode_extension/saoudrizwan.claude-dev-4.0.8" ]]; then
  mkdir -p "$HOME/.var/app/com.visualstudio.code/data/vscode/extensions"
  cp -a "$EXTRACT_ROOT/vscode_extension/saoudrizwan.claude-dev-4.0.8" "$HOME/.var/app/com.visualstudio.code/data/vscode/extensions/"
fi

echo "[OK] Restore completed"
echo "[NEXT] Restart VS Code/Cline to reload global rules and MCP settings"
