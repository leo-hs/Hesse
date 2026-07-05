#!/usr/bin/env bash
# setup.sh — dependency check + auth guidance (safe to run repeatedly)
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REMOTE="${DRIVE_REMOTE:-gdrive}"; DRIVE_ROOT="${DRIVE_ROOT:-VideoStudio}"
ok(){ echo "  [OK]  $*"; }; warn(){ echo "  [!!]  $*"; }; FAIL=0

echo "== Video Studio setup check =="

# 1) Claude Code (push notifications require v2.1.110+)
if command -v claude >/dev/null 2>&1; then
  V=$(claude --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
  ok "claude $V"
  MIN="2.1.110"
  if [[ -n "$V" && "$(printf '%s\n%s\n' "$MIN" "$V" | sort -V | head -1)" != "$MIN" ]]; then
    warn "push notifications need v$MIN+ -> run: claude update"; fi
else warn "claude not found -> install from https://code.claude.com"; FAIL=1; fi

# 2) tmux (process survival — session keeps running when the terminal closes)
command -v tmux >/dev/null 2>&1 && ok "tmux" || { warn "tmux not found -> mac: brew install tmux / linux: apt install tmux"; FAIL=1; }

# 2b) jq (hf_generate.sh parses CLI JSON responses with it)
command -v jq >/dev/null 2>&1 && ok "jq" || { warn "jq not found -> mac: brew install jq / linux: apt install jq"; FAIL=1; }

# 3) Higgsfield CLI
if command -v higgsfield >/dev/null 2>&1; then
  ok "higgsfield CLI"
  echo "      auth: higgsfield auth login  (browser login, once)"
else
  warn "higgsfield CLI not found -> see https://higgsfield.ai/cli for install (the install command may change; follow the official guide)"
  FAIL=1
fi

# 4) rclone + gdrive remote (Drive uploads / inbox)
if command -v rclone >/dev/null 2>&1; then
  ok "rclone"
  if rclone listremotes 2>/dev/null | grep -q "^${REMOTE}:$"; then
    ok "rclone remote '${REMOTE}:' connected"
    rclone mkdir "${REMOTE}:${DRIVE_ROOT}/inbox" 2>/dev/null && ok "Drive folder ready: ${DRIVE_ROOT}/inbox" || warn "could not verify Drive folder creation"
  else
    warn "remote '${REMOTE}' not found -> run: rclone config"
    echo "      n (new remote) -> name: ${REMOTE} -> type: drive -> accept defaults (Enter) -> browser auth"
    FAIL=1
  fi
else warn "rclone not found -> mac: brew install rclone / linux: apt install rclone"; FAIL=1; fi

# 5) ffmpeg (optional — rough cut feature only)
command -v ffmpeg >/dev/null 2>&1 && ok "ffmpeg (rough cut available)" || warn "ffmpeg not found — only the rough cut feature is limited (mac: brew install ffmpeg)"

# 6) Calibration status
[[ -f "$ROOT/config/hf_calibrated" ]] && ok "Higgsfield calibration done" \
  || warn "not calibrated yet -> in your first session, say: 'run calibration' (the producer skill handles it)"

chmod +x "$ROOT/scripts/"*.sh 2>/dev/null
echo
if [[ $FAIL -eq 0 ]]; then echo "All required items OK -> start with ./scripts/start.sh"
else echo "[!!] Fix the items above, then run setup.sh again."; fi
