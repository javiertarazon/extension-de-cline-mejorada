#!/usr/bin/env bash
set -euo pipefail

# Publish GitHub release for this repository.
# Supports either:
# 1) gh CLI authenticated session, or
# 2) GITHUB_TOKEN environment variable + curl API call.

TAG="${1:-v1.0.0}"
TITLE="${2:-v1.0.0 - Cline Mejorada}"
NOTES_FILE="${3:-RELEASE_NOTES_v1.0.0.md}"

ASSET_1="cline-portable-backup/backups/cline_backup_20260715_210249.tar.gz"
ASSET_2="cline-portable-backup/backups/cline_backup_20260715_210334.tar.gz"
ASSET_3="SHA256SUMS.txt"

for f in "$ASSET_1" "$ASSET_2" "$ASSET_3" "$NOTES_FILE"; do
  if [[ ! -f "$f" ]]; then
    echo "[ERROR] Missing file: $f"
    exit 1
  fi
done

REMOTE_URL="$(git remote get-url origin)"
if [[ "$REMOTE_URL" =~ github.com[:/](.+)/(.+)\.git ]]; then
  OWNER="${BASH_REMATCH[1]}"
  REPO="${BASH_REMATCH[2]}"
else
  echo "[ERROR] Cannot parse GitHub owner/repo from remote: $REMOTE_URL"
  exit 1
fi

if command -v gh >/dev/null 2>&1; then
  gh release create "$TAG" "$ASSET_1" "$ASSET_2" "$ASSET_3" \
    --title "$TITLE" --notes-file "$NOTES_FILE"
  echo "[OK] Release published with gh CLI"
  exit 0
fi

if [[ -z "${GITHUB_TOKEN:-}" ]]; then
  echo "[ERROR] gh CLI not found and GITHUB_TOKEN is not set"
  echo "Set GITHUB_TOKEN and rerun, or install gh CLI"
  exit 1
fi

API="https://api.github.com/repos/$OWNER/$REPO/releases"
RESP="$(curl -sS -X POST "$API" \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  -d "$(jq -n --arg tag "$TAG" --arg name "$TITLE" --arg body "$(cat "$NOTES_FILE")" '{tag_name:$tag,name:$name,body:$body,draft:false,prerelease:false}')")"

UPLOAD_URL="$(echo "$RESP" | jq -r '.upload_url // empty' | sed 's/{?name,label}//')"
if [[ -z "$UPLOAD_URL" ]]; then
  echo "[ERROR] Failed to create release"
  echo "$RESP"
  exit 1
fi

upload_asset() {
  local file="$1"
  local name
  name="$(basename "$file")"
  curl -sS -X POST "$UPLOAD_URL?name=$name" \
    -H "Accept: application/vnd.github+json" \
    -H "Authorization: Bearer $GITHUB_TOKEN" \
    -H "Content-Type: application/octet-stream" \
    --data-binary "@$file" >/dev/null
  echo "[OK] Uploaded $name"
}

upload_asset "$ASSET_1"
upload_asset "$ASSET_2"
upload_asset "$ASSET_3"

echo "[OK] Release published with GitHub API"
