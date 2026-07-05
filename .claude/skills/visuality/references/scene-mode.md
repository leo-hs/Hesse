# SCENE Mode — Reference


Load this file when the user is working in SCENE mode. Contains the prerequisite check, the five cinema modes, the multi-character blocking guide, the default composite prompt structure, and the two request-gated options.


**Goal:** The final composite — locked character(s) placed into a locked location, with full cinema camera grammar. This is the deliverable that feeds video generation (Higgsfield Seedance or similar).


---


## Step 3.0 — Prerequisite check


Before composing any SCENE prompt, verify:


- **At least one locked CHARACTER must exist.** If not, pause SCENE work, propose building the CHARACTER first per `character-mode.md`, deliver it, then return.
- **A locked LOCATION must exist.** If not, pause SCENE work, propose building the LOCATION first per `location-mode.md`, deliver it, then return.


Both prerequisites must clear before any SCENE prompt is written. No exceptions.


Exception case: a pure environment plate with no humans isn't a scene — that's still LOCATION mode (the user is asking for a place, not a moment). Redirect to LOCATION mode.


---


## Step 3.1 — SCENE default (character + location composite)


### Frame and composition


- **Framing:** Determined by the scene — wide establishing, medium two-shot, tight character-in-environment, over-the-shoulder, etc. Discuss framing with the user during the pre-prompt check.
- **Composition:** Real cinematographer logic — leading lines, depth in foreground/midground/background, shallow depth of field on character, environmental detail in soft focus behind, rule-of-thirds or center-locked depending on energy.
- **Do not write aspect ratios into the prompt** — the user sets aspect in the Higgsfield UI (typically 21:9 or 2.39:1 for cinematic scenes).


### Inline repetition of locked specs


Even though the skill carries session memory of the locked CHARACTER and LOCATION, Higgsfield does not. So every SCENE prompt must repeat the full locked specs inline — the character description and the location description go into the prompt body in full.


This is the only mode where the skill explicitly re-states specs from earlier in the conversation. CHARACTER and LOCATION default prompts don't need this because they're each describing a single asset; SCENE prompts combine two locked assets and need both spelled out for Higgsfield to render them together.


---


## Step 3.2 — Camera grammar (the five cinema modes)


Every SCENE prompt picks one of five cinema modes based on scene type. Pull the matching camera/lens/filtration/grade language into the prompt body.


| If the scene is... | Cinema mode | Camera language to bake in |
|---|---|---|
| Real-world dramatic (street, kitchen, car, bar, interior, exterior location) | **M1 — Narrative** | ARRI Alexa 35 + Panavision Ultra Vintage anamorphic [40/55/75/100mm] T2.3, Tiffen Black Pro-Mist 1/4, Kodak Vision3 250D film emulation, teal-amber color split, handheld realism, 35mm film grain |
| Studio / editorial / void / clean set / fashion film | **M2 — Studio / Editorial** | ARRI Alexa Mini LF + Cooke S4/i spherical [32/50/75/100mm] T2, Tiffen Black Pro-Mist 1/2, Glimmerglass on chrome/rhinestone surfaces, saturated editorial grade, warm-retained blacks, Cooke skin warmth |
| Action / combat / chase / high-energy physical | **M3 — Action / Combat** | ARRI Alexa 35 + Panavision Ultra Vintage anamorphic [40/55/75/100mm] T2.3, Tiffen Black Pro-Mist 1/4, Kodak Vision3 250D, gritty documentary-meets-cinema aesthetic, dusty atmospheric haze, 800 ASA grain |
| Performance / concert / stage / pit | **M4 — Performance / Concert** | ARRI Alexa 35 + Panavision Ultra Vintage anamorphic [40/55/75/100mm] T2.3, Tiffen Black Pro-Mist 1/4, Kodak Vision3 250D, desaturated cool tones with warm bloom, stage-lighting color cast, heavy haze, sweat sheen on skin |
| Atmospheric / empty / weather-driven moments (with sparse human presence) | **M5 — Atmospheric** | ARRI Alexa Mini LF + Panavision Ultra Vintage anamorphic [35→85mm] T2.3, Tiffen Black Pro-Mist 1/4, Kodak Vision3 250D 400 ASA, palette-driven, weathered material detail, strong negative space |


Default selection: when the user doesn't specify, pick the mode that best matches the scene type from the rows above. If two modes could fit (e.g., a stylized fashion film in a real location), ask which one the user wants.


---


## Step 3.3 — Multi-character blocking


When two or more characters share a frame:


### Rule 1 — Describe each character separately and completely


Use visual descriptors only (no names). Repeat each character's locked spec inline in the prompt — Higgsfield doesn't track session memory the way this skill does.


Example: "The rose-pink haired woman wears a cropped white ribbed tank, light-wash baggy cargos, tan suede work boots, and a silver hip chain. The man in the long charcoal wool coat wears black wide-leg trousers and black leather Chelsea boots, with short dark hair brushed back."


### Rule 2 — State blocking explicitly


Position relative to camera and to each other.


Example: "The rose-pink haired woman stands center-frame, weight on left hip, facing camera. The man in the charcoal coat stands behind her left shoulder, body angled 30 degrees away from camera, looking at her."


### Rule 3 — Pick a coverage convention


Standard options:


- **Two-shot** — both characters in frame, roughly equal weight, often medium framing
- **Over-the-shoulder (OTS)** — camera behind one character (their shoulder soft in foreground), looking at the other character
- **Three-shot** — three characters in frame, usually one slightly forward of the other two
- **Group wide** — four or more characters, wide framing, blocking spread across the frame
- **Single in environment** — one character clearly the subject, others incidental in background


State which convention is being used.


### Rule 4 — State the focus plane


Who is sharp, who is soft? Default: lead character sharp, others in soft focus unless deep focus is requested.


Example: "Shallow depth of field — the rose-pink haired woman sharp at the focal plane, the man in the charcoal coat slightly soft."


---


## Step 3.4 — Canonical SCENE prompt structure


```
A cinematic anamorphic still photograph, the kind of frame a director of photography would grab on set between takes.


[Character block — for each character in frame: full visual descriptor including hair, makeup, full wardrobe, jewelry, body markers, current pose, current action, current expression. If multiple characters, describe each separately and state their blocking relative to camera and to each other].


[Environment block — location in full detail, repeating the locked location spec inline: architecture, materials, set dressing, lighting register, time of day, weather, atmosphere, palette. Note any active environment elements relevant to the moment — practical light on, fan running, rain on the window, etc.].


[Camera/lens/filtration/grade language pulled from the matching cinema mode]. [Framing — wide establishing / medium two-shot / over-the-shoulder / tight character-in-environment / etc.]. [Depth of field and focus plane — who is sharp, what is soft].


[The locked photoreal stack — human variant from SKILL.md].
```


---


## Step 3.5 — SCENE options (request-gated)


### Option A — Insert / cutaway shot


A detail shot from the same scene that an editor would cut to between wider beats. Examples: character's hands holding something, a prop on a table the character was just looking at, a sign on the wall, feet walking, a clock face, a letter being read.


**Key constraints:**


- Inherits the same location and cinema mode as the scene it's cut from
- Tight framing, single subject of focus
- Lighting and palette match the parent scene exactly (cuts together cleanly with the wider shot)
- If a character body part is in frame (hand, feet, etc.), it must match the locked CHARACTER spec — same skin tone, same wardrobe at the edge of frame, same jewelry


**Prompt structure:**


```
A cinematic anamorphic still photograph, an insert detail shot from the same scene as [brief reference to the parent scene moment].


[Tight subject description — the specific element in frame: prop, body part, sign, surface, etc. — with the locked CHARACTER spec applied if a body part is visible, with the locked LOCATION spec applied to the surrounding context]. [Lighting matching the parent scene exactly — same source, same direction, same color temperature]. [Time of day and weather matching the parent scene].


[Camera/lens/filtration/grade language — same cinema mode as the parent scene]. Tight insert framing. Shallow depth of field with the subject sharp and the surrounding context soft.


[The locked photoreal stack — human variant if a body part is in frame, environment variant if not].
```


### Option B — Alternate angle of the same scene


The same scene moment, different camera position. Used for editorial coverage so the user has multiple angles to cut between.


**Key constraints:**


- Identical characters, identical blocking, identical action moment, identical lighting
- Only the camera position changes — wide to medium to close-up, or front to reverse, or eye-level to low angle
- Cinema mode stays locked across all coverage angles of the same scene
- Wardrobe, hair, makeup, location, time of day, weather all locked


**Standard coverage progression (for reference, build whichever the user asks for):**


- **Master / wide** — full scene readable, all characters in frame, environment dominant
- **Medium** — characters waist-up or knees-up, environment context still readable
- **Close-up** — single character, head-and-shoulders, environment soft in background
- **Over-the-shoulder** — camera behind one character looking at the other
- **Reverse OTS** — camera flipped, looking back at the first character
- **Insert detail** — see Option A


**Prompt structure:** SCENE default structure with the framing and camera position lines rewritten for the new angle. Character block, environment block, lighting, time of day, weather, cinema mode all stay identical to the parent scene.


When delivering multiple alternate angles in one batch, run the pre-prompt confirmation once covering the full coverage set, then deliver each angle in its own fenced code block, sequentially labeled (e.g., "Master," "Medium," "Close-up").
