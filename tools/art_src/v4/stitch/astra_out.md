# Stitch · shipyard in the Sound

[Docking at 4×](../../../../docs/art/stitch/docking.png) · [Existing venue review](../../../../docs/art/stitch/review.png)

## The berth face

Both grids are 256 × 224. Five square looms hang from one warp. Each has a white strip on the outer post, three paired guide lights, two fans of parted cable and a numbered plate on the near jaw. The heavy magenta tapes turn over and under one another between iron combs. The gaps show a second, finer net and open sky. The sky renderer supplies the Steam.

Behind the berths are windowed lofts, little work platforms and three builds in slings. The upper hull shares its open ribs with the hull seen from the Loom. The lower one faces left, with plating on the bow and the engine still out. The third hangs in shadow beyond the long upright on the right.

| Loom | Header | Mouth x | Centre y |
| --- | --- | ---: | ---: |
| 14 | berth | 26 | 28 |
| 15 | berth | 34 | 70 |
| 16 | bay | 30 | 112 |
| 17 | berth | 24 | 154 |
| 18 | berth | 32 | 196 |

`# inside 43`. The requested docking check places Dray's left edge at x = 30 + 43 = 73, top y = 103. Courser is centred on 15 at (34, 70). The foreground goes over both ships. Look for the two tapes over Dray and the comb below her keel.

In `ship_view.gd` the arrival calculation adds `inside` directly to the port origin, so I also checked the tail at x = 43. The foreground covers x = 43–90, y = 102–122 continuously, including the bob. I checked Dray, Courser and Cob centred at all five mouths. No live NAV run or changes to game code, data or the accepted rooms.

From the repository root, `python3 tools/art_src/v4/stitch.py` writes only the two grids. Both passed `python3 tools/art_src/ships/grid.py tools/art_src/space port_stitch port_stitch_front`. I reviewed the 4× preview and silhouette, copied both native previews into `game/art/space/` and checked the exported layers against the previews.

## Motion

`python3 tools/art_src/motion/motion.py build port_stitch` packed ten props into a 54 × 38 atlas. All play on the base layer with no state conditions. I checked the frames over the painting, including both ends of the shuttle run.

- Three pairs of lights chase inward on each header. The five loops share `stitch_bay` and a 5.6 s period. Each starts 730 ms after the one above it. The sweep lasts 620 ms.
- The welds restore cold metal at rest. The upper weld catches twice, with a 130 ms main flash and 100 ms second strike. The lower keel flashes for 155 ms and the far slip for 125 ms. Their `every` settings in seconds are [12, 28], [16, 35] and [19, 39].
- A 9 × 8 shuttle rides the cable above 16 from x = 83 to 146. It takes 4.6 s out and 5.1 s back, waiting 5.5 s on the right and 7.2 s on the left.
- Two pairs of loft windows under the upper build dim in sequence, hold for 820 ms and relight. The strip uses [7, 18].

## Accepted venues

Sizes below are approximate native pixels, width × height. Each 216 × 264 painting ends in a 24 px iron button band with magenta and pink trim.

### The Quilt · full

Five standing places around a 108 × 108 quilt of 12 × 12 patches. A 130 × 147 stretcher holds it on 9 × 4 side clips. The folded return is 96 × 11. A grey cat sleeps across 30 × 12 of it. Two 40 × 22 padded benches sit on basket-woven flooring.

The shelves carry 7 × 12 spools. The work ledges hold 13 × 6 open shears, a 10 × 11 cushion with needles and 8 × 7 mugs. A loose reel trails thread onto the floor. The steaming 24 × 25 urn stands on a 28 × 28 crate opposite a 35 × 39 strapped chest. A 113 px vertical strip lights the left edge and two 14 × 6 lamp heads throw hard patches onto the cloth.

### The Loom · mixed

Two standing places and two walking lanes. The orange Foundry ship, about 143 × 55, sits between a 172 px upper comb and 205 px lower comb. A 183 × 25 woven return closes under the keel. Four 46 px heddle frames, two 36 px tension wheels, two lower wheels, hanging hooks and paired 10 × 7 clamps surround her.

A 32 × 29 loose plate catches the cyan arc on the right. Protective lenses rest on the 32 × 17 splicer case with a cable running to a 9 × 5 plug. The 101 px left strip catches the engine and bridge glass. A 92 × 73 traffic window at (59, 11) uses VOID for open sky. A roughly 74 × 24 ribbed hull hangs there against the Steam.

### The Drawers · mixed

Two standing places. Four columns of 32 × 32 steel drawers hang on 36 px centres. Drawers 12, 15 and 19 ride out on slides with 11 × 10 pulleys. A 40 px tension wheel sits above the 51 × 57 board listing parts for sale and ore, fuel and rations wanted.

The 122 × 32 dispenser has a 38 px sorting comb, a 68 × 16 chute and a 76 × 11 tray holding a 15 × 14 gear and 16 × 6 bolt. A 16 × 8 punched card projects from the 47 × 49 reader above three keys. A 56 × 48 trolley carries three 22 × 19 strapped crates. The 135 px left strip lights the projecting bins and the tray. Cyan indicators mark the open drawers and reader.

## Venue metrics and checks

I ran `metrics.py` on the accepted PNGs and measured rows 0–239 separately with the same function. The full images share a 4,536 px flat region in the band (8.0%).

| Venue | Colours | Full edge | Full flat >64 | Above-band edge | Largest above-band flat | Above-band flat >64 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Quilt | 16 | 67.2% | 67 | 72.4% | 906 px (1.7%) | 63 |
| Loom | 30 | 64.8% | 98 | 69.7% | 619 px (1.2%) | 94 |
| Drawers | 20 | 69.3% | 73 | 74.6% | 1,499 px (2.9%) | 69 |

All three clear the edge floor and largest-flat limit above the band. All exceed the guide of about 50 regions over 64 px. Quilt and Drawers also exceed 70% edge above the band. The accepted paintings are unchanged.

Palette and binary-alpha lint passed for all 147 PNGs under `game/art` and for the docking check. The default lint command exceeded the system argument limit. A batched run found off-palette colours in existing `build/snapshots` captures, including `b_h2.png` and `hp_helm_6_320.png`. I stopped the snapshot pass there.
