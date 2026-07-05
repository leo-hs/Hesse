#!/usr/bin/env bash
# start.sh — start the always-on session
# Runs inside tmux so the process survives terminal closure (removes the single
# point of failure for notifications), and uses caffeinate on macOS to prevent sleep.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SESSION="videostudio"

if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "Already running -> attaching. (Detach: press Ctrl+B, then D)"
  exec tmux attach -t "$SESSION"
fi

if [[ "$(uname)" == "Darwin" ]]; then
  CMD="caffeinate -dims claude remote-control --name video-studio"
else
  CMD="claude remote-control --name video-studio"
  echo "[note] Linux/Windows: disable OS sleep in power settings. If the machine sleeps, notifications stop."
fi

tmux new-session -d -s "$SESSION" -c "$ROOT" "$CMD"
echo "Session started."
echo "  - Show QR code: press Spacebar in the session screen"
echo "  - Connect phone: Claude app -> Code tab -> 'video-studio', or scan the QR"
echo "  - Enable push: in the session run /config -> turn on 'Push when Claude decides'"
echo "  - Detach (keep running in background): press Ctrl+B, then D"
exec tmux attach -t "$SESSION"
