#!/usr/bin/env bash
# roughcut.sh <project-dir> — concatenate the latest approved renders in shot order (optional feature)
# Clips may differ in resolution/fps/audio presence, so each is re-encoded to a common
# spec before concat. Rationale: concat without normalization frequently breaks on
# codec/resolution/track mismatches.
# (mapfile and set -u are avoided for macOS default bash 3.2 compatibility)
set -eo pipefail
PROJ="${1:?usage: roughcut.sh projects/<name>}"
PJ="$PROJ/project.json"
[[ -f "$PJ" ]] || { echo "ERROR: $PJ not found" >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "ERROR: ffmpeg required (see setup.sh)" >&2; exit 1; }
command -v ffprobe >/dev/null || { echo "ERROR: ffprobe required (ships with ffmpeg)" >&2; exit 1; }

FILES=()
while IFS= read -r line; do
  [[ -n "$line" ]] && FILES+=("$line")
done < <(python3 - "$PJ" << "PY"
import json, sys
p = json.load(open(sys.argv[1]))
for s in p.get("storyboard", {}).get("shots", []):
    r = s.get("render", {})
    if r.get("approved") and r.get("file"):
        print(r["file"])
PY
)
ASPECT=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))[\"settings\"].get(\"aspect_ratio\",\"16:9\"))" "$PJ")
[[ ${#FILES[@]} -gt 0 ]] || { echo "ERROR: no approved renders found." >&2; exit 1; }

case "$ASPECT" in
  9:16) W=1080; H=1920;; 1:1) W=1080; H=1080;; *) W=1920; H=1080;;
esac

OUTDIR="$PROJ/renders/roughcut"; mkdir -p "$OUTDIR"
N=1; while [[ -e "$OUTDIR/roughcut_v$N.mp4" ]]; do N=$((N+1)); done
OUT="$OUTDIR/roughcut_v$N.mp4"
TMP=$(mktemp -d); trap "rm -rf \"$TMP\"" EXIT
LIST="$TMP/list.txt"; : > "$LIST"
VF="scale=${W}:${H}:force_original_aspect_ratio=decrease,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2,fps=30"

i=0
for f in "${FILES[@]}"; do
  SRC="$f"; [[ -f "$SRC" ]] || SRC="$PROJ/$f"
  [[ -f "$SRC" ]] || { echo "ERROR: render file not found: $f" >&2; exit 1; }
  i=$((i+1)); SEG="$TMP/seg_$i.mp4"
  HAS_A=$(ffprobe -v error -select_streams a -show_entries stream=codec_type -of csv=p=0 "$SRC" | head -1)
  if [[ -n "$HAS_A" ]]; then
    ffmpeg -y -loglevel error -i "$SRC" -vf "$VF" -map 0:v:0 -map 0:a:0 \
      -c:v libx264 -preset fast -crf 20 -pix_fmt yuv420p -c:a aac -b:a 128k -ar 48000 -ac 2 "$SEG"
  else
    # no audio track -> add silence so every segment is concat-compatible
    ffmpeg -y -loglevel error -i "$SRC" -f lavfi -i anullsrc=r=48000:cl=stereo -vf "$VF" \
      -map 0:v:0 -map 1:a:0 -shortest \
      -c:v libx264 -preset fast -crf 20 -pix_fmt yuv420p -c:a aac -b:a 128k "$SEG"
  fi
  echo "file '$SEG'" >> "$LIST"
done

ffmpeg -y -loglevel error -f concat -safe 0 -i "$LIST" -c copy "$OUT"
echo "OK $OUT (${#FILES[@]} shots concatenated, ${W}x${H})"
