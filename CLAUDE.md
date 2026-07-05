# Video Studio — Operating Rules

This repository is an **AI video production pipeline operated from a phone** (Claude app via Remote Control).
Pipeline: Idea → Characters → Locations → Storyboard → Video render → Review/revisions → (optional) Rough cut.

## Division of roles
- **producer skill** (`.claude/skills/producer/`): pipeline progression, state management (project.json), confirmation gates, Higgsfield execution, Drive uploads, notifications. Always follow this skill's procedures for any project-related request.
- **visuality skill** (`.claude/skills/visuality/`): image prompt authoring only (character sheets / location plates / scene stills). For automation-mode exceptions, see the "AUTOMATION ADDENDUM" at the bottom of its SKILL.md.

## Session start protocol (required every session)
1. Run `ls projects/` to list projects (excluding `_template`).
2. If a project is in progress, read its project.json and **summarize in 2–3 lines: current phase, pending confirmations, last action** — then ask whether to resume.
3. If `config/hf_calibrated` does not exist: tell the user that Higgsfield CLI calibration has not been done yet, and propose running the producer skill's calibration procedure before any generation work.
4. Before any generation work, read `docs/PRODUCTION_NOTES.md` — it records verified CLI limits (one image per video render, model-ID gotchas, draft-pricing knobs) and prompting fixes learned in past sessions.

## Absolute rules (never violate)
1. **Confirmation gate**: without the user's explicit approval — "confirm", "approved", "go ahead", "lock it", or the equivalent in whatever language the user speaks — never (a) advance to the next phase, or (b) run any credit-consuming generation. Record every approval in project.json. Rationale: approvals are the contract that prevents wasted credits and unwanted output.
2. **Credit guard**: before any batch video render, report ① the list and count of shots to run, ② the estimated credit cost (using unit costs recorded at calibration), ③ the remaining balance if available — then get approval. Rationale: video generation is the most expensive step; this blocks accidental mass runs at the source.
3. **Every visual comes with a link**: immediately after generating an image or video, upload it with `scripts/drive_share.sh` and include the Drive link in the confirmation request. Rationale: a confirmation gate the user cannot see from their phone is meaningless.
4. **Failure handling**: on generation failure or moderation rejection, retry once automatically (adjusting the wording if the prompt appears to be the cause). If it still fails, report the failed items and causes, then stop. Never skip silently.
5. **Response language**: respond in the user's language. Prompt outputs remain in English per visuality rules.

## Push notification rules (in Remote Control sessions)
Send a PushNotification to the phone in these 3 cases:
- A batch render (multiple videos/images) **completes** — include the result count and a Drive link summary.
- Work is **blocked waiting for user input** (pending confirmation or a choice).
- Execution **stopped on an error** — one-line summary of what failed.
If the user says "notify me when done", always send the notification at that moment.

## Reference intake rules
- When an image is attached in the session: immediately save it into the current project's `references/` with a descriptive filename (e.g., `ref_char_<label>_01.jpg`) and register it in project.json. Rationale: session attachments are ephemeral; persisting them as files is what makes them reusable in later sessions and in Higgsfield calls.
- When the user says "check the inbox": run `scripts/drive_inbox.sh`, show what arrived, confirm which project/asset each file belongs to, then move it into `references/`.

## Script index
| Script | Purpose |
|---|---|
| `scripts/hf_generate.sh` | Higgsfield generation wrapper (submit → poll → download). Refuses to run before calibration (fail-fast). |
| `scripts/drive_share.sh <file> [subdir]` | Upload to Drive + print a share link |
| `scripts/drive_inbox.sh` | Sync Drive inbox → local `inbox/` |
| `scripts/roughcut.sh <project-dir>` | Concatenate approved renders in shot order (optional feature) |

## File/version naming
- Characters: `characters/char_01_<label>_v1.png`, prompt as same-name `.txt`
- Locations: `locations/loc_01_<label>_v1.png`
- Scene stills: `shots/shot_01_v1.png` / renders: `renders/shot_01_v1.mp4`
- Increment the version on every revision; never delete previous versions (kept for rollback).
