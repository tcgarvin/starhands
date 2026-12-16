# Bramblewick · The Orchard

[Docking check at 4×](../../../../docs/art/bramblewick/docking.png) · [Venue comparison](../../../../docs/art/bramblewick/review.png)

## Docking and the five forks

Keep **`# bay 30 112` and `# inside 49`** for the current `_draw_nav` in `game/ui/ship_view.gd`. During arrival, `dock_px` is the port texture's left edge. The code subtracts `bay.x` when it computes that position. The Dray's final left edge is `dock_px + inside`, so her local x is 49. That puts her tail 19 px past the mouth. If the caller ever adds the mouth x separately, use 19 for that convention.

The check draws the 38×14 Courser at (7, 63) throughout, then the 48×18 Dray at y=103, then the near tendrils and bark. The panels show the Dray's left edge in port pixels.

- **x=6** centres the Dray in the mouth. The fingers cross her hull and the number stays legible.
- **x=49** completes arrival. The bark covers x=49–96 across y=102–122, hiding the whole hull even with a pixel of vertical travel.
- **x=79** tests the sum from the review. The bow reappears through the trunk beyond x=96, with 450 hull pixels exposed.

| Fork | Mouth centre | Use | Upper pod starts |
|---|---|---|---:|
| 21 | (39, 28) | Berth | 200 ms |
| 22 | (26, 70) | Courser in check | 1,060 ms |
| 23 | (30, 112) | Player bay | 1,920 ms |
| 24 | (37, 154) | Berth | 2,780 ms |
| 25 | (25, 196) | Berth | 3,640 ms |

The exterior has 1–2 px windows along the bark, narrow sagging galleries, seven hanging pods and six drifting winged seeds. The deep forks continue off the top, bottom and right. Both 256×224 grids passed `grid.py`. The installed PNGs match the 1× previews byte for byte. The accepted paintings and grid headers are unchanged.

## Exterior motion

`python3 tools/art_src/motion/motion.py build port_bramblewick` packed 13 props into a 70×58 atlas. All play on the base painting, including while moored. The front layer leaves every animated pixel clear.

- Each fork has two 5×3 glow-pods. A warm pulse travels down the face every 5.8 s on `bramblewick_bay`. Neighbouring forks start 860 ms apart. The lower pod follows the upper by 120 ms. Both hold their brightest frame for 345 ms.
- `loft` at (93, 84) opens two panes in sequence, holds warm light for 2.61 s and goes dark one pane at a time. Its `every` setting is [8, 22].
- `pod_lamp` at (147, 53) swings from the high gallery, two pixels right, one left and one right before settling. Its `every` setting is [6, 17]. Look for it on a wide view.
- `feeler` at (110, 122) curls back below the player bay, releases and dips once. The twitch lasts 785 ms with `every` set to [10, 26].

I checked the packed frames over the painting, including the five pulse peaks and the pause before the next pass. Bramblewick was absent from the local BAYS and BERTHS tables at review time. These are art composites. Live NAV wiring remains with Claude.

## Venues

Sizes below are approximate native pixels. All three rooms are 216×264. Light breaks through the canopy in small patches on knuckles and floorboards. The band at y=240–263 has a BRONZE edge and BOG shadow over MOSS. Positions and lanes are in the existing room sidecars.

### The Swing · social, full

- A high green hammock spans 103 px. The lower 100 px hammock carries a 16×6 pillow, a fringed PLUM throw about 30×27 and a 13×13 boot dangling by its lace. A 26 px swing seat hangs off vertical on two 121 px ropes.
- A 132 px lashed ladder runs up the left fork. Three 8×7 cups hang over a 30×35 cider cask with a 10×10 tap and a cup below. A 58 px gallery looks across the hollow.
- Four fruits fill an 18 px bowl on the right. A pair of slippers (12×4) lies under the bed. A wheeled duck (12×10) trails a pull cord across the floor.
- Three 11×13 pod lanterns mark the high bed, swing and keg. Five full-size positions, no walker lane.

### The Tendrils · ships, mixed

- Foundry Dray 12 spans about 146×61. The swept fin, two 27×16 enamel pods, ribbed 50×26 cowling, pale stripe, three-pane visor and 19×24 hatch sit between the gripping roots. The flattened gangway widens from 17 to 49 px under two lashed rails.
- Two sap lines feed an 18×26 reservoir with a 4×9 sight glass. A hooked pole stands about 61 px tall. A 35×19 slatted crate holds four pods beside a 19 px coil of rope.
- Lanterns flank the mouth. The mast light and bow strip catch the edges of the hull. Finger roots and six winged seeds, 6×6 and 15×13, cross the opening. Only VOID inside [27, 32, 165, 113] admits traffic.
- Two full-size positions. Walkers cross the lower gallery from x=54 to 141 on row 206.

### Hanging Baskets · trade, mixed

- Five clusters of 13×14 fruit hang above a 45 px loaded hamper halfway up its sling. Four 13 px pulleys carry the lines. A 27×46 diamond net holds a second load. The picker's ladder rises 119 px on the right.
- The 48×46 CROPS slate has fuel, parts and rations tallies, an eraser and a chalk stub. The 13×29 spring scale carries a 31 px pan with two fruits.
- A 29 px empty basket and 31 px full one flank the floor. Four loose 7×8 fruits, a 17 px rope coil with a trailing end and a 16×7 dropped glove sit in the dapple.
- Two pod lamps light the net and high fruiting limb. Two full-size positions. The rear lane runs from x=85 to 145 on row 206.

## Measurements

`v4/metrics.py` on rows 0–239, with mean greyscale from `location_review.py`. The second Tendrils measurement masks only the 8,173 VOID pixels inside the traffic rectangle.

| Venue | Colours | Edge | Largest flat | Flats >64 px | Mean |
|---|---:|---:|---:|---:|---:|
| The Swing | 25 | 71.8% | 217 px (0.4%) | 37 | 68.2 |
| The Tendrils with sky | 34 | 60.9% | 7,398 px (14.3%) | 43 | 64.7 |
| The Tendrils without traffic sky | 34 | 69.2% | 362 px (0.8%) | 38 | — |
| Hanging Baskets | 26 | 72.7% | 1,164 px (2.2%) | 35 | 68.5 |

With the band included, edge density is 66.4%, 56.5% and 67.2% respectively. The Swing and Hanging Baskets run a little above the 70% detail guideline above the band. The only flat over 3% there is the open sky in The Tendrils.

`tools/art_lint.sh` reported zero failures across the three venues, both exterior layers, motion atlas and docking check. Godot printed local log-writing and certificate warnings.
