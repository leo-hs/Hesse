# Higgsfield Calibration

- Calibrated: 2026-07-05
- CLI: `higgsfield` (installed via https://higgsfield.ai/cli), authenticated via `higgsfield auth login`
- Account: check yours with `higgsfield account status` (plan/credits are per-account; costs below were measured on a plus plan)

## Defaults wired into scripts/hf_generate.sh

- image → `nano_banana_2` (Nano Banana Pro; matches `projects/_template/project.json` → `settings.image_model`). Cheap (2 credits @ default 1:1/2k) and reference-driven — good fit for character/location consistency work. Override with `--model`.
- video → `seedance_2_0` (override with `--model`; `settings.video_model` in the template stays `null` until a project explicitly picks one, per Phase 0).

## Verified command shape

- Image: `higgsfield generate create <model> --prompt "..." [--aspect_ratio ..] [--image <ref>]... [--seed ..] --wait --wait-timeout 20m --json`
- Video: `higgsfield generate create <model> --prompt "..." [--aspect_ratio ..] [--duration ..] --generate_audio true|false [--start-image <first ref>] [--seed ..] --wait --wait-timeout 20m --json`
- `--wait --json` blocks until the job finishes and prints a JSON array; result is at `.[0].result_url` with `.[0].status == "completed"`. Download with `curl -fsSL "$RESULT_URL" -o "$OUT"`.
- `--image` / `--start-image` accept a local path (auto-uploaded) or a UUID; the CLI maps them to whatever the model's actual param name is (e.g. `nano_banana_2` uses `input_images` internally) — no manual mapping needed in the wrapper.
- **Video models take at most ONE image** (start_image role; `--end-image` is separate). Two `--image` flags on `seedance_2_0` fail at submit: `'medias' can contain at most one start_image` — no credits charged. `generate cost` does NOT catch this (it skips media validation). The wrapper warns and uses only the first `--ref` for video.
- **Response JSON can be invalid** (raw control chars with multi-line prompts, observed on seedance_2_0) — the wrapper parses via jq with a grep fallback for `status`/`result_url`.
- `--seed` is only passed through if the caller supplies one; not every model schema accepts it (check `higgsfield model get <jst> --json` if the CLI errors with `Unknown params: seed`).

## Cost reference

Estimate with `higgsfield generate cost <model> --prompt "..." [params] --json` before any real render — pricing can change.

| Model | Params | Credits |
|---|---|---|
| nano_banana_2 | default (aspect_ratio=1:1, resolution=2k) | 2 / image |
| gpt_image_2 | quality=high (default), resolution=2k (default) | 7 / image |
| gpt_image_2 | quality=low, resolution=1k | 1 / image (cheap iteration) |
| seedance_2_0 | duration=5s (default, std/720p) | ~22.5 / clip |
| seedance_2_0 | duration=15s, std/720p | 67.5 / clip |
| seedance_2_0 | duration=15s, mode=fast, resolution=480p, audio=off | 22.5 / clip (draft) |
| seedance_2_0 | duration=4s, mode=fast, resolution=480p, audio=off | 6 / clip (cheap test) |

Cost scales with duration × mode × resolution. `hf_generate.sh` exposes `--mode` / `--resolution` passthrough (added 2026-07-05).

Balance check: `higgsfield account status`. Recorded into `projects/_template/project.json` → `credits`: `unit_cost_image: 2`, `unit_cost_video_per_clip: 22.5`, `last_check: 2026-07-05T05:15:00Z`.

## Calibration test runs (via scripts/hf_generate.sh)

- Image: `--model nano_banana_2 --ref <photo>` → 2048x2048 PNG, succeeded (2 credits). Reference-image flow confirmed working.
- Video: `--type video --duration 4 --aspect 16:9 --audio off` (default model `seedance_2_0`, runs at std/720p since the wrapper exposes no mode/resolution flags) → mp4, succeeded (~22.5 credits).
- Drive round-trip: uploaded the test image via `scripts/drive_share.sh` → got back a resolvable `drive.google.com/open?id=...` link, confirmed present via `rclone lsl` → then deleted the test artifact from Drive afterward (was for verification only).

## Known issue fixed during calibration

`projects/_template/project.json` had `settings.image_model: "nano-banana-pro"`, which is **not a valid job_set_type** (`higgsfield generate cost nano-banana-pro ...` → `Unknown model`). The real Nano Banana Pro job_set_type is `nano_banana_2`. Fixed in the template; `hf_generate.sh`'s internal image default now matches it.

## Notes

- Model *selection* guidance (which model fits which creative brief) lives in `.agents/skills/higgsfield-generate/SKILL.md` and `references/model-catalog.md`. This document only covers the low-level submit/poll/download plumbing `scripts/hf_generate.sh` depends on for the producer pipeline.
- `scripts/hf_generate.sh` and this file were wiped once already during this same calibration session by an external file restore (the user restored `.claude/skills/producer/` from elsewhere and it also reset `config/hf_calibrated` and reverted this script to its uncalibrated stub). If calibration appears to regress again, check whether another restore/sync touched `scripts/`, `docs/`, or `config/`.
