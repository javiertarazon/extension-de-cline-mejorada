#!/usr/bin/env bash
set -euo pipefail

# Cline portable backup for Linux
# Captures global rules, global state, MCP settings and project-level Cline rules.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$ROOT_DIR/backups"
STAMP="$(date +%Y%m%d_%H%M%S)"
WORK_DIR="$BACKUP_DIR/cline_backup_$STAMP"
ARCHIVE="$BACKUP_DIR/cline_backup_$STAMP.tar.gz"

WITH_EXTENSION="false"
if [[ "${1:-}" == "--with-extension" ]]; then
  WITH_EXTENSION="true"
fi

# Source paths
CLINE_GLOBAL_STATE="$HOME/.cline/data/globalState.json"
CLINE_RULES_DIR="$HOME/Documentos/Cline/Rules"
CLINE_WORKFLOWS_DIR="$HOME/Documentos/Cline/Workflows"
CLINE_HOOKS_DIR="$HOME/Documentos/Cline/Hooks"
CLINE_MCP_DIR="$HOME/Documentos/Cline/MCP"
VSCODE_CLINE_MCP_SETTINGS="$HOME/.var/app/com.visualstudio.code/config/Code/User/globalStorage/saoudrizwan.claude-dev/settings/cline_mcp_settings.json"
VSCODE_CLINE_EXT_DIR="$HOME/.var/app/com.visualstudio.code/data/vscode/extensions/saoudrizwan.claude-dev-4.0.8"

PROJECT_ROOT="$(cd "$ROOT_DIR/../.." && pwd)"
PROJECT_CLINERULES="$PROJECT_ROOT/.clinerules"
PROJECT_COPILOT_INSTRUCTIONS="$PROJECT_ROOT/.github/copilot-instructions.md"
PROJECT_SKILLS_INSTALLER="$PROJECT_ROOT/cip-lite/scripts/install_agent_skill_sources.sh"

mkdir -p "$WORK_DIR"
mkdir -p "$WORK_DIR/home_cline"
mkdir -p "$WORK_DIR/vscode_global_storage"
mkdir -p "$WORK_DIR/project"

copy_if_exists() {
  local src="$1"
  local dst="$2"
  if [[ -e "$src" ]]; then
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
  else
    echo "[WARN] Missing: $src"
  fi
}

copy_if_exists "$CLINE_GLOBAL_STATE" "$WORK_DIR/home_cline/globalState.json"
copy_if_exists "$CLINE_RULES_DIR" "$WORK_DIR/home_cline/Rules"
copy_if_exists "$CLINE_WORKFLOWS_DIR" "$WORK_DIR/home_cline/Workflows"
copy_if_exists "$CLINE_HOOKS_DIR" "$WORK_DIR/home_cline/Hooks"
copy_if_exists "$CLINE_MCP_DIR" "$WORK_DIR/home_cline/MCP"
copy_if_exists "$VSCODE_CLINE_MCP_SETTINGS" "$WORK_DIR/vscode_global_storage/cline_mcp_settings.json"

copy_if_exists "$PROJECT_CLINERULES" "$WORK_DIR/project/.clinerules"
copy_if_exists "$PROJECT_COPILOT_INSTRUCTIONS" "$WORK_DIR/project/.github/copilot-instructions.md"
copy_if_exists "$PROJECT_SKILLS_INSTALLER" "$WORK_DIR/project/cip-lite/scripts/install_agent_skill_sources.sh"

if [[ "$WITH_EXTENSION" == "true" ]]; then
  copy_if_exists "$VSCODE_CLINE_EXT_DIR" "$WORK_DIR/vscode_extension/saoudrizwan.claude-dev-4.0.8"
fi

cat > "$WORK_DIR/manifest.txt" <<EOF
Backup timestamp: $STAMP
Project root: $PROJECT_ROOT
With extension binary: $WITH_EXTENSION
Included files:
- ~/.cline/data/globalState.json
- ~/Documentos/Cline/{Rules,Workflows,Hooks,MCP}
- VS Code globalStorage cline_mcp_settings.json
- Project .clinerules
- Project .github/copilot-instructions.md
- Project cip-lite/scripts/install_agent_skill_sources.sh
EOF

tar -czf "$ARCHIVE" -C "$BACKUP_DIR" "$(basename "$WORK_DIR")"
rm -rf "$WORK_DIR"

echo "[OK] Backup generated: $ARCHIVE"
