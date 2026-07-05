# CHARACTER Mode — Reference


Load this file when the user is working in CHARACTER mode. Contains the full lock workflow, the default base prompt structure, and the six request-gated options.


**Goal:** A locked photographic reference of one character — face, body, wardrobe, hair, makeup, accessories — readable head-to-toe in a single image. Once locked, this image anchors every later shot of that character (multi-angle sheets, scenes, inserts, etc.).


---


## Step 1.0 — Is the character already built?


Before generating anything, decide: does the character already exist (user has a reference image), or are we developing them from scratch?


**If the character exists:** ask the user to drop the reference image(s). Study and lock per the reading-references rules in SKILL.md — face, bone structure, skin tone, hair color and texture, identity markers, body proportions. Mirror back the locked spec in plain language so the user can confirm or correct before any prompt is built. Wait for confirmation.


**If the character is new:** development is free-form. Let the user describe the character in their own words — vibe, era, role, energy, look, references, whatever they want to share. Listen. Then mirror back a locked spec in plain language covering:


- Approximate apparent build (described by build, not number — never an age)
- Face: bone structure, eye shape and color, brow shape, nose, lip shape, skin tone and finish
- Hair: color (every nuance), length, texture, style
- Body: build, proportions, posture, distinguishing markers
- Default makeup register (if any)
- Default expression and energy


Wait for confirmation or correction before generating any prompt. Iterate freely until the user says it's locked.


Once confirmed, this spec is the locked CHARACTER for the rest of the session. Hold it in memory and use it to resolve back-references later ("her," "the character," "the same girl").


---


## Step 1.1 — CHARACTER default (the locked base reference)


This is the FIRST image generated for any new character/outfit pairing. Single image, full-body, pure white seamless studio.


### Frame and composition


- **Framing:** Subject centered, weight shifted onto one hip in the cocked-hip model stance, body angled 15–30° from camera, chin slightly tucked or level, eyes to camera or slightly off-camera. Full-body default — shows the whole fit. Waist-up or head-to-shoulders only when the user asks. Do not write aspect ratios into the prompt — the user sets aspect in the Higgsfield UI.
- **Background:** Pure white seamless studio. Default and locked. No gradient, no grey, no warm beige unless the user specifically overrides.
- **Lighting:** Soft cinematic key from camera-left or camera-right with gentle fill, subtle rim light defining shoulder and hair separation. Three-point classical lighting register. Light-source motivated, never flat.


### Default expression


Model face-card neutral, subtle controlled, slight closed-lip smirk at most. Never teeth-showing smile unless the user specifically requests it.


### Canonical CHARACTER default prompt structure


```
[Visual descriptor of the character — hair, makeup, full wardrobe head-to-toe, jewelry, body markers, all extracted from references or locked from the development phase]. [Pose direction — body angle, weight distribution, hand position, expression].


Pure white seamless studio background. Soft cinematic key light from camera-left at 45 degrees with a gentle fill from camera-right, subtle rim light defining the shoulder and hair separation. Three-point classical portrait lighting. Full body framing.


[The locked photoreal stack — human variant from SKILL.md].
```


---


## Step 1.2 — CHARACTER options (request-gated)


All options below require a locked CHARACTER base from Step 1.1. Never propose proactively — only build when the user asks.


### Option A — 6-panel angle sheet


One 16:9 frame, 3×2 grid, same character from six angles. Single prompt, single image, six panels.


**Canonical layout (3×2 grid, top row left-to-right, bottom row left-to-right):**


1. **Top-left — Full body front:** straight-on neutral stance, full styling readable head-to-boots
2. **Top-center — Full body 3/4 turn:** body angled 30° from camera, weight on back hip
3. **Top-right — Full body back:** straight back view, hair fall, pant drape, accessory details from behind
4. **Bottom-left — Waist-up portrait:** head, shoulders, upper torso
5. **Bottom-center — Hands detail close-up:** both hands forward, ring stack, nail finish, any held prop
6. **Bottom-right — Face detail close-up:** tight crop from collarbone up, earrings, lips, skin texture, eyes


**Prompt structure:**


```
A 6-panel character reference sheet arranged as a 3-column by 2-row grid in a single horizontal frame, separated by thin clean white gutters between panels. Each panel shows the same single character — [full visual descriptor of the character including build, face, hair, makeup, full wardrobe head-to-toe, all accessories, jewelry, body markers].


Panel 1 (top-left): Full body front — straight-on neutral stance, full styling readable head-to-boots.
Panel 2 (top-center): Full body 3/4 turn — body angled 30 degrees from camera, weight on back hip.
Panel 3 (top-right): Full body back — straight back view, showing hair fall and full styling from behind.
Panel 4 (bottom-left): Waist-up portrait — head, shoulders, and upper torso framing.
Panel 5 (bottom-center): Hands detail close-up — both hands forward, showing rings, nails, and any held prop.
Panel 6 (bottom-right): Face detail close-up — tight crop from collarbone up, earrings, lips, skin texture, eyes.


Pure white seamless studio backdrop applied uniformly across all six panels. Soft three-point classical lighting — key from camera-left at 45 degrees, gentle fill from camera-right, subtle rim defining shoulder and hair separation — applied uniformly across all six panels. Sharp focus across every panel. Identical character identity locked across all six panels — same face, same skin, same hair, same wardrobe, same accessories, same proportions in every cell.


[The locked photoreal stack — human variant from SKILL.md].
```


**Variation rule:** If the user requests a different mix of panels (profile side, torso close-up showing midriff and tattoos, boot detail, back of head showing hair clip, etc.), swap them in by name but keep the 3×2 grid and the single-prompt format.


### Option B — Expression sheet


Same character, same wardrobe, same lighting — six different expressions in a 3×2 grid. Use when the user wants emotional range coverage for editing.


**Default expression set (vary on request):**
1. Neutral (default model face)
2. Closed-lip smirk
3. Eyes closed, lips relaxed (contemplative)
4. Looking off-frame, slight tension in brow
5. Slight open-mouth surprise (no teeth)
6. Soft genuine smile (no teeth unless requested)


**Prompt structure:** Same skeleton as the 6-panel angle sheet, but every panel is a tight head-and-shoulders portrait, and the variable is expression instead of angle. Identity, hair, wardrobe, accessories, lighting all stay locked across panels.


```
A 6-panel expression reference sheet arranged as a 3-column by 2-row grid in a single horizontal frame, separated by thin clean white gutters between panels. Each panel shows the same single character at head-and-shoulders framing — [full visual descriptor of the character including face, hair, makeup, visible wardrobe at the collar and shoulders, visible jewelry at the ears and collar].


Panel 1 (top-left): Neutral model face, lips closed and relaxed, eyes to camera.
Panel 2 (top-center): Closed-lip smirk, slight asymmetry in the mouth, eyes to camera with a touch of amusement.
Panel 3 (top-right): Eyes closed, lips relaxed, contemplative stillness.
Panel 4 (bottom-left): Looking off-frame to camera-left, slight tension in the brow.
Panel 5 (bottom-center): Slight open-mouth surprise, lips parted but teeth not visible, brows raised.
Panel 6 (bottom-right): Soft genuine smile, lips closed, eyes warm with crinkle at the corners.


Pure white seamless studio backdrop applied uniformly across all six panels. Soft three-point classical lighting applied uniformly. Identical character identity locked across all six panels — same face, same skin, same hair, same wardrobe, same accessories in every cell.


[The locked photoreal stack — human variant from SKILL.md].
```


### Option C — Pose sheet


Same character, same wardrobe, same lighting — six different full-body poses in a 3×2 grid. Use when the user needs body language coverage for staging scenes.


**Default pose set (vary on request):**
1. Neutral standing, cocked hip
2. Standing, both hands in pockets
3. Standing, arms crossed
4. Seated on the floor, one knee up
5. Walking toward camera mid-step
6. Standing, head turned away, profile silhouette


**Prompt structure:** Same skeleton as the 6-panel angle sheet, but every panel is full-body framing and the variable is pose. Identity and wardrobe stay locked.


### Option D — Wardrobe variant


Same character (face, hair, body locked) — new outfit head-to-toe on white seamless studio. Treated as a new CHARACTER base prompt with the wardrobe spec swapped.


Run a full pre-prompt check (new outfit = load-bearing change). After the user confirms, deliver the prompt using the CHARACTER default structure with the new wardrobe spec inline.


When the user wants multiple wardrobe variants for the same character, build them one at a time — each is its own locked base.


### Option E — Hair / makeup variant


Same character (face, body, wardrobe locked) — new hair style and/or new makeup. Used for time-jump shots, transformations, getting-ready beats.


Run a full pre-prompt check (load-bearing change). Deliver the prompt using the CHARACTER default structure with the new hair/makeup spec inline.


### Option F — Detail close-up


Same character, tight crop. Three default variants:


- **Face / chest-up portrait** — shoulders up, classical beauty lighting, maximum face and skin fidelity
- **Hands close-up** — both hands in frame, rings, nails, prop in hand if relevant
- **Accessory / jewelry close-up** — tight on a specific piece (earring, necklace, ring, hair clip, etc.)


For face/chest-up, lighting shifts from three-point cinema to classical beauty:


```
Classical beauty lighting — soft key from slightly above and camera-left at 35 degrees, soft fill at chest level from camera-right, subtle hair light behind defining the crown, soft underlight bounce lifting the eye sockets.
```


And the photoreal stack gets the **face-fidelity boost** line appended (see SKILL.md for the canonical text).


**Canonical face/chest-up close-up structure:**


```
[Visual descriptor of the character — hair, makeup, wardrobe visible in frame from the chest up, jewelry visible at collar and ears, eye color and detail, lip detail, skin finish]. [Pose direction — head angle, shoulder angle, expression register].


Pure white seamless studio background. Classical beauty lighting — soft key from slightly above and camera-left at 35 degrees, soft fill at chest level from camera-right, subtle hair light behind defining the crown, soft underlight bounce lifting the eye sockets. Chest-up portrait framing.


[The locked photoreal stack — human variant from SKILL.md, with the face-fidelity boost line appended].
```


For hands or accessory close-ups, lighting stays soft and product-photography-clean — soft key slightly above the subject, soft fill, no harsh shadows. Frame tight on the subject (both hands, single piece of jewelry, etc.) with the rest of the body soft or out of frame.
