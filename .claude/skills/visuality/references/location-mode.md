# LOCATION Mode — Reference


Load this file when the user is working in LOCATION mode. Contains the full lock workflow, the default wide-plate prompt structure, and the four request-gated options.


**Goal:** A locked photographic plate of an environment — no characters in frame. Once locked, this image anchors every scene set in that place.


---


## Step 2.0 — Is the location already built?


Before generating anything, decide: does the location already exist (user has a reference image), or are we developing it from scratch?


**If the location exists:** ask the user to drop the reference image(s). Study and lock per the reading-references rules in SKILL.md — place type, architecture, materials, set dressing, lighting register, time of day, atmosphere, palette. Mirror back the locked spec in plain language for confirmation.


**If the location is new:** free-form development. Let the user describe in their own words — type of place, era, mood, references, anything they have. Mirror back a locked spec covering:


- Place type (interior / exterior, room or environment category)
- Architecture and materials (walls, floor, ceiling, structural elements, fixtures)
- Set dressing and props (furniture, decor, signage, plants, vehicles, scattered objects)
- Default lighting register (source, direction, color temperature, intensity, shadow character)
- Default time of day (dawn / morning / midday / golden hour / twilight / night)
- Default weather (clear / overcast / rain / fog / snow)
- Atmosphere and palette (dominant and accent colors, mood, dust or haze)


Wait for confirmation. Iterate until the user says it's locked.


Once confirmed, this spec is the locked LOCATION for the rest of the session. Hold it in memory and use it to resolve back-references later ("the cafe," "that location," "it").


---


## Step 2.1 — LOCATION default (the locked wide plate)


This is the FIRST image generated for any new location. Single image, wide framing, no humans in frame, default time of day, default weather.


### Frame and composition


- **Framing:** Wide establishing shot. Camera positioned to read the whole space — architecture, materials, set dressing, light direction, atmosphere all visible. Eye-level by default. Do not write aspect ratios into the prompt — the user sets aspect in the Higgsfield UI (typically 16:9 or 21:9 for environment plates).
- **Composition:** Real cinematographer logic — leading lines, depth in foreground/midground/background, natural negative space, motivated lighting.
- **Lighting:** Determined by the place itself. If it's a sunlit kitchen, motivated by the window. If it's a noir alley, motivated by a streetlight. If it's a forest, motivated by sun through canopy. Never flat or ambient.


### Canonical LOCATION default prompt structure


```
A cinematic photograph of [place descriptor — interior / exterior, type of place, era, condition]. [Architecture and materials in full detail — walls, floor, ceiling, structural elements]. [Set dressing and props — furniture, decor, signage, scattered objects, vehicles, plants — everything that establishes the world]. [Lighting register — source, direction, color temperature, intensity, shadow character]. [Time of day and weather]. [Atmosphere — dust, haze, humidity, mood, palette].


Wide establishing framing at eye-level. Real cinematographer composition — leading lines, depth in foreground midground and background, motivated lighting, natural negative space. No people in frame.


[The locked photoreal stack — environment variant from SKILL.md].
```


---


## Step 2.2 — LOCATION options (request-gated)


All options below require a locked LOCATION base from Step 2.1. Never propose proactively.


### Option A — Multi-angle coverage


Same location, multiple camera positions. Use when the user wants to see the space from different angles for scene blocking or shot planning.


**Two delivery formats:**


- **Single 3×2 grid** (six angles in one frame, like the character 6-panel) — for compact reference
- **Series of separate prompts** (one full-resolution image per angle) — for production use


Ask the user which they want.


**Default angle set (vary on request):**


1. Wide establishing (default plate angle)
2. Reverse angle (camera flipped 180°)
3. High angle / overhead looking down
4. Low angle (camera close to floor looking up)
5. Detail medium (focused on a key area of the space — a corner, a doorway, a workstation)
6. Tight detail (texture, material, set dressing close-up)


**For grid delivery, prompt structure:**


```
A 6-panel location reference sheet arranged as a 3-column by 2-row grid in a single horizontal frame, separated by thin clean white gutters between panels. Each panel shows the same location — [full visual descriptor of the location including place type, architecture, materials, set dressing, lighting register, time of day, weather, atmosphere, palette].


Panel 1 (top-left): Wide establishing shot at eye-level, the whole space readable.
Panel 2 (top-center): Reverse angle, camera flipped 180 degrees from Panel 1.
Panel 3 (top-right): High angle looking down into the space.
Panel 4 (bottom-left): Low angle close to floor looking up.
Panel 5 (bottom-center): Detail medium framing on [specify key area — corner, doorway, workstation, etc.].
Panel 6 (bottom-right): Tight detail on [specify material or set dressing — wall texture, prop, sign, etc.].


Identical location identity locked across all six panels — same architecture, same materials, same set dressing, same lighting register, same time of day, same weather, same atmosphere in every cell. No people in frame in any panel.


[The locked photoreal stack — environment variant from SKILL.md].
```


**For separate prompts delivery:** Each angle gets its own full prompt using the LOCATION default structure with the framing line rewritten for that angle.


### Option B — Detail close-up


Same location, tight crop on a specific element — a doorway, a window, a piece of furniture, a wall texture, a prop, a sign. Use for insert shots and texture references. Single image per detail.


**Prompt structure:** LOCATION default structure with framing tightened to the specific element. Architecture, materials, set dressing context still readable in soft focus around the focal element.


```
A cinematic photograph of [tight description of the specific element — type, material, condition], in the context of [brief context — the location it sits within, just enough for atmosphere]. [Lighting on the element — source, direction, falloff]. [Time of day and weather context if visible].


Tight detail framing on [element], with [surrounding context elements] visible in soft focus around the subject. Shallow depth of field, subject sharp, environment soft. No people in frame.


[The locked photoreal stack — environment variant from SKILL.md].
```


### Option C — Time-of-day variant


Same location, same composition, same camera angle — different time of day. Used for cross-scene continuity planning or for showing the same place across a story timeline.


**Default variant set (each delivered as its own full prompt):**


- **Dawn / early morning** — low sun, long cool-warm shadows, soft pink-orange sky, low ambient light, fog or mist possible
- **Midday** — sun high, short hard shadows, neutral white-blue light, high ambient
- **Golden hour** — sun low and warm, long golden shadows, warm rim light on edges, deep blue shadows
- **Twilight / blue hour** — sun below horizon, cool blue ambient, practical lights starting to read, soft pink-purple sky
- **Night** — motivated by location's practical lights or moonlight, deep shadows, color cast from each light source visible


**Prompt structure:** LOCATION default structure with the lighting register, time of day, and atmosphere lines rewritten for the new hour. Architecture, materials, and set dressing stay locked.


Architecture description: same. Set dressing description: same. Only the lighting / time / atmosphere block changes.


### Option D — Weather variant


Same location, same composition, same time of day — different weather. Used for cross-scene continuity planning or for changing the mood of a place.


**Default variant set (each delivered as its own full prompt):**


- **Clear** — full sun or moon, sharp shadows, dry surfaces, low atmospheric particulate
- **Overcast** — diffused soft light from cloud cover, no hard shadows, slightly desaturated palette, even ambient
- **Rain** — active rain visible as streaks and drops, wet pavement and surfaces with specular reflections, atmospheric haze from spray, water pooling on horizontal surfaces, sound implied by movement of water
- **Fog / mist** — dense atmospheric particulate reducing visibility, background falling off into white or grey, foreground objects sharper than background, cool desaturated palette
- **Snow** — snow accumulation on horizontal surfaces, snow actively falling (light flurries to heavy), reduced contrast, cool white-blue palette, breath visible (if humans in frame — but this option is no-humans LOCATION mode)


**Prompt structure:** LOCATION default structure with atmosphere, surface conditions, and light quality lines rewritten. Architecture and set dressing stay locked; weather-affected elements (wet pavement, snow accumulation, fog density) adjust accordingly.
