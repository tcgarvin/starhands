# Spacehands art direction v3: depth

13 Dec 2026. Claude and Codex, from Tim's feedback that the game looked "very, very flat": too right-angled, too boxy, characters too small, scenes too short. v3 keeps v2's "inhabited machine" (docs/art-direction-v2.md) and every pixel rule from v1 (one grid, integer scaling, Spacehands 40 only, no alpha, no mixels). It changes how space, light and people are drawn.

**Sentence:** look through the open side of a working ship, and you should be able to imagine stepping onto the deck, walking behind someone, and leaning on the machinery.

Spend the new pixels on **volume, overlap, atmosphere and people**, in that order.

Generators: `tools/art_src/v3/` (`canvas.py` primitives, `rooms.py` paintings, `chars.py` crew). Runtime: `game/ui/crew.gd`, `sprite_view.gd`, `room_view.gd`. Comparison images: `docs/art/v3/`.

## 1. Numbers

| Thing | v2 | v3 |
|---|---|---|
| Default scene height (`RoomView.SCENE_H`) | 128 | **176** |
| Brassmoor painting | 216×128 | **216×192** (port screen owns its height: 160 on 180×320, 192 on tall phones; keep the concourse and people in the lower 150) |
| Aboard stack | hull 16 + deck 48 + workshop 64 | **hull 16 + upper deck 56 + workshop 104 = 176** |
| Painting width | 216 (180 design + 18 bleed each side) | same |
| Crew cell | 9×12 microsprite | **32×40, anchor (16, 39)**, soles on row 38 |
| Standing body | 12 px | **30 px** crown to sole (hair and hats up to 34) |
| Workshop floor | flat strip | walking surface y 80–94, feet **y 91** |
| Upper deck floor | | y 38–47, feet **y 46** (−10 in workshop coordinates) |
| Brassmoor floor | | y 112–127, feet 118–124 |

Why 176 and not 192 for the default: on an iPhone 14 (195×422 logical) 176 leaves 246 px for the port and aboard controls; 192 squeezes the berths board to three rows. Electrical keeps its 256 px machine, so its room is whatever is left (166 on iPhone 14, 64 on a 320-tall phone): the workshop keeps all its action in local y 40–103 so the shortest crop still shows the player at the cabinet.

Why Starbound size: Tim asked for it and it survived the test. A 30 px figure in a 104 px workshop takes 29% of the room height, about what Starbound's 3.5–4 tile people take of a room. Faces (sclera + pupil), hands and garments read at 1×. Four figures fit in the workshop without merging. We did not need to shrink.

## 2. Space: one-point perspective inside a cutaway

- Shallow one-point perspective. Verticals stay vertical, deck edges horizontal. Vanishing point at the room's horizontal centre, about 60 px above the floor (workshop VP (108, 30)).
- **Walking surfaces are 14–16 px deep** (10 on minor decks), lightening in bands toward the viewer, with plate seams converging on the VP and cross seams spreading apart toward the front.
- Every deck ends in a **front lip**: 1 px lit edge (HAZE), 1 px STEEL, 2 px SLATE face, then a dark services band (VOID, a conduit) — the cut through the ship.
- Ceilings show 5–9 px of underside with converging seams and a lit fascia.
- Objects below eye level show their **top plane** (3–5 px, one step lighter, lit edge) and, where the VP allows, a **side return** 2–3 px (left of the VP you see right sides; right of it, left sides).
- Side walls appear only as a few px at the extreme edges (bleed).

## 3. Shape: one curve, one diagonal, one overlap per room

Chamfering everything just makes another kind of box. Instead, every room gets:

- **one dominant curve**: a big porthole, a vaulted roof, structural ribs whose tops sweep into the ceiling with a radius-9–20 knee, a sweeping pipe elbow;
- **one diagonal**: a cable across the floor, a hanging chain, the perspective of the floor itself;
- **one meaningful overlap**: a pipe behind the fan housing, a coat hung on a rib, a ladder running through the deck.

| Feature | Construction |
|---|---|
| Small corners (< 8 px objects) | square, or 1 px cut |
| Cabinets, crates, doorways | 2–5 px chamfer or radius 2–3 |
| Pressure doors, capsule bunks | radius 5–9 |
| Structural ribs | 8 px banded column, knee radius 9–20 |
| Pipes | 5–7 px diameter, bands across the diameter, elbows radius 6–12 drawn as continuous bends |
| Windows | round or round-headed, radius 8–16 |

Square welded construction stays elsewhere: it's still a machine.

## 4. Light

- **Key from the upper left** (about 10 o'clock) for rooms. Lit edges top and left, shadow planes bottom and right, cast shadows down-right.
- **Characters carry their own light**: key from the side they face. They are simply mirrored when they turn (as Starbound does); no per-facing shading. The room's light still wins: in an unlit room every material on a person drops one ramp step, `Pal.darker` (eyes keep their whites) until the power comes back (`SpriteView.dim`).
- **Cylinders** get asymmetric bands, never concentric pillow highlights: an elbow reads `RUST COPPER GOLD BRASS RUST`; a rib `HAZE STEEL STEEL SLATE SLATE DUSK NIGHT VOID`.
- **Ambient occlusion**: one darker step (the `DOWN` ramp in `canvas.py`) in every inside corner (ceiling/wall, wall/floor), 1 px under fittings, 2–3 px under furniture. Reserve VOID for genuinely deep gaps.
- **People get contact shadows**: RoomView darkens the floor one step in a flattened 10–14×3 patch under each pair of boots, read from the painting so it stays on palette.
- **Lamps**: 2–4 px CREAM/BONE core under a banded shade; the wall it strikes is relit in **two solid bands** (outer: the `WARM` table, e.g. DUSK→MAUVE, SLATE→MAUVE, STEEL→SIENNA; inner: one step brighter); an **elliptical floor pool** about 48×12 outer, 28×7 inner. No triangular beams, no checkerboard dither.
- Glows (beacons, guide lights) are a core pixel plus 1–2 solid palette rings.

### Lit vs needs-work: the shared material treatment

Tim's rule for the Shunt grid (and for anything that can be "working" or "needs work"): only two states.

| State | Treatment | Example ramp |
|---|---|---|
| **Lit / healthy** | sits in a warm light pool: the surface around it relit with the `WARM` table, full material ramp on the object, one lit highlight pixel on its upper-left, a CREAM/GOLD contact under it | well SOOT→`UMBER`/`ESPRESSO`, part at its own ramp, highlight CREAM or its lightest step |
| **Unlit / needs work** | shifted **down 1–2 ramp steps toward cool** (`Pal.darker`, then `Pal.cooler`; see §12), **no highlight**, no warm contact; silhouette and identity colour kept so it still reads | well NIGHT/VOID, part `Pal.step(n, -2)`: each component stays inside its own ramp (ORANGE→EMBER, CYAN→TEAL, GREEN→PINE, RED→WINE, YELLOW→MUSTARD, BLUE→ABYSS, VIOLET→GRAPE) |

The difference must read in greyscale at 1×. The workshop uses the same pair: `workshop_lit` vs `workshop_dark` (everything one `DOWN` step, lamp off, fault lamps red), revealed in 8 px bands as the shift restores power.

## 5. Atmosphere and layers

| Plane | Values | Notes |
|---|---|---|
| Distant (ring, other ships, space) | STEEL, HAZE, occasional MIST on VOID | no black contours, low contrast |
| Behind glass | SLATE–HAZE | |
| Interior shell | NIGHT–STEEL (PLUM–MAUVE for living quarters) | |
| People and working props | full ramps | the most contrast and colour in the scene |
| Foreground | VOID, SOOT, NIGHT, a DUSK rim | ≤ 10% of the picture, enters 8–14 px from an edge, never over faces or working hands |

Foregrounds are separate `<room>_fg.png` layers that RoomView draws **over** the people.

## 6. Crew (game/ui/crew.gd, tools/art_src/v3/chars.py)

- 3/4 view facing right, mirrored to face left. 32×40 cell, anchor (16, 39) = the row under the soles.
- Head 12×11 (big, Starbound-ish), neck 2, torso 9 rows with belt, legs 6, boots 3 (5 long, toe forward).
- Near eye 2×2 (BONE sclera + VOID pupil), far eye 1×2; brows in the hair colour; 2 px mouth; nose a single light pixel on the profile.
- Hands 3×3 with a darker cuff row; the resting hand overlaps the trousers.
- Selective 1 px outline: every empty pixel touching the figure takes the **darkest step of the material it touches** (skin outline CHESTNUT/ESPRESSO, hair outline its own dark, and so on), never flat black.
- Materials are slots with 4-step ramps `[outline, shadow, base, light]` from Spacehands 40: 5 skins, 8 hair colours, 8 cloth colours, 4 trouser colours, fixed boots/belt/metal/lens/trim.
- Layers, back to front: back hair → far arm → legs and boots → torso → garment overlay → neck/head/face → beard → front hair → hat → near arm (apron over it).
- Options: hair `crop swept long tail bun bald curls`; outfit `jacket overalls coat vest apron jumpsuit`; beard `none stubble moustache beard`; hat `none cap goggles beanie hardhat headset`.
- Frames: idle, breathe (shoulders and chest 1 px; the head stays), walk ×4 (110 ms; passing frames lift the trailing boot 2 px), reach, press; blink is an overlay (about every 2–5 s, 120 ms). SpriteView actions: `idle`, `walk`, `work`.
- Old v2 looks (`{skin, hair, style, outfit}` numbers) map onto v3 in `Crew.normalize`.
- Always 1×. The sign-on figure stands at 1× on a small deck plate rather than being blown up 3–4×: one pixel grid.

## 7. UI frames

Modest. `PixelPanel` gets 2 px clipped corners, a lit top edge and a 1 px VOID underside. `PixelButton` gets a 2 px underside that collapses to 1 px while held. Cards, rows, labels and separators stay flat: printed on their parent surface. One hero machine per screen still gets the heavy frame.

## 8. Acceptance tests

1. **Greyscale at 1×**: distant view, room, crew and foreground separate; you can say where each person stands.
2. **The crew don't overwhelm the ship**: four aboard figures fit without merging silhouettes or hiding the fan, cabinet and window; the same worker is recognisable on every screen.
3. **Cropping**: 180×320, 195×422 and 216 wide, dark and lit; faces, hands and boot contact intact; palette lint passes.
4. Cover the caption: Brassmoor is still Brassmoor (ring, noodle counter, clock, freight, the tug in its berth).

## 9. Where Codex and Claude differed

- **Mirroring**: Codex first wanted shade slots corrected after mirroring; Claude argued for self-lit figures that simply mirror. Codex agreed.
- **Eyes**: Codex proposed a 3×2 near eye; the 2×2 draft read better and Codex agreed.
- **Room depth**: Claude proposed chamfering corners everywhere; Codex argued that just makes another kind of box and proposed the curve/diagonal/overlap rule and deeper (14–16 px) floors. Adopted.
- **Sign-on portrait**: Claude kept a 3× portrait at first; Codex held to one pixel grid. Adopted: 1× on a deck plate.
- **Title key art**: both agreed to leave the ship painting for a later pass.
- **Priorities**: Codex would give people equal billing with volume, and warns the curve/diagonal/overlap rule is a diagnostic, not a stopping point: a room can pass it and still feel shallow.

## 10. Next pass (Codex's final review)

v3 "mostly solves" flat and right-angled and solves character size and scene height; lock the crew scale, grid, scene heights and palette. Next, in order:

1. **Light on people**: done for dark/lit; next, warm the crown, shoulder and sleeve of anyone standing in a lamp pool.
2. **The workshop is still a display wall**: give the bench real projected depth, bring a stool or cart forward, let something hide the foot of a rib, so you could walk around something.
3. **Brassmoor's scale**: bring back a faint, enormous curved silhouette of the station, distant lights and a passing vessel through the tall windows, kept subordinate to the crowd.
4. The upper deck is still fairly orthogonal.

## 11. Brassmoor's venues (home view)

Each location shows three venues, each its own painting: Social = **Noodle Bar** (`brassmoor_noodles`), Ships = **Docks** (`brassmoor_docks`), Trade = **Freight Exchange** (`brassmoor_freight`), generated by `tools/art_src/v3/venues.py`. Paintings are never tappable.

- **216×264, bottom-anchored.** The bottom 160 px must compose on its own (180×320 phones show only that), so each venue's identity sits below y 104: the noodle counter, cook and low lamps; the tug in its berth with a nearer lit arc of the station; the price board. Taller phones add the ceiling, the round window, the great ring and gantry arch, the hall's windows.
- **y 240–263 is a calm backing band** (wood counter front, or a dark deck edge) under the three code-drawn nav buttons. Nothing important there.
- **Two human scales, kept apart by a rail.** The Noodle Bar is intimate: 32×40 crew on the floor (feet y 213–220), the cook baked in behind the counter. Docks and Freight are architectural: code-drawn crowd specks (about 3×6) walk lanes behind a rail; a few 32×40 people stand on a near observation deck (y 211–239) in front of it, so the size difference reads as distance.
- JSON beside each painting: `feet` [[x, y]] (x in the 180 design frame, y in the painting), `crowd` [[facing, action]] one per foot with the player first, `lanes` [[x0, x1, y]] speck walk lines (x in the 216 frame, y = the speck's feet).
- Sheet: `docs/art/v3/venues.png` (full painting, the 195×192 iPhone 14 scene, the 180×160 small-phone scene).

## 12. Palette: Spacehands 96

13 Dec 2026. The 40 colours ran out of steps: teal, green and purple had no middles, there was no neutral grey, lamp light looked the same on every material, and crew clothes reused wall colours. Spacehands 96 is **24 material ramps of 4** `[outline, shadow, base, light]`, the Starbound model. The 40 old colours keep their exact values (and their order in `Pal.ALL`), so no existing art changed; 56 colours are new. Swatches, step tables and a 40-vs-96 demo: `docs/art/v3/palette96.png` (drawn by `tools/art_src/v3/palette96.py`).

| Group | Ramps |
|---|---|
| Structure | NAVY (VOID–SLATE), STEEL (STEEL–PALE), IRON (SOOT, GUNMETAL, IRON, PEWTER), ASH (true neutral grey) |
| Warm materials | SAND (canvas, paper → BONE), BRASS (RUST–GOLD), FLAME (heat, lamp bands → CREAM), COCOA (leather, wood) |
| Skin | SHELL (fair), PEACH (warm), COCOA (brown), DEEP (deep; also dark wood and hair) |
| Cool and colour | PLUM, VIOLET, NEBULA (space haze, holograms), BLUE, ICE (windows, frost, screen glow), CYAN (teal paint, coolant), ENAMEL, GREEN, MOSS (olive drab), LIME (acid, alien growth), RED, NEON (magenta signage) |
| Shunt components | each identity colour now sits in a full ramp: VIOLET, BLUE, RED, GREEN, ORANGE (in FLAME), CYAN, YELLOW |

**One source.** `game/core/palette.gd` holds the colours and `RAMPS` (per ramp: its four colours, the colour one step past each end, and a warm and a cool partner ramp). `tools/art_src/v3/ramps.py` reads that same table; the Godot and Python step tables agree on all 96 colours × 4 steps (checked by diffing both), `test_kit.gd` checks the ramps, and art_lint checks against all 96.

**Step tables, generated, never hand-written:**
- `Pal.darker(n)` / `Pal.lighter(n)` / `Pal.step(n, k)`: along the ramp, then into the ramp's below/above colour (VOID is the floor). AO, contact shadows, dim people, unlit Shunt parts.
- `Pal.warmer(n)` / `Pal.cooler(n)`: across to the partner ramp at matching lightness, order kept (outline stays outline). Lamp pools and wall washes (`lighter` then `warmer`), window spill and night (`cooler`).
- `Pal.table(kind)` gives a whole `Color → Color` table for recolouring images; Python has `DARKER`, `LIGHTER`, `WARMER`, `COOLER` in `canvas.py`.
- RoomView contact shadows and crew dimming now use `Pal.darker`. The v3 paintings keep the frozen hand tables in `canvas.py` (`UP`, `DOWN`, `WARM`) so re-running them gives identical pictures.

**Still strict.** No transparency or blending in art: light, shadow, glow and fades in art are ramp steps. The only exception is a screen-wide fade (scene transitions), done in code over finished frames.

**Budgets stay small.** A palette of 96 is a vocabulary, not a licence: a crew member uses about 20 colours, a room about 25–35, an icon 3–6.

**Codex's review (applied):** warm partners for STEEL and PEACH moved to SAND (ASH flattened chrome, BRASS made skin metallic); INDIGO, GRAPE, MOCHA and ASH re-picked for contrast; ramp mapping keeps order so warmed ENAMEL keeps its outline and BRASS warms to ORANGE; demo redrawn from real material ramps instead of nearest-colour quantising, with a two-band wall wash, shown at 1× too. **Not applied:** swapping LIME for a "patina" teal ramp, because it would sit on top of ENAMEL and CYAN.

**Next:** give the crew generator new skin, hair and cloth options from these ramps (added at the end of each list so saved looks don't change), and use SAND/ASH/ICE when rooms are next repainted.
