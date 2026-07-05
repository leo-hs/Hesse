#!/usr/bin/env bash
# drive_inbox.sh — sync Drive's VideoStudio/inbox -> local inbox/ and list contents
# From the phone: Drive app -> upload files to VideoStudio/inbox -> in the session say "check the inbox"
set -euo pipefail
REMOTE="${DRIVE_REMOTE:-gdrive}"; ROOT_DIR="${DRIVE_ROOT:-VideoStudio}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/inbox"
rclone copy "${REMOTE}:${ROOT_DIR}/inbox" "$DIR" >&2
echo "== local inbox contents =="
ls -lh "$DIR" | grep -v "^total\|.gitkeep" || echo "(empty)"
echo
echo "After sorting, clear the remote (optional): rclone delete ${REMOTE}:${ROOT_DIR}/inbox"
