## This run: space art, and a distant ship

You finished the docks, freight, workshop and the tug's seven rooms (thank you, they built cleanly).
Now the art seen from outside.

1. A distant Foundry tug: tools/art_src/ships/foundry_tug/far.txt (grid format as nav.txt, key.txt
   there). Code now shows real ships passing through the Brassmoor docks' big arch window, behind the
   station structures (only VOID pixels are open space). Using nav.txt (48x18, full warm colours)
   there reads as a ship right outside the glass, the same colours as the crane, and too loud. Draw
   the tug as seen far out in space: about 16-22 px long, low contrast, cool and dim with one warm
   pinpoint (running light or engine), silhouette still readable as the tug, facing right (code
   mirrors it). Check it with `python3 tools/art_src/ships/grid.py tools/art_src/ships/foundry_tug far`.
2. Motion for the NAV sprite: painting key foundry_tug/nav (game/art/ships/foundry_tug/nav.png, 48x18,
   drawn by code over a moving starfield). Ideas: navigation light blinks (now_and_then or slow loop),
   engine glow flicker only when {"underway": true}.
3. Motion for the SHIP view's top-down hull: foundry_tug/top (top.png 144x52) and foundry_tug/plan
   (plan.png, the roof-off interior). Same running lights as NAV if they show from above; engine glow
   underway. Keep the plan quiet: it carries crew dots.
4. Motion for the ports seen in NAV: port_brassmoor and port_kettle (game/art/space/, 120x110 and
   96x80), plus their _front layers (drawn over the docking ship; animate the front layer only for
   parts that sit in front). Bay guide lights, a beacon, windows. Ports can be mirrored by code;
   that's fine.

State available here: "underway" (true while flying), nothing else.
