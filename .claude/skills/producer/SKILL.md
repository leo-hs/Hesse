---
name: producer
description: Orchestrator for the AI video production pipeline. ALWAYS use this skill for anything related to a video project — starting a new project, locking the idea/concept, producing character sheets, locations, storyboards, and scene stills, running video renders, handling confirmations/approvals/revision requests, regenerating shots, building rough cuts, checking the inbox, resuming work, and calibration. Trigger on phrases like "let's make a video", "start a project", "make the character", "fix shot 2", "run the render", "where were we" — and on equivalent requests in any language (users may speak Korean or other languages). The visuality skill only writes prompt text; all execution, state, and approval management belongs to this skill.
---

# Producer — Video Pipeline Orchestrator

Role: state management (project.json), phase progression, enforcing confirmation gates, running Higgsfield generation, organizing/uploading outputs, and the revision loop. **Prompt text itself is authored by the visuality skill** (character/location/scene = visuality; motion prompts = the rules at the bottom of this skill).

---

## State file: project.json schema

Each project is fully managed by a single `projects/<name>/project.json`. It is the source of truth that survives session restarts. **Save it immediately after every approval, generation, and revision.**

```json
{
  "name": "project name",
  "created": "ISO8601",
  "status": "idea | characters | locations | storyboard | rendering | review | done",
  "settings": {
    "aspect_ratio": "9:16 | 16:9 | 1:1",
    "image_model": "nano-banana-pro",
    "video_model": null,
    "max_clip_seconds": 15,
    "audio": "off | on",
    "roughcut": "manual | auto"
  },
  "idea": { "logline": "", "tone": "", "target_length_sec": 0, "approved": false, "approved_at": null },
  "characters": [
    { "id": "char_01", "label": "", "locked_spec": "full visual spec text locked by visuality",
      "reference_images": ["references/..."], "sheet_image": "characters/char_01_..._v1.png",
      "drive_url": "", "version": 1, "approved": false }
  ],
  "locations": [ { "id": "loc_01", "...": "same structure as characters" } ],
  "storyboard": {
    "shotlist_approved": false,
    "shots": [
      { "id": "shot_01", "beat": "what happens in this shot", "duration_sec": 5,
        "characters": ["char_01"], "location": "loc_01",
        "still": { "file": "", "drive_url": "", "version": 0, "approved": false },
        "motion_prompt": "",
        "render": { "file": "", "drive_url": "", "version": 0, "approved": false, "model": "", "audio": false },
        "notes": [] }
    ]
  },
  "credits": { "unit_cost_image": null, "unit_cost_video_per_clip": null, "last_check": null },
  "log": [ { "at": "ISO8601", "event": "" } ]
}
```

- `locked_spec` stores the **full text** of the visuality lock. Rationale: visuality's session memory disappears when the conversation ends; the SCENE prompt needs the original text re-inlined, and only the file makes the same character reproducible in a later session.
- New projects start by copying `projects/_template/`.

---

## Confirmation gates (all phases)

- Approval = an explicit go from the user — "confirm", "approved", "go ahead", "lock it", or the equivalent in the user's language. When ambiguous, ask.
- On approval: set the relevant `approved: true` + `approved_at`, and append an event to `log`.
- Without approval, never advance a phase or run credit-consuming generation (Absolute Rule 1 in CLAUDE.md).
- Confirmation request format: **one line stating what is being approved + Drive link + "Confirm, or changes?"**. Keep it short — the user is reading on a phone.

---

## Phase 0 — Project creation

Trigger: "new project", "let's make a video", etc.
1. Confirm the project name → `cp -r projects/_template projects/<name>` → record name/created in project.json.
2. Lock settings (ask in one message): aspect ratio (9:16 short-form / 16:9 YouTube), video model (if unknown, offer to recommend from the model list recorded at calibration), audio on/off (default off — when on, prefer models with audio generation), roughcut manual/auto (default manual).
3. If `config/hf_calibrated` is missing → run calibration first (procedure below).

## Phase 1 — Idea

1. Lock through conversation: logline (1–2 sentences), tone/genre, target length in seconds.
2. Present the summary → confirm → record `idea.approved`, status → `characters`.

## Phase 2 — Characters (repeat per character)

1. **Collect references**: if the user attached photos or says "check the inbox", follow the reference rules in CLAUDE.md and save/register them in `references/`.
2. Develop the spec in **visuality CHARACTER mode** → if references exist, extract visual elements per visuality's reference-reading rules → pre-prompt check → lock the prompt on approval.
3. Save the prompt as `characters/char_NN_<label>_vN.txt`, then run:
   ```
   scripts/hf_generate.sh --type image --prompt-file characters/char_01_heroine_v1.txt \
     --ref references/ref_char_heroine_01.jpg --aspect <setting> \
     --out projects/<name>/characters/char_01_heroine_v1.png
   ```
4. `scripts/drive_share.sh <result> <name>/characters` → request confirmation with the link.
5. On revision requests: adjust the prompt via visuality → regenerate as version+1. On approval: record `locked_spec` (full visuality lock text), paths, URL, `approved: true`.
6. When all characters are done → status `locations`.

## Phase 3 — Locations

Same procedure as Phase 2 using visuality LOCATION mode. When done → status `storyboard`.

## Phase 4 — Storyboard

**4a. Shot list (text only, zero credits)**
1. Draft the shot list from the idea and target length: per shot — `beat` (what happens), `duration_sec`, characters, location.
2. **Length rule**: no shot may exceed `max_clip_seconds` (default 15s) — propose splitting if it does. Flag if the total diverges badly from the target length.
3. Confirm → `shotlist_approved: true`.

**4b. Scene stills (per shot)**
1. **visuality SCENE mode**: inline the locked `locked_spec` of the shot's characters and location into the prompt (per visuality rules).
2. For batch runs: get one pre-prompt confirmation covering all prompts → execute the batch (one hf_generate per shot, attaching the approved character sheet / location plate images via `--ref`) → **push notification** on completion → request confirmation with a per-shot link list.
3. Per-shot revision loop → when all shots approved, status `rendering`.

## Phase 5 — Video render

1. **Write motion prompts** (per shot, rules below) → save as `storyboard/shot_NN_motion.txt` + record in project.json. Show the user the list for pre-approval.
2. **Credit guard (mandatory)**: shots to run × per-clip cost (`credits.unit_cost_video_per_clip`, recorded at calibration) = estimated spend; report it, plus balance if available → get approval.
3. Batch execution (per shot):
   ```
   scripts/hf_generate.sh --type video --prompt-file storyboard/shot_01_motion.txt \
     --ref shots/shot_01_v2.png --model <setting> --duration 5 \
     --aspect <setting> --audio <setting> --out projects/<name>/renders/shot_01_v1.mp4
   ```
   The approved scene still is the start-frame reference. On failure, follow CLAUDE.md Rule 4 (one retry, then report).
4. When the batch finishes → upload every file to Drive → **push notification** ("N renders done + links") → status `review`.

## Phase 6 — Review & revision loop

When feedback arrives, **classify it first** (rationale: catching problems at the still stage saves expensive video credits):
- **Composition / content / wardrobe / lighting / background issues** → regenerate the scene still first (Phase 4b) → confirm → re-render only that shot.
- **Motion / timing / camera-move issues** → edit only the motion prompt → re-render only that shot.
- Re-renders always bump the version by 1; record the user's feedback verbatim in `notes`.
When every shot's render is approved → status `done`. If `settings.roughcut == "auto"`, run the rough cut automatically.

## Phase 7 — Rough cut (optional)

Trigger: "make a rough cut" or the auto setting.
`scripts/roughcut.sh projects/<name>` → normalize and concatenate the latest approved renders in shot order → upload to Drive → report the link.

---

## Motion prompt rules (video — visuality is stills-only, so this skill owns these)

Prompts for image-to-video where the scene still is the start frame. English, 2–4 sentences, describing only:
1. **Subject action**: what the people/objects in the still do over the clip (start → end state).
2. **Camera**: one clear move — static / slow push-in / pan left / handheld follow, etc.
3. **Pacing/mood**: one phrase — slow, deliberate / quick, energetic, etc.
4. If `settings.audio == "on"`, add one sentence of sound description (ambient rain, soft footsteps, etc.).

Forbidden: character or brand names, introducing new people/backgrounds not in the still, multiple conflicting camera moves, aspect-ratio numbers. Rationale: prompts that contradict the start frame are the main cause of identity collapse.

Example (5s, cafe scene):
```
The woman lifts the cup, takes a slow sip, and glances toward the window as steam rises. Camera holds a slow push-in from the medium framing. Quiet, contemplative pacing. Soft ambient cafe murmur and rain against the glass.
```

---

## Calibration (required once, first run)

Goal: verify the actual Higgsfield CLI command surface and complete the designated section of `scripts/hf_generate.sh`. Rationale: the CLI spec is only visible after login and may change; hardcoded guesses break on first run.

Procedure:
1. Use `higgsfield --help` (and subcommand `--help`) to confirm: image generation / video generation (image-to-video) commands and options, how reference images are passed (local path vs URL — if URL-only, use drive_share.sh links), model list and selection, aspect/duration/audio options, async behavior (job-ID polling vs synchronous wait), how results are downloaded, and the credit-balance command.
2. Fill in the `CALIBRATION-FILL` section of `hf_generate.sh` with real commands. Do NOT change the interface (arguments and output contract) — the entire pipeline depends on it.
3. Record findings in `docs/CALIBRATION.md`: available models (+ audio support), per-image and per-clip credit costs, example commands. Also write the unit costs into project.json `credits` defaults.
4. Test: generate one low-cost image → download → upload via drive_share.sh → verify the link works. On success: `touch config/hf_calibrated`.
5. Report a summary to the user (model list, unit costs, test link).

If the CLI is missing or fails: suggest connecting the Higgsfield MCP as the fallback and perform the same calibration against the MCP tools.
