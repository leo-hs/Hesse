---
version: 0.3.1
name: higgsfield-generate
description: |
  Generate images/videos via Higgsfield AI. Default: GPT
  Image 2 for images/design/text, Seedance 2.0 for video,
  Nano Banana 2/Pro for character/reference image work,
  Marketing Studio for ads with avatars/products/hooks,
  settings, plus Soul V2/Cinema/Cast/Location and Kling
  3.0. Use when: "generate an image", "make a video",
  "animate this photo", "image-to-video",
  "edit/stylize/remix this image", "produce a clip",
  "create an ad", "make a UGC video", "product demo",
  "unboxing", "brand video", "presenter video",
  "import product from URL", "create avatar for ad",
  or "analyze video virality". Supports image-to-image,
  image-to-video, references, job/upload IDs, and
  Marketing Studio. Chain with higgsfield-soul-id for
  face/identity consistency. Virality Predictor
  (`brain_activity`) analyzes video virality: hook strength,
  attention, retention, distraction risk, and creative
  score. NOT for: Soul Character training (use
  higgsfield-soul-id), product photoshoots, marketplace
  listing cards, text/chat/TTS tasks.
argument-hint: "[prompt-or-analysis-request] [--model <name>] [--image|--video <path-or-id>]"
allowed-tools: Bash
---

<!-- RESTORED 2026-07-05: this file was lost in a repo file-move and rebuilt from a
     copy read earlier the same day, with corrections from live CLI testing.
     The references/ subdirectory (model-catalog.md, prompt-engineering.md,
     media-inputs.md, troubleshooting.md, marketing-*.md) could NOT be recovered —
     re-download from the original skill source if needed. See docs/PRODUCTION_NOTES.md. -->

# Higgsfield Generate

Submit jobs to any Higgsfield model. Wraps the `higgsfield` CLI. Covers generic image/video gen, Marketing Studio (branded ads, avatars, products, hooks, settings), and, secondarily, Virality Predictor video scoring.

## Step 0 — Bootstrap

Before any other command:

1. If `higgsfield` is not on `$PATH`, install it:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/higgsfield-ai/cli/main/install.sh | sh
   ```
2. If `higgsfield account status` fails with `Session expired` / `Not authenticated`, ask the user to run `higgsfield auth login` (interactive) and wait for confirmation.

## UX Rules

1. Be concise. No raw IDs, no JSON dumps in chat. Print the media URL for generated assets, or the text summary for Virality Predictor.
2. No internal jargon. Don't narrate "calling higgsfield cost", "polling job".
3. Detect the user's language from the first message and reply in it. Technical args (`--aspect_ratio 16:9`) stay English.
4. Don't batch-ask. Pick a sane default model and ask one thing at a time only if genuinely missing.
5. Don't pre-estimate cost or optimize for cheaper models unless the user asks. Prefer the quality default first.
6. Pass `--wait` to `generate create` so the command blocks until done and prints the result URL itself. Avoid the two-step `create` → `wait` pattern.

## Discovery guardrail

When looking for a Higgsfield feature/model, do not rely only on semantic search or CLI `--help`. First run an unfiltered model list (`higgsfield model list --json`), then inspect likely `job_set_type` names. If the user says a model exists but search returns no results, trust that signal and verify with the full model list before answering.

Virality Predictor is exposed as:

- Customer-facing name: Virality Predictor
- Technical `job_set_type`: `brain_activity`
- Category/output: text report. This is video-in/text-out analysis, not a text/chat generation model.
- Input: uploaded video
- Purpose: finished-video hook, attention, retention, and virality analysis

If the user says "analyze this video", "score this ad", "evaluate the hook", or similar, route to `brain_activity` even though it appears under text/analysis models. Classify by task intent and required input, not by output category alone.

## Workflow — generic generation

1. **Pick a model.** Start with the core defaults unless the brief clearly needs a specialist:

   - **GPT Image 2** (`gpt_image_2`) → default image model for high-fidelity general generation, graphic design, UI, banners, typography, and on-image text.
   - **Seedance 2.0** (`seedance_2_0`) → default video model for serious motion, cinematic clips, multi-shot work, image-to-video, and 4–15s production-quality output. 12s is valid.
   - **Nano Banana 2/Pro** (`nano_banana_2` = "Nano Banana Pro" display name) → default for character, cartoon, stylized, and reference-driven image work.
   - **Marketing Studio** → default for ads, UGC, product demos, unboxing, TV spots, presenter videos, and brand/product workflows.

   **Image:**
   - Generated product concept / packaging with brand name or label text → GPT Image 2.
   - Branded ad image with avatar + product → Marketing Studio Image
   - Aesthetic UGC / fashion editorial / lifestyle character → Soul 2.0 (`text2image_soul_v2`)
   - Cinematic still frame → Soul Cinema (`soul_cinematic`)
   - Locations / environments / no-people scenes → Soul Location (`soul_location`)
   - Vector illustrations OR face edit + complex scene swap → Seedream 4.5
   - Character or cartoon-style work → Nano Banana 2 (`nano_banana_flash`); step up to Nano Banana Pro (`nano_banana_2`) on hard cases
   - Fast and cheap iteration → Z Image (`z_image`)
   - **Default for everything else → GPT Image 2.**

   **Video:**
   - All advertising / commercial / branded ad video → Marketing Studio (`marketing_studio_video`)
   - **Default all-purpose serious video → Seedance 2.0 (`seedance_2_0`).** SOTA. Validate Seedance 2.0 first before falling back.
   - Single-plane scene without strong dynamics, cheaper → Kling 3.0 (`kling3_0`)
   - Cheap clean shot without cuts (budget requests only) → Seedance 1.5 Pro
   - Cinema-grade highest fidelity → Cinema Studio Video 3.0
   - Cheap with strong physics, no audio needed → Minimax Hailuo
   - Fast batch / volume → Veo 3.1 Lite

   **Video analysis:**
   - Rate a finished video's hook/virality/attention/retention → Virality Predictor (`brain_activity`).

   For the actual model ID, run `higgsfield model list --json | jq` to map display names to `job_set_type`. NOTE: display names can be ambiguous — e.g. "Nano Banana Pro" maps to `nano_banana_2`, while "Nano Banana 2" maps to `nano_banana_flash`. Never guess an ID like `nano-banana-pro`; it does not exist.

2. **Pass media inputs straight to flags.** Media flags accept a local file path **or** a UUID. CLI auto-uploads paths and auto-detects job vs upload for UUIDs. No need to pre-upload.
3. **Validate quickly.** If unsure of params, run `higgsfield model get <jst> --json` once and pass only what's needed. The server returns `adjustments` for non-fatal coercions and a structured error for invalid declared-param values.
4. **Submit and wait in one shot.** `higgsfield generate create <jst> [--prompt "..."] [media flags] [param flags] --wait`. Tunables: `--wait-timeout 20m` (default 10m), `--wait-interval 5s` (default 3s).
5. **Deliver.** URL plus a one-line summary (model, duration if video).

To inspect or rerun later: `higgsfield generate list --json`, `higgsfield generate get <id> --json`, `higgsfield generate wait <id>`.

## Media flags

| Flag | Purpose | Notes (verified 2026-07-05) |
|---|---|---|
| `--image <path-or-id>` | reference image (image models) / start frame (video models) | **For video models like `seedance_2_0`, `--image` is coerced to the `start_image` role — max ONE. Passing two `--image` flags fails at submit with `'medias' can contain at most one start_image`.** Image models (e.g. `nano_banana_2`) accept multiple. |
| `--start-image <path-or-id>` | first frame for image-to-video | `kling3_0`, `kling2_6`, `veo3_1`, `seedance_2_0`, `marketing_studio_video` — max one |
| `--end-image <path-or-id>` | last frame for transitions | `kling3_0`, `seedance_2_0`, `marketing_studio_video` |
| `--video <path-or-id>` | reference or analyzed video | `seedance_2_0`, `brain_activity` |
| `--audio <path-or-id>` | reference audio (lipsync, soundtrack match) | `seedance_2_0` (use this, NOT `--generate-audio`) |

**Practical consequence for video identity work:** you cannot attach both a character sheet AND a layout/storyboard reference to one video job. Attach the single most identity-critical image (usually the character lock) and describe everything else in the prompt text.

**Validation caveat:** `higgsfield generate cost` does NOT run media-role validation — it happily prices invalid media combos. Media errors only surface at `generate create` submit time (no credits are charged for a rejected submit).

## Common params

Flags pass through to the model schema. Use `higgsfield model get <jst>` to discover.

```bash
higgsfield generate create gpt_image_2 --prompt "neon city at dusk" --aspect_ratio 16:9 --resolution 2k --wait
higgsfield generate create nano_banana_2 --prompt "anime character concept" --image ./ref.png --wait
higgsfield generate create seedance_2_0 --prompt "camera dollies in" --start-image ./first.png --duration 12 --wait
higgsfield generate create brain_activity --video ./ad.mp4 --wait
```

`seedance_2_0` extras (verified): `--mode std|fast`, `--resolution 480p|720p|1080p|4k`, `--duration <int>` (4–15s), `--generate_audio true|false`, `--aspect_ratio auto|16:9|9:16|4:3|3:4|1:1|21:9`. Cost scales with duration AND mode/resolution — e.g. 15s std/720p = 67.5 credits but 15s fast/480p = 22.5 credits.

For machine-readable output add `--json`. **Warning:** when the prompt contains raw newlines, the returned JSON may embed them unescaped, which breaks strict parsers like `jq`. Either flatten prompts to one line, or fall back to `grep -o '"result_url": *"[^"]*"'` extraction.

Stdin prompt: `echo "..." | higgsfield generate create z_image --wait`.

## Errors

- `Missing required params: prompt` → user gave no prompt; ask for it.
- `'medias' can contain at most one start_image` → you passed 2+ images to a video model; keep only one.
- `Unknown model "<name>"` → not a valid `job_set_type`; run `higgsfield model list` (display names ≠ IDs).
- `Invalid values: aspect_ratio=... (allowed: ...)` → bad enum; pick from allowed.
- `Unknown params: foo` → schema doesn't accept that flag; check `higgsfield model get <jst>`.
- `Session expired` → `higgsfield auth login`.

## Reference docs (LOST — to be restored)

The original skill shipped with `references/` docs (model-catalog, prompt-engineering, media-inputs, troubleshooting, marketing-avatars, marketing-products, marketing-setup-items, marketing-ad-references, marketing-modes). They were lost in the 2026-07-05 file move and are NOT in this restored copy. Re-install the skill from its original source to recover them. Marketing Studio workflows in particular should be re-verified against `--help` before use.
