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

Revised 14 Dec 2026 (third version), after Tim's reviews. Starting from an engineering plan made a box that ignored the art direction ("if you start with a hard engineering bit, it'll be hard to come up with interesting aesthetics"). So the look comes first, Astra draws all four outside views before anyone talks about rooms, and rooms take whatever shapes the hull gives them.

1. **Astra draws the hull: top, side, front and rear.** All four are hand-drawn and finished in our art direction, starting from a ship definition in the style of `docs/art-direction-v2.md` (hull, machinery, lighting, window, signature, story) and, where one exists, a portrait. The side and top views face right. The views must agree with each other: the same length, beam and height, and each feature in the same place in every view that shows it.
2. **Claude checks that rooms can work.** Rooms do not have to be squares; everything is hand-drawn. Claude works out a room layout that fits inside the hull as drawn: which rooms, where, their rough shapes, the doors between them, and how each one would read as a side-on DECK painting (its floor, ceiling and windows). This is a review overlay, not art. If rooms can't work, Claude goes back to Astra with the smallest change to the hull that fixes it.
3. **Tim approves** the four views together with the room layout.
4. **Claude and Astra make the rooms.** These are the room layers on the top and side views, the roof-off SHIP plan, the DECK room paintings and the NAV sprite, all hand-drawn by Astra and reviewed by Claude.

For the Foundry tug, the portrait is the tug in berth seven of the Brassmoor Docks painting (`tools/art_src/v4/venues.py`, `tug()`, crop in `foundry_tug/portrait_docks.png`). The first top view (`old_top_v0.txt`) was drawn under the engineering-first order and is kept only as a record.

## Checks (Claude's tooling, run every stage)

- **Palette:** every letter is in `key.txt`, and every colour is in Spacehands 96.
- **Sizes:** each grid's rows are all the same width, and the dimensions agree between views (`top.w == side.w == L`, `front.w == B`, `front.h == side.h`).
- **Registration:** each landmark in `landmarks.txt` is checked against the pixels. Its x in the top and side views agrees to within 1 px, and its y and z in the front view agree likewise.
- **Rooms:** the room letters stay inside the hull mask, and the room spans match between the top and side layers.
- **Quality review**, with no density targets. Quiet armour is what lets a hand-inked latch or patch read; the v4 venue pass showed what chasing edge% does. The review asks: does the silhouette read in solid black, is the key light at 10 o'clock, and does it look built and lived in?
- **Contact sheet:** all the views at 1× and 4×, lined up on shared rulers, so a misaligned feature shows at a glance.

## What Tim sees

- At stage 3: the four views on one sheet, with the room layout overlaid.
- After stage 4: the rooms, the SHIP plan, the DECK paintings and NAV, in the mockup frames.

## Astra's changes to the first draft

Astra reviewed Claude's draft, and all five of its changes are adopted above:

- Tim approves a blocked-in silhouette before any finishing.
- Rows can be grouped in 8s, and the checker reports the line and width of any bad row.
- One shared landmark list replaces per-file coordinate tables, and each view's orientation is fixed.
- Deck and bulkhead positions are roughed in during the side blocking, and room letters get their own legend.
- Density targets are dropped for hulls.
