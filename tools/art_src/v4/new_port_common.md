# Common brief for Astra: a new port, all of its art (15 Dec 2026)

You are the pixel artist; Claude reviews and wires, and writes no pixels. Tim asked tonight for the
map to grow to ten ports and for **all the art for the six new places**. Three artists (you, in
three separate runs) are painting two ports each at the same time, so stay inside your own files.

Read first, in this order:
1. `docs/art/locations.md`: the rules, the register, and the table **"The six of 15 Dec 2026"**.
   Your port's column there is the contract (kind, primary and secondary ramp, accent, shape
   family, key light, crowd, outside, venues, band skin). Note the bent rule: colour carries less
   at ten ports, so shape, light and value must carry more.
2. `docs/art/v4-quality-bar.md`: the checklist and numeric floors (and the lesson: above ~70% edge a
   room turns to noise; one focal point, a clear value hierarchy).
3. `docs/location-screens.md` (Layout): the small phone sees only y104..263 of a venue.
4. Your own precedents: `tools/art_src/v4/cinder.py` (+ `tools/art_src/v4/cinder/brief.md`,
   `brief_r1.md`, `astra_out.md`), `tools/art_src/v4/sunstead.py`, `tools/art_src/v4/kettle.py`,
   helpers in `tools/art_src/v4/venues.py` and `rooms.py` (import freely; **do not edit** them).
5. `game/core/palette.gd` (Spacehands 96 only), `docs/map10/README.md` (what the port makes).
6. Look at every existing venue painting in `game/art/rooms/` (brassmoor_*, kettle_*, sunstead_*,
   cinder_*) and every exterior `game/art/space/port_*.png` before you start: yours must be
   unmistakable next to all of them at a quarter size, and in greyscale.

## 1. Three venue paintings
All code in the new file named in your port brief (`tools/art_src/v4/<id>.py`); running
`python3 tools/art_src/v4/<id>.py` writes the three PNGs and their jsons into `game/art/rooms/`.
- 216x264 each, bottom anchored; rows 240..263 are the button band backing, painted by you in the
  port's band skin, calm and flat (code draws the buttons on it). Focal point between y104 and y240.
- Sibling json like the others: `feet` (in the 180-wide design frame, x offset 18), `crowd`
  ([facing, action], player first), `lanes` ([left, right, sole row] in the full painting), and
  `windows` if open space shows where real passing ships may be drawn (pure VOID sky, as
  cinder_mouth / brassmoor_docks).
- Sizes: the social venue is "full", the ships and trade venues "mixed" (as at the other ports).
- The ships venue's focal point is a ship of the player's family. Keep the Foundry livery
  recognisable (see how venues.py and cinder.py paint her; `game/art/ships/dray/nav.png`), lit
  by this port's own light. Lesson from Cinder: she must read as a spaceship, not a vehicle.
- 14-22 distinct props, 2-4 emissive groups, three signs of recent use, overlaps, contact shadows.
  People are drawn by code at the feet spots: imply them with belongings, don't paint figures.
- Any words with `letters()` from venues.py.

## 2. The port from space
`tools/art_src/space/port_<id>.txt` and `port_<id>_front.txt`, **256 wide x 224 tall**, same grid
format and letters as the other ports (`tools/art_src/space/key.txt` now has a letter for every
Spacehands 96 colour; **do not edit key.txt**). Read `tools/art_src/space/brief_big_common.md`,
`brief_big_wider.md` and `big_<id>_out.md` of the four existing ports: the same rules apply.
- The station is far bigger than the picture and never seen whole: berth face on the LEFT (x ~0-40),
  structure running off the top, bottom and right edges, never a rounded-off end. Columns past
  ~176 are seen only on wide screens: deeper structure, quieter than the face.
- **Five numbered berths** on the face: ours near the vertical middle (mouth centre y ~112),
  `# bay x y` + `# inside x` (inside = how far in her LEFT edge goes when docked; check the code
  convention in `game/ui/ship_view.gd`, BAYS), and four more `# berth x y` (mouth centre, where a
  moored ship's centre sits half in), about 34-44 px apart vertically. Each takes a 48x19 ship nose
  first (ships point right; dray 48x18, courser 38x14, cob 46x19). Leave berths EMPTY (the game
  draws real ships there) but make them look in use: numbers, guide lights, gear.
- Scale cues: 1-2 px windows in long rows, thin deck lines, many tiny varied details; the berth
  mouths are the only ship-sized things.
- Front layer: only what draws over a moored ship (near lips, clamps, arms of every berth).
- Check: `python3 tools/art_src/ships/grid.py tools/art_src/space port_<id> port_<id>_front` must
  say ok for both; LOOK at `tools/art_src/space/preview/port_<id>.png`. Then copy
  `preview/port_<id>_1x.png` and `preview/port_<id>_front_1x.png` to
  `game/art/space/port_<id>.png` and `port_<id>_front.png`. Render a check at 4x with a dray in
  our bay (docked pose) and a courser at one other berth, front layer over them, and look.

## 3. Motion for the exterior
Read `tools/art_src/motion/common_brief.md`, `brief_big_ports.md` and one of the existing port
folders (e.g. `tools/art_src/motion/port_cinder/` with props.json and astra_out.md). Make
`tools/art_src/motion/port_<id>/` (and `port_<id>_front/` only if a light on the front layer must
blink): every berth's guide lights pulse on a shared clock "<id>_bay", staggered a little; a few
small, rare signs of life deep in the structure in this port's character. Build with
`python3 tools/art_src/motion/motion.py build port_<id>` and fix every problem it prints.

## Checks before you finish
- `tools/art_lint.sh` passes (Spacehands 96 only, alpha fully on or off).
- `python3 tools/art_src/v4/metrics.py <png>` for each venue: edge% >= 45 above the band, largest
  flat <= 3% (band excepted), flat>64 around 50 or less.
- `python3 tools/art_src/v4/location_review.py <id>` writes `docs/art/<id>/review.png`: look at it.
  At a quarter size, could any of your venues be mistaken for another port's same slot? Does each
  match its own siblings more than its neighbours? If not, push further and redo.
- Do not touch: venues.py, rooms.py, key.txt, game code (.gd), `game/data/`, other ports' files, git.
  Do not commit.

When done, write `tools/art_src/v4/<id>/astra_out.md`: each painting's contents (props with sizes),
light sources, metrics table, the bay/inside/berth numbers, the motion props, and anything you'd
like Tim or Claude to look at. Keep your final message a short summary.
