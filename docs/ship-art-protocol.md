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

Revised 14 Dec 2026, after Tim's review of the first tug. Starting from an engineering view (a top-down plan sized to fit room cells) produced a box that ignored the art direction. Tim: "if you start with a hard engineering bit, it'll be hard to come up with interesting aesthetics." So the look comes first, and the engineering adapts to it.

0. **Character.** First a ship definition in the style of `docs/art-direction-v2.md` ("How to scale ship variety"): its hull, machinery, lighting, signature prop, crew, window, and a one-line story. Then a **portrait**: a side view facing right, drawn as a picture in our art direction, not as a diagram. That means one curved stringer from stern to stem, brass fittings, enamel machinery, warm light, wear and repairs, and the ship in a real setting such as a Docks berth.
   **Tim gate:** Tim approves the portrait. Nothing after this point may lose what he liked in it.
1. **Side, facing right, at SHIP size.** A clean redraw of the portrait on a transparent ground, keeping its curves, materials and story. This view sets the length `L` and the height `Hs`. Blocking first, then finish. While blocking, Astra roughs in the deck line and bulkheads wherever they fit the hull, so the hull is never bent to fit a grid.
2. **Top, facing right.** It is drawn to agree with the side view: the same length, with every feature at the same x. It keeps the side view's curves and materials. Plan shapes such as flanks, sponsons and fins are the artist's call. This view sets the beam `B`.
3. **Front and rear.** Width `B` and height `Hs`, both exact.
4. **Rooms overlaid** on the hull the art made. Rooms take the shapes and sizes the hull gives them; the 16 px cell is a guide, not a mould. Room letters are a fixed legend, separate from the paint key: `E` engine, `W` workshop, `C` cargo, `B` bunks, `G` galley, `H` helm, `|` bulkhead, `D` door, and `.` outside habitable space. Each room's fore and aft x must match between the top and side layers. Then `plan.txt`, the roof-off interior.
5. **NAV.** A redraw at NAV size, keeping the silhouette and signatures.

DECK room paintings are their own job afterwards. They are drawn by hand at 216×104, with the side room layer as their guide.

For the Foundry tug, stage 0 already exists: the tug in berth seven of the Brassmoor Docks painting (`tools/art_src/v4/venues.py`, `tug()`). It has a raked bridge on a cabin roof, a swept tail fin, a green enamel engine housing, three portholes, a side door and gangway, a white trim stripe and "07". The first top view (`foundry_tug/top.txt`, stage 1a under the old order) is kept only as a record.

## Checks (Claude's tooling, run every stage)

- **Palette:** every letter is in `key.txt`, and every colour is in Spacehands 96.
- **Sizes:** each grid's rows are all the same width, and the dimensions agree between views (`top.w == side.w == L`, `front.w == B`, `front.h == side.h`).
- **Registration:** each landmark in `landmarks.txt` is checked against the pixels. Its x in the top and side views agrees to within 1 px, and its y and z in the front view agree likewise.
- **Rooms:** the room letters stay inside the hull mask, and the room spans match between the top and side layers.
- **Quality review**, with no density targets. Quiet armour is what lets a hand-inked latch or patch read; the v4 venue pass showed what chasing edge% does. The review asks: does the silhouette read in solid black, is the key light at 10 o'clock, and does it look built and lived in?
- **Contact sheet:** all the views at 1× and 4×, lined up on shared rulers, so a misaligned feature shows at a glance.

## What Tim sees

- After stage 0: the portrait.
- After stage 5: the whole sheet (top, side, front, rear, rooms, plan, NAV) and the hull in the NAV and SHIP mockup frames.

## Astra's changes to the first draft

Astra reviewed Claude's draft, and all five of its changes are adopted above:

- Tim approves a blocked-in silhouette before any finishing.
- Rows can be grouped in 8s, and the checker reports the line and width of any bad row.
- One shared landmark list replaces per-file coordinate tables, and each view's orientation is fixed.
- Deck and bulkhead positions are roughed in during the side blocking, and room letters get their own legend.
- Density targets are dropped for hulls.
