# Cinder Cut · Astra handoff

Run `python3 tools/art_src/v4/cinder.py` from the repo root. It paints the three 216×264 rooms, writes their JSON notes and regenerates both 116×96 exterior grids, their PNGs and the 4× docking test. Run `python3 tools/art_src/v4/location_review.py cinder` and `python3 tools/art_src/v4/cinder/compare.py` for the two review sheets. The existing location data supplies the names and full/mixed sizes. No game code or world wiring changed.

[Four-port review](../../../../docs/art/cinder/review.png) · [Comparison including exteriors](../../../../docs/art/cinder/comparison.png) · [Docking test at 4×](../../../../docs/art/cinder/docking.png)

## The Lamp Room · full

Four lamps are missing from the three charging buses. Down at the bar someone left one burning beside the drinks. Five full-size positions, player first. The outer pairs face each other. No people baked into the painting.

Approximate widths × heights in native pixels, including attached fittings where useful.

- The shaft has a 62×62 winding wheel, 52×104 mesh lift, 13×15 call box, 13×11 shaft plate, 3×6 chain links and a 42×83 split dust curtain.
- Three 86×19 charging buses hold 10×14 headlamps beneath a 24×11 breaker box. The kit hooks carry 14×10 hard hats and 10×10 masks. The 35×30 slate has a shift tally and a 5×1 chalk stub.
- A 120×13 timber plank rests on a 113×35 ore cart with a 23×13 number plate. Two 21×20 perches project onto the floor. A 25×8 boot scraper sits by the shaft.
- The bar has 8×7 mugs, a 7×12 bottle, a 14×12 open lunch tin and a 7×10 towel. A 9×8 glove lies below the cart.

Red pendants over the shaft, kit and tally board catch the timber and mesh. The three rows of charge pips reflect off the bus lips. The white headlamp casts a short wedge across the counter.

## The Mouth · mixed

The sky mask is `[16, 9, 182, 109]`, with only VOID open to traffic. The frame, hanging gear, rocks and Ember Veil mask passing ships. Two full-size floor spots. The four speck runs on rows 126 and 207 leave gaps for the mast and winch.

- A 142×36 ragged, backlit dust ridge crosses the opening, with 15×9 and 18×10 belt rocks and smaller 3–5 px fragments. Timber knees and a 13×9 iron dog secure the lip. Chain links are 3×6.
- Foundry 07 spans 139×58 including the 13×4 pennant. A low three-pane visor slopes into the pointed bow. Two 28×17 green enamel pods flank the 46×25 engine block with its ribbed bell and gold rail. A 15×20 hatch interrupts the pale stripe below the swept fin and visor.
- Two 42×9 bogie frames carry four 12×12 wheels. Angled saddles and 10×8 chocks sit between the frames and the tug. The aft shoe seats the lower pod and the forward shoe follows the rising keel.
- The run has 27×24 loaded ore skips, a 20×15 cutter carriage, a 42×25 hand winch with 18×18 wheel, a 61×14 length of paying-out cable and an 8×4 hook. A 14×12 lunch tin and 9×8 glove sit on the near deck.

The Veil retains its RED and FLAME rim. The pendants catch the engine ribs and forward flank. The two rail lamps throw red up along the belly of the COPPER, BRASS and ORANGE hull. A gap of dark rock separates the nose from the cutter flash, the only CYAN in the room. In greyscale the tug averages 82.9 against 40.0 for the surrounding scene across the hull (x15–199, y132–170, excluding the tug).

## Assay Office · mixed

Two full-size positions. The workbench fills the back of the walking plane, so there is no distant pedestrian lane. The chalk arrows indicate direction. They are static artwork independent of live prices.

- The 75×78 mesh cage has a 31×11 sign, 34×8 pass tray and a paper slip. The 55×47 slate lists FUEL, RATIONS, PARTS and ORE with a 7×4 eraser and chalk fragments.
- The sample library has 17×16 pigeonholes, 14×5 labelled trays, three cuts of 8×6 ore, split 6×35 cores, a 28×42 near rack and a 53×104 leaning ladder.
- A 43×58 firebrick furnace sits on a 50×21 plinth. Its 23×19 opening holds a 15×9 crucible. A 12×12 damper wheel, 16×49 poker and offset 25 px flue flank it.
- The balance has a 54×12 tilted beam on a 32×56 stand, 23×7 pans, a 6×10 rider and 6×8 weights. The counter holds an 11×9 docket spike, 13×5 scoop, 8×4 pencil and 8×7 mug. A 9×8 glove and a broken sample lie by the rack.

One red lamp grazes the library and two light the cage, workbench and floor. The furnace mouth is the only FLAME pool. Sparks rise from the crucible and the ore pan hangs lower than the weights.

## Measurements and review

Measured with `v4/metrics.py` on rows 0–239. The last column is mean greyscale value on a 0–255 scale, using `location_review.py`. The second Mouth measurement excludes open VOID in the traffic rectangle.

| Painting | Colours | Edge | Largest flat | Flat >64 | Mean |
|---|---:|---:|---:|---:|---:|
| Lamp Room | 20 | 75.2% | 470 px (0.9%) | 30 | 41.9 |
| Mouth including sky | 35 | 59.8% | 9,332 px (18.0%) | 38 | 41.3 |
| Mouth excluding open sky | 35 | 72.0% | 349 px (0.8%) | 33 | — |
| Assay Office | 24 | 71.6% | 441 px (0.9%) | 45 | 40.5 |

The largest single-colour squares outside open sky are 7×7, 10×10 and 9×9 respectively. All bands have an ASH line and CHAR return over a quiet MAHOGANY face. Including the bands, edge percentages are 69.5, 55.5 and 66.2.

Cinder is darkest in every slot. Brassmoor, next darkest, measures 70.8, 46.5 and 50.2. Checked the revised Mouth at native size, 4× and quarter size, including greyscale. The Lamp Room, Assay Office and sky through the Mouth match the previous render pixel for pixel. The Lamp Room is the busiest. Check the charge lights behind the live header on the shortest phone when wired. The upper sky naturally drops out of the short crop.

`tools/art_lint.sh game/art/rooms game/art/space` reported zero failures. Godot also printed local log-write and system certificate warnings. Both grids round-tripped pixel for pixel through the ship grid reader. Five new key entries were appended, including `+` for CHALK because all letters and digits were taken.

## Exterior and docking

Both grids use `# bay 18 53` and `# inside 12`. The asteroid carries a winding headframe, a diagonal ore chute, four lit bores and paired approach lamps. The near cheek and braces cover the bow. The rest of the front layer is transparent.

The [4× test](../../../../docs/art/cinder/docking.png) shows the empty bay on the left and the final arrival pose on the right. In `game/ui/ship_view.gd`, `inside` sets the left edge relative to the port texture. The 48×18 tug starts at (12, 44) with its centre at (36, 53). Both panels match the previous sheet’s left column pixel for pixel.
