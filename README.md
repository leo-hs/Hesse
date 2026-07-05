# Video Studio 🎬

An AI video production pipeline you operate **from your phone** (Claude app).
**Idea → Character sheets → Locations → Storyboard → Video renders → Review/revisions → (optional) Rough cut** —
automated with Claude Code + the visuality skill + the Higgsfield CLI, with a push notification to your phone when renders finish.

```
[Phone: Claude app] <--Remote Control (push)--> [Claude Code @ always-on machine]
                                                       |
                                     visuality (prompts) + producer (state & gates)
                                                       |
                                          Higgsfield CLI (image/video generation)
                                                       |
                                  save results -> upload to Drive -> confirm via links
```

## Requirements

| Item | Notes |
|---|---|
| Always-on Mac/PC | If the process dies, the session and all notifications stop |
| Claude Pro/Max | Remote Control requires a subscription account (API keys not supported) |
| Claude Code **v2.1.110+** | Minimum version for push notifications (`claude update`) |
| Higgsfield paid credits | The CLI/MCP draws from the same platform credits |
| rclone | Drive uploads / inbox |
| tmux | Keeps the session alive when the terminal closes |
| ffmpeg (optional) | Rough cut feature only |

## Install (10–15 min, once)

```bash
# 1) Copy this folder anywhere on your always-on machine, then
cd video-studio
./scripts/setup.sh          # reports anything missing -> fix and re-run

# 2) Auth (as setup.sh instructs)
higgsfield auth login       # 5-second browser login
rclone config               # remote name 'gdrive', type: drive, accept defaults

# 3) Run
./scripts/start.sh          # tmux + (mac) caffeinate + remote-control
```

After start.sh:
1. Press **Spacebar** in the session screen to show the QR → scan it with the Claude app (or pick `video-studio` in the app's Code tab)
2. In the session, run `/config` → enable **Push when Claude decides**
3. Press **Ctrl+B, then D** to leave the session running in the background — you can close the terminal

## First run — Calibration (required once)

Open the session from your phone and say:

> **"Run calibration"**

Claude inspects the real command surface via `higgsfield --help`, completes `scripts/hf_generate.sh`,
then generates one test image and verifies the full path down to the Drive link. Models and credit costs are recorded in `docs/CALIBRATION.md`.
(Rationale: the CLI spec is only visible after login and may change, so it is confirmed on-site instead of hardcoded by guesswork.)

## Workflow (entirely from your phone)

```
Me: Start a new project called "midnight-run"
Claude: (locks settings: aspect/model/audio/roughcut) -> locks the idea -> Confirm?
Me: Confirm
Me: (photo attached) Make the heroine's character sheet in this vibe
Claude: (saves reference -> visuality spec -> pre-check -> generates) Drive link -> Confirm?
Me: Make the hair a bit shorter
Claude: (regenerates v2) link -> Confirm?
Me: Confirm  -> locations -> storyboard (shot list -> scene stills), same loop
Me: Run the render. Notify me when done
Claude: 6 shots x ~n credits = m credits total. Proceed?
Me: Go
   ... (out and about) ...
📱 Push: "6 renders done — Drive links"
Me: Shot 3's camera is too high
Claude: Composition issue -> regenerating the scene still first, then re-rendering
        only that shot (catching it at the still stage saves video credits)
Me: Make a rough cut   <- optional feature
```

**Two ways to upload references**
1. Attach photos in the session (the Claude app currently supports photo attachments only) — Claude persists them into `references/` automatically
2. If attachments don't come through, or for PDFs/videos and other files: phone Drive app → upload to `VideoStudio/inbox` → say **"check the inbox"** in the session

## Phrases you'll use

| Say | Action |
|---|---|
| "Where were we" / "Let's continue" | Reads project.json, summarizes the current phase, resumes |
| "Check the inbox" | Syncs the Drive inbox locally and sorts the files |
| "Fix shot N: ..." | Classifies the feedback (composition → still first / motion → video only), regenerates |
| "Run the render, notify me when done" | Credit report → approval → batch → completion push |
| "Make a rough cut" | Concatenates approved renders (can be set to auto) |
| "Turn audio on" | settings.audio=on (prefers models with audio generation) |

Works in any language — the pipeline responds in whatever language you use.

## Troubleshooting

- **No push notifications**: allow notifications for the Claude app · exempt it from iOS Focus / Android battery optimization · check the push toggle in `/config` · make sure phone and terminal use the same account
- **Session keeps dying**: restart with `./scripts/start.sh` (it re-attaches if the tmux session is alive). On Mac, caffeinate prevents sleep, but with the lid closed keep the power connected and enable "Prevent sleeping when the display is off while on power adapter"
- **Claude says it can't see an attached photo**: known issue — use the Drive inbox route instead
- **hf_generate exits with code 2**: not calibrated yet → say "run calibration"
- **Out of credits**: top up in the Higgsfield dashboard and retry

## Layout

```
CLAUDE.md                     <- session operating rules (gates, notifications, language)
.claude/skills/producer/      <- pipeline orchestrator (state machine, procedures)
.claude/skills/visuality/     <- image prompt director (+ automation ADDENDUM)
scripts/                      <- setup / start / hf_generate / drive_share / drive_inbox / roughcut
projects/_template/           <- new-project scaffold (project.json state file)
docs/CALIBRATION.md           <- auto-generated at calibration (models & unit costs)
docs/PRODUCTION_NOTES.md      <- verified CLI limits & prompting lessons (read before generating)
```
