# Ship art protocol: hand-drawn hulls with Astra

Draft, 13 Dec 2026. Tim: the blueprint-generated tug was "too procedural; I'd rather have everything done by hand." This protocol replaces the generated views. Astra (Codex, gpt-6.3-astra) draws every pixel. Claude writes no pixels: Claude keeps the tooling that renders, measures and checks, and reviews each stage against the quality bar (`docs/art/v4-quality-bar.md`).

## The rule

Every view is a hand-placed pixel grid, one character per pixel, in the Spacehands 96 palette. There is no shading code, no generated plating, no noise, and no scaling from another view. When a smaller version is needed (the NAV sprite), Astra redraws it at that size.

## Files

One folder per hull: `art_src/ships/<hull>/`

| File | What it is |
|---|---|
| `hull.md` | A short brief: family, size, role, three signature features, paint. Tim or Claude writes it; Astra may push back. |
| `key.txt` | The letter-to-palette map for this hull. It starts from the shared `INK` map in `tools/art_src/v4/rooms.py`, and Astra may add letters. `.` is transparent. |
| `top.txt` | Stage 1 |
| `side.txt` | Stage 2 |
| `front.txt`, `rear.txt` | Stage 3 |
| `top_rooms.txt`, `side_rooms.txt` | Stage 4: the room layers |
| `plan.txt` | Stage 4: the roof-off interior, drawn over the top view's hull |
| `nav.txt` | Stage 5: the small NAV sprite |

Each grid file has a one-line header (`w h`), then `h` rows of `w` characters. Spaces are ignored, so Astra can break each row into groups of 8 to keep count. The checker reports any row whose width is wrong, with its line number and actual width, and the 4× preview has a numbered ruler.

Orientation is fixed. Fore is to the right in `top` and `side`. `top` has port at the top. `side` shows the port flank. `front` is seen from ahead of the bow, so port is on the viewer's right. `rear` is seen from behind, so port is on the left.

`landmarks.txt` is the one shared list of anchors, a handful per hull: bow tip, the lip of each engine bell, the collar centre, the canopy front. Each anchor has its coordinates in every view it shows in. Grids carry no coordinate tables of their own, because those drift from the art.

## The stages

Each stage is one Astra run. Claude renders it, runs the checks, and reviews it. Astra then gets one revision, two at most. A stage is locked before the next one starts, because each later view is measured against the earlier ones.

1. **Top, facing right,** at SHIP size: the family table's SHIP length, for example 104 px for a Cutter. This view sets the hull's length `L` and beam `B`.
   - **1a, blocking:** the silhouette in two or three values, with the signature features blocked in.
   - **Tim gate:** Tim approves the blocking before anything is finished. A bow is cheap to redraw at this point and expensive once it has bevels and fasteners.
   - **1b, finish:** plating, hardware and wear, inked by hand.
2. **Side, facing right.** Same length `L`. It is blocked first, then finished, like the top. While blocking it, Astra roughs in the deck line and the bulkhead positions, so that room space is reserved before the side view is locked. Every feature that shows in both views (bow tip, stern, engine bells, collar, antenna, the canopy) sits at the same x as in the top view. This view sets the height `Hs` and the deck line.
3. **Front and rear.** Width `B` and height `Hs`, both exact. The front view's corner rounding must agree with the top view's flank and the side view's dorsal curve. The rear view shows the engine bells head-on.
4. **Rooms overlaid.** Room letters are a fixed legend, separate from the paint key: `E` engine, `W` workshop, `C` cargo, `B` bunks, `G` galley, `H` helm, `|` bulkhead, `D` door, and `.` for anything outside habitable space (bells, fins and antennas get no room). Each room's fore and aft x must match between the top and side layers. Then Astra draws `plan.txt`, the roof-off interior, inside the top view's outline, keeping its outer wall. The side layer gives each room's floor, ceiling, outer-wall curve and windows, which the DECK paintings later take their shape from.
5. **NAV.** A redraw at NAV size (for example 48 px for a Cutter), with the top view beside it for reference. It keeps the silhouette and the signatures, and drops whatever doesn't read at that size.

DECK room paintings are their own job afterwards. They are drawn by hand at 216×104, with the side room layer as their guide.

## Checks (Claude's tooling, run every stage)

- **Palette:** every letter is in `key.txt`, and every colour is in Spacehands 96.
- **Sizes:** each grid's rows are all the same width, and the dimensions agree between views (`top.w == side.w == L`, `front.w == B`, `front.h == side.h`).
- **Registration:** each landmark in `landmarks.txt` is checked against the pixels. Its x in the top and side views agrees to within 1 px, and its y and z in the front view agree likewise.
- **Rooms:** the room letters stay inside the hull mask, and the room spans match between the top and side layers.
- **Quality review**, with no density targets. Quiet armour is what lets a hand-inked latch or patch read; the v4 venue pass showed what chasing edge% does. The review asks: does the silhouette read in solid black, is the key light at 10 o'clock, and does it look built and lived in?
- **Contact sheet:** all the views at 1× and 4×, lined up on shared rulers, so a misaligned feature shows at a glance.

## What Tim sees

- After stage 1a: the top-view blocking at 1× and 4×, for the silhouette.
- After stage 5: the whole sheet (top, side, front, rear, rooms, plan, NAV) and the hull in the NAV and SHIP mockup frames.

## Astra's changes to the first draft

Astra reviewed Claude's draft, and all five of its changes are adopted above:

- Tim approves a blocked-in silhouette before any finishing.
- Rows can be grouped in 8s, and the checker reports the line and width of any bad row.
- One shared landmark list replaces per-file coordinate tables, and each view's orientation is fixed.
- Deck and bulkhead positions are roughed in during the side blocking, and room letters get their own legend.
- Density targets are dropped for hulls.
