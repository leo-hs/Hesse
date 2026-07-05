# Production Notes — mistakes & learnings

Session log of things that broke, why, and what to do next time. Read this before starting a new project. (Started 2026-07-05, tolstoy-agent-intro project.)

## Infrastructure

### 1. File restores can wipe calibration
Restoring/moving repo files (the 2026-07-05 skill-directory move) silently reverted `scripts/hf_generate.sh` to its uncalibrated stub and deleted `config/hf_calibrated`, `docs/CALIBRATION.md`, and all of `.agents/skills/`. **After any restore/sync/move, run `./scripts/setup.sh` and check `git`/file state of `scripts/`, `docs/`, `config/` before generating anything.**

### 2. Model display names ≠ model IDs
`projects/_template/project.json` shipped with `image_model: "nano-banana-pro"` — not a real ID (`Unknown model`). The Nano Banana Pro display name maps to job_set_type **`nano_banana_2`** (while display name "Nano Banana 2" maps to `nano_banana_flash`!). Always resolve IDs with `higgsfield model list --json`, never guess from display names.

### 3. Higgsfield CLI can emit invalid JSON
With multi-line prompts, `generate create --json` responses (observed on `seedance_2_0`) can embed raw control characters that break `jq`. `hf_generate.sh` now falls back to grep extraction of `status`/`result_url` (verified against the actual failing payload). If calling the CLI directly, extract with `grep -o '"result_url": *"[^"]*"'`.

### 4. Video models accept exactly ONE image
`seedance_2_0` has no generic "reference image" role — `--image` is coerced to `start_image`, max one. Two images → submit rejected: `'medias' can contain at most one start_image` (no credits charged for rejected submits). `--end-image` is a separate role and can coexist. **Consequence: for video, attach the character lock as the single ref and put storyboard/scene content in the prompt text.** Also: `generate cost` does NOT validate media roles — invalid combos only fail at `generate create`.

### 5. Wrapper now supports cheap drafts
`hf_generate.sh` gained optional `--mode std|fast` and `--resolution ...` passthrough (backward-compatible). Draft-quality economics for `seedance_2_0`, audio off:

| Config | 5s | 15s |
|---|---|---|
| std / 720p (default) | 22.5 cr | 67.5 cr |
| fast / 480p (draft) | ~7.5 cr | 22.5 cr |

Cost scales with duration × mode × resolution. Workflow: render drafts at fast/480p, re-render approved cuts at std/720p+.

## Prompting

### 6. Bilateral features need bilateral wording
v1 character came out with mismatched eye colors because the spec said only "the right iris glows amber". Fix that worked in v2: state "**both eyes have identical glowing amber-yellow irises — left and right exactly the same**" AND repeat it in the identity-lock sentence of multi-panel prompts. Generalize: any symmetric feature (eyes, ears, gloves) must be described for both sides or models will improvise one.

### 7. Style override must be explicit and leading
The visuality skill defaults to photoreal. For flat anime/webtoon output, open the prompt with the style block ("Flat anime illustration... Not photorealistic.") — it must be the first thing, not an afterthought.

### 8. No brand names in prompts
"Claude", "Tolstoy" etc. cannot appear in prompt text (visuality rule + moderation risk). Use generic visual descriptors: "a clean AI assistant chat interface", "a terminal window". Product/branding shots need a different strategy (e.g. compositing in post).

## Workflow decisions that worked

### 9. N-panel storyboard as ONE concept-sheet image
"4x4 storyboard, 16 scenes" ≈ 2 credits as a single grid image (nano_banana_2) vs ~360 credits as 16 individual rendered clips. Sheet-first: generate the grid, get approval, then render only selected beats (or one multi-shot clip) as video. A 15s clip can't hold 16 real cuts anyway (model minimum ~4s/clip).

### 10. Character pipeline that held identity
reference image → CHARACTER lock prompt (style override + full spec) → generate with `--ref <reference>` → fix/approve → **use the approved lock PNG as `--ref` for every downstream image** (storyboard sheet, scene stills) and as the single image on video renders. Store the full locked spec text in project.json `locked_spec` — session memory does not survive.

### 11. Deleting versions
House rule is "never delete previous versions", but the user may explicitly order deletion (v1 eyes). When that happens: remove local file AND Drive copy (`rclone deletefile gdrive:VideoStudio/<path>`), and record the override in project.json notes.

## Still missing / TODO

- `.agents/skills/higgsfield-generate/references/*` — 9 reference docs lost in the file move; SKILL.md was rebuilt from an in-session copy (v0.3.1) but references need re-install from the original source.
- `.agents/skills/higgsfield-soul-id/` — lost entirely (never read in-session, cannot rebuild). Re-install if Soul Character training is needed.
- `storyboard.shotlist_approved` in project.json stays `false` for the concept-sheet path — the schema predates that workflow; treat `concept_sheet.approved` as the storyboard gate.
- Rough cut (`scripts/roughcut.sh`) untested as of this note.
