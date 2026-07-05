#!/usr/bin/env bash
# drive_share.sh <file> [subdir] — upload to Drive, print the share link on the last line
set -euo pipefail
REMOTE="${DRIVE_REMOTE:-gdrive}"; ROOT_DIR="${DRIVE_ROOT:-VideoStudio}"
FILE="${1:?usage: drive_share.sh <file> [subdir]}"; SUB="${2:-}"
[[ -f "$FILE" ]] || { echo "ERROR: file not found: $FILE" >&2; exit 1; }
DEST="${REMOTE}:${ROOT_DIR}${SUB:+/$SUB}"
rclone copy "$FILE" "$DEST" >&2
LINK=$(rclone link "$DEST/$(basename "$FILE")")
echo "$LINK"
