#!/usr/bin/env bash
# =============================================================================
# hf_generate.sh — Higgsfield generation wrapper (submit -> poll -> download)
#
# Interface (DO NOT change existing args — the entire producer pipeline depends on it):
#   hf_generate.sh --type image|video --prompt-file <path> --out <path>
#                  [--ref <img>]... [--model <name>] [--aspect 9:16|16:9|1:1]
#                  [--duration <sec>] [--audio on|off] [--seed <n>]
#                  [--mode std|fast] [--resolution 480p|720p|1080p|4k|1k|2k]
#   (--mode/--resolution added 2026-07-05, optional & backward-compatible;
#    lets video drafts run cheap: seedance_2_0 15s fast/480p = 22.5cr vs std/720p = 67.5cr)
# NOTE: video models accept at most ONE image (start frame). Extra --ref args
#   beyond the first are ignored for --type video (warning logged).
# Success: result saved at --out, last line prints "OK <path>", exit 0
# Failure: cause on stderr, exit 1  /  Not calibrated: exit 2
# Logs: full record in logs/hf_YYYYmmdd.log
# =============================================================================
set -eo pipefail   # no -u: compatible with empty-array handling in macOS default bash 3.2
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG="$ROOT/logs/hf_$(date +%Y%m%d).log"
log() { echo "[$(date '+%F %T')] $*" | tee -a "$LOG" >&2; }

# ---- Calibration guard -------------------------------------------------------
if [[ ! -f "$ROOT/config/hf_calibrated" ]]; then
  echo "ERROR: not calibrated yet." >&2
  echo "Run the producer skill's calibration procedure first:" >&2
  echo "  1) inspect the real commands with: higgsfield --help" >&2
  echo "  2) complete the CALIBRATION-FILL section in this file with real commands" >&2
  echo "  3) after one successful test image: touch config/hf_calibrated" >&2
  exit 2
fi

# ---- Argument parsing ---------------------------------------------------------
TYPE="" PROMPT_FILE="" OUT="" MODEL="" ASPECT="" DURATION="" AUDIO="off" SEED="" MODE="" RESOLUTION=""
REFS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --type) TYPE="$2"; shift 2;;
    --prompt-file) PROMPT_FILE="$2"; shift 2;;
    --out) OUT="$2"; shift 2;;
    --ref) REFS+=("$2"); shift 2;;
    --model) MODEL="$2"; shift 2;;
    --aspect) ASPECT="$2"; shift 2;;
    --duration) DURATION="$2"; shift 2;;
    --audio) AUDIO="$2"; shift 2;;
    --seed) SEED="$2"; shift 2;;
    --mode) MODE="$2"; shift 2;;
    --resolution) RESOLUTION="$2"; shift 2;;
    *) echo "ERROR: unknown argument $1" >&2; exit 1;;
  esac
done
[[ "$TYPE" == "image" || "$TYPE" == "video" ]] || { echo "ERROR: --type image|video is required" >&2; exit 1; }
[[ -f "$PROMPT_FILE" ]] || { echo "ERROR: prompt file not found: $PROMPT_FILE" >&2; exit 1; }
[[ -n "$OUT" ]] || { echo "ERROR: --out is required" >&2; exit 1; }
if [[ ${#REFS[@]} -gt 0 ]]; then
  for r in "${REFS[@]}"; do [[ -f "$r" ]] || { echo "ERROR: reference file not found: $r" >&2; exit 1; }; done
fi
mkdir -p "$(dirname "$OUT")"
PROMPT="$(cat "$PROMPT_FILE")"
log "REQUEST type=$TYPE model=${MODEL:-default} aspect=${ASPECT:-default} dur=${DURATION:-'-'} audio=$AUDIO refs=${#REFS[@]} out=$OUT"

# =============================================================================
# vvv CALIBRATION-FILL-START — calibrated 2026-07-05, see docs/CALIBRATION.md vvv
# =============================================================================
if [[ "$TYPE" == "image" ]]; then MODEL="${MODEL:-nano_banana_2}"; else MODEL="${MODEL:-seedance_2_0}"; fi

CMD=(higgsfield generate create "$MODEL" --prompt "$PROMPT" --wait --wait-timeout 20m --json)
[[ -n "$ASPECT" ]] && CMD+=(--aspect_ratio "$ASPECT")
[[ -n "$SEED" ]] && CMD+=(--seed "$SEED")
[[ -n "$MODE" ]] && CMD+=(--mode "$MODE")
[[ -n "$RESOLUTION" ]] && CMD+=(--resolution "$RESOLUTION")

if [[ "$TYPE" == "image" ]]; then
  for r in "${REFS[@]}"; do CMD+=(--image "$r"); done
else
  [[ -n "$DURATION" ]] && CMD+=(--duration "$DURATION")
  [[ "$AUDIO" == "on" ]] && CMD+=(--generate_audio true) || CMD+=(--generate_audio false)
  # Video models accept at most ONE image (start_image role) — verified 2026-07-05:
  # two images fail at submit with "'medias' can contain at most one start_image".
  [[ ${#REFS[@]} -gt 1 ]] && log "WARN video accepts one start frame only; using ${REFS[0]}, ignoring ${#REFS[@]}-1 extra ref(s)"
  [[ ${#REFS[@]} -gt 0 ]] && CMD+=(--start-image "${REFS[0]}")
fi

log "SUBMIT model=$MODEL"
RESULT_JSON=$("${CMD[@]}" 2>>"$LOG") || { log "FAIL higgsfield generate create failed (see $LOG for CLI stderr)"; exit 1; }

# Parse with jq; if the CLI echoed a multi-line prompt as raw (invalid-JSON) control
# chars, fall back to grep extraction (observed 2026-07-05 on seedance_2_0 responses).
JOB_STATUS=$(echo "$RESULT_JSON" | jq -r '.[0].status // empty' 2>/dev/null) || JOB_STATUS=""
RESULT_URL=$(echo "$RESULT_JSON" | jq -r '.[0].result_url // empty' 2>/dev/null) || RESULT_URL=""
if [[ -z "$JOB_STATUS" ]]; then
  log "WARN jq parse failed on response JSON, using grep fallback"
  JOB_STATUS=$(echo "$RESULT_JSON" | grep -o '"status": *"[a-z_]*"' | head -1 | sed 's/.*: *"//;s/"//')
  RESULT_URL=$(echo "$RESULT_JSON" | grep -o '"result_url": *"[^"]*"' | head -1 | sed 's/.*: *"//;s/"//')
fi
[[ "$JOB_STATUS" == "completed" && -n "$RESULT_URL" ]] || { log "FAIL job did not complete: status=${JOB_STATUS:-unknown}"; exit 1; }

curl -fsSL "$RESULT_URL" -o "$OUT" || { log "FAIL download failed: $RESULT_URL"; exit 1; }
# ^^^ CALIBRATION-FILL-END ^^^
# =============================================================================

# ---- Result validation ------------------------------------------------------
[[ -s "$OUT" ]] || { log "FAIL result file is empty: $OUT"; exit 1; }
log "DONE $OUT ($(du -h "$OUT" | cut -f1))"
echo "OK $OUT"
