# Spacehands v4: the quality bar

13 Dec 2026. Tim: our art is still rudimentary next to Starbound. Starbound is the bar for **level of detail, character and care**, not a style to copy. This pass covers backgrounds (ship interiors, stations, the Brassmoor venues) and characters; puzzles come after. Codex (gpt-6.3-astra) wrote the analysis below from reference screenshots; Claude added the measurements and reviews against this checklist.

References were studied, not copied, and are **not in the repo** (copyright). They live on Tim's Mac in `~/code/spacehands-refs/starbound/` with `sources.txt`: the Steam store screenshots (app 211820), and starbounder.org images of the player ships, the Outpost, the Ark and a station corridor.

## 0. Measured gap (tools/art_src/v4/metrics.py)

`edge%` is the share of pixels that differ from their right or lower neighbour (detail density); `flat` is the largest single-colour region; `flat>64` counts single-colour regions bigger than an 8×8 tile. Starbound crops are 1× Outpost interiors; their colour counts are inflated by its smooth lighting, which we do not copy.

| Picture | size | edge% | largest flat | flat>64 |
|---|---|---|---|---|
| Starbound Outpost office | 216×216 | 56 | 2584 px (5.5%) | 31 |
| Starbound Outpost bay | 216×216 | 59 | 968 px (2.1%) | 42 |
| Starbound Outpost corridor | 216×104 | 65 | 148 px (0.7%) | 8 |
| v3 workshop | 216×104 | 49 | 1765 px (7.9%) | 75 |
| v3 Noodle Bar | 216×264 | 29 | 4254 px (7.5%) | 143 |
| v3 Docks | 216×264 | 27 | 7999 px (14.0%) | 103 |
| v3 Freight Exchange | 216×264 | 34 | 4095 px (7.2%) | 123 |

**Numeric targets for v4 paintings** (excluding sky/space and glass): edge% **≥ 45** for interiors, largest flat region **≤ 3%** of the picture, flat>64 **≤ 50** per 216×264 painting. These catch "big flat areas", not care itself; the checklist below is the real test.

## 1. What makes Starbound read as high-care

**Characters.** The five party characters are approximately 12–15 × 30–33 native pixels, accounting for both screenshot scaling and crop enlargement. Heads occupy roughly a third of their height. A single dark eye pixel suffices because the fringe, ear, jaw, neck and expression carry the face. The blue jacket has three blues, separate lapels, a white undershirt, shaded cuffs and a waistband. Even the two-row sneakers distinguish upper, toe and sole.

**Prop construction.** The Outpost tech console is approximately 37×47 px including its beacon. It contains a recessed sign, two displays, switches, a sloping keyboard, side casing and plinth. Its casing has roughly four main values before lighting. The 7×4 px beacon alone uses four colours. Detail survives down to individual components.

**Edges and depth.** Character contours follow local material colours and sometimes disappear into lit edges. Machines use dark 1 px recesses paired with bright bevels. Architecture uses thicker, nested borders at structural joints. Background panels have much quieter seams. In the tech crop, a sampled bare wall spans roughly 24–36 on a 0–255 greyscale, while the console spans 9–230. Saturated cyan and red belong to functioning equipment.

**Lighting.** Ceiling fixtures illuminate the surfaces beneath them. The hologram casts blue across its bay, the terminal warms its surroundings, and the cavity beneath both nearly disappears. Several independent light sources coexist without flattening the room.

**Density and material.** A roughly 180 px-wide Outpost office contains about ten recognisable furnishings and fixtures, including paired workstations, seating, plant, drawers and lamps. The ship cutaway adds personal belongings, greenery and mismatched furniture. Doors have tracks, seals, recessed plates and hazard markings. Pipes have collars. Grime accumulates at joints. The hidden bedroom tells a complete story with very few objects.

**Implied life.** Fan blades, illuminated indicators, steam, sleeping marks and a technician holding a tablet suggest movement and ongoing work even in stills.

## 2. Where v3 falls short

| Area | Spacehands v3 |
|---|---|
| Crew | Scale is already right. The ten sample figures measure 32–37 px including outlines and headwear. Their shared straight-legged stance, cylindrical sleeves and nearly identical boots make them feel assembled from the same mannequin. |
| Construction | The 26×46 breaker cabinet approaches the reference's complexity. The 12×8 toolbox, 11×7 vice and 5×7 noodle jars remain diagrammatic. The vice lacks a readable jaw or screw. |
| Edges | Crew receive an almost continuous generated outline. Props often switch directly from a bright face to the wall. The cabinet, bench and floor occupy insufficiently distinct depths. |
| Lighting | The workshop lamp produces a convincing pool, but the crew receive little local colour. The noodle bar's broad mauve patches stop abruptly behind its furnishings. |
| Density | Sixteen evenly spaced jars express less individuality than three different containers beside a stained recipe card. Freight stacks and dock supports repeat similarly. |
| Texture | The noodle bar contains a 25×25 uninterrupted mauve patch. Counter panels, tug plating and dock walls lack evidence of fastening, repairs or handling. |
| Life | Walking, blinking, reaching and the fan are good foundations. Most possessions and machinery reveal little about their owners or current activity. |

## 3. Spacehands v4 acceptance checklist

Review at native 1× and nearest-neighbour 4×. Count within the visible 180 px width, excluding UI.

### Rooms and stations

- [ ] **10–16 distinct props** per full workshop, 14–22 per venue. Count identical repeated sets once. Include 2–3 major fixtures (24–56 px), 4–7 medium objects (10–23 px) and 4–8 small belongings (4–9 px), measured along their longest dimension.
- [ ] Every major machine has ≥5 readable components, a mounting method, a control and a visible connection to the ship.
- [ ] Four shades per principal material, three on medium props, two on tiny details. Give metal a narrow glint, cloth a broad fold and enamel a chipped edge.
- [ ] No uninterrupted 16×16 solid patch on working surfaces or machinery. Allow 24×24 on quiet walls. Exempt space, glass and deliberate negative space. Place wear at handles, feet, seams and leaks.
- [ ] At least three meaningful overlaps, including one furnishing projecting onto the walking plane. Retain 14–16 px deck depth, converging seams and contact shadows.
- [ ] Keep distant structures within two adjacent value steps, shell predominantly NIGHT–SLATE, raised structure STEEL–HAZE, working props full ramps. Foreground predominantly VOID–DUSK, ≤10% coverage. Check separation in greyscale.
- [ ] **2–4 emissive groups** per occupied room. One dominant light affects wall, floor, equipment and any nearby crew. Use two solid spill bands and a 1–4 px hot core.
- [ ] Three signs of recent use and two plausible motion cues per room. A half-open lunch tin, borrowed spanner and patched hose beat another decorative vent.

### Crew

- [ ] Keep **32×40 cells**, anchor (16,39), soles on row 38. Preserve the 30 px body and 12×11 head.
- [ ] Near eye 2×2, far eye 1×2, 2 px mouth, distinct ear and jaw shadow. Hair has 3–5 directional clusters and ≥3 shades where visible.
- [ ] Hands occupy 3×3 to 4×4 px with thumb, cuff and shadow. Boots have a separate 1 px sole, projecting toe and heel break.
- [ ] Each outfit has two fold clusters, a fastening and a distinctive hem or collar. Break or lighten 1 px material outlines at lit edges.
- [ ] Ship ≥10 outfit cuts, 12 hairstyles, 8 skin ramps and 4 distinct body silhouettes. A five-person lineup remains distinguishable as solid silhouettes.
- [ ] Inspect idle, breathe, four walk poses, reach, press and blink on the PNG sheet. Verify hand contact and planted soles.

**Hard constraints.** Spacehands 96 only, 24 four-step ramps, no alpha blending, no mixels, integer scaling. Aim for 25–35 colours per room and roughly 20 per person. Verify both phone extremes, including the 64 px workshop crop.

## 4. What NOT to take from Starbound

Leave behind its near-black industrial dominance, pervasive hazard striping, cold fluorescent atmosphere, specific machinery designs and flat side-on floors. Preserve Spacehands' brass fittings, deep navy hulls, enamel cabinets, curved station architecture and warm pools of light.

Keep the Puzzle Pirates sociability. A player should recognise their shipmate across the room, see what they were fixing, and suspect who left the noodles on the bench.

## 5. v4 pass: results (13 Dec 2026)

Codex (gpt-6.3-astra) drew everything below; Claude reviewed it against this checklist, and Codex revised it twice (crew: cloth noise and mouths; Docks and Freight: the lattice texture flattened the value hierarchy and lost the sense of scale).

- **Crew v4** (`tools/art_src/v4/chars.py` → `game/art/chars/crew.json`): new faces, hair clusters, hands with thumbs, soled boots, folds, fastenings and collars. Options are appended so saved looks keep their meaning: 8 skin ramps, 14 hair colours, 12 hairstyles, 10 outfit cuts, 16 cloth colours, and 4 body shapes (a new `body` key; the default is the old build). Sheets: `docs/art/v4/crew_sheet.png`, `docs/art/v4/crew_before_after.png`.
- **Robots** (code name `robot`, `tools/art_src/v4/robot.py`): a Crew look `{"kind": "robot", "variant": n}` with 8 variants in 4 silhouettes and every crew frame. `Crew.robot_look(seat)` is deterministic; `Crew.random_robot(rng)`; works with `RoomView.add_figure`. Preview: `docs/art/v4/robot_workshop.png`.
- **Backgrounds** (`tools/art_src/v4/rooms.py`, `tools/art_src/v4/venues.py`): workshop (lit, dark, fg and fan), upper deck, hull top and the three Brassmoor venues. Same files, sizes, feet, lanes and contracts. Sheets: `docs/art/v4/rooms_before_after.png`, and in game at 195×422: `docs/art/v4/ingame.png`.

| Painting | edge% | largest flat | flat>64 |
|---|---|---|---|
| Workshop | 79 | 1.7% | 48 |
| Upper deck | 79 | 1.5% | 22 |
| Noodle Bar | 73 (79 above the band) | band only | 51 |
| Docks | 50 (55 above the band) | band only | 104 |
| Freight Exchange | 55 (60 above the band) | band only | 116 |

The venues' largest flat region is the calm button band (y 240–263), which is meant to be flat. The Docks and Freight Exchange deliberately sit near Starbound's 55–65% edge density, with quiet far structure, rather than the first pass's 73–81%. **Lesson:** the metrics are a floor, not a goal. Above about 70%, a big hall turns to noise; value hierarchy and one focal point per scene matter more.

**Not done yet:** lamp spill onto live crew in rooms (needs RoomView code), and robots on the aboard screen (to be wired after the robot-crews change lands).
