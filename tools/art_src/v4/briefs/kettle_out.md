# Kettle Reach review

Run `python3 tools/art_src/v4/kettle.py` to rebuild the three opaque 216×264 rooms and their placement data. Each has an oxide button band from y240. The people are live game figures.

- **Cantina** seats the regulars around a riveted stove. Two cold roof lights pick out the steam, mugs and cap. The fire shines through the grate onto the deck between the stools and the unfinished hand of cards. The Noodle Bar runs horizontally along its counter. Here the flue, gauge and firebox stack vertically.
- **Fuel Dock** looks along the spar into a close, cropped flank. Twin jointed booms and hanging hoses connect the refinery to hull 08. Sails cross the Steam over the distant column. Passing ships use the VOID mask in the upper left. Brassmoor shows a whole tug under a hoist.
- **Co-op Counter** puts a service hatch directly into a tank below the high catwalk. The backlit fuel samples sit beside the bell and ledger. Chalk prices read FUEL 11, RATIONS 9 and PARTS 55. The bottles take the focal position occupied by the Freight Exchange's market machinery.
- **NAV** has three collector sails around a long spar with enamel pressure vessels above and below. Both 96×80 layers retain bay 18 40 and inside 34. The near lip, gate and lit cabin cover incoming ships. The rebuilt atlases contain six rear and two front props, including a brief sail glint.

## Measurements

Mean grey uses 0.30 R + 0.59 G + 0.11 B above the band. The comparison column gives Brassmoor's corresponding slot.

| Room | Colours | Edge | Edge above band | Flat >64 | Mean grey | Brassmoor |
|---|---:|---:|---:|---:|---:|---:|
| Cantina | 36 | 52.8% | 56.9% | 138 | 81.9 | 70.8 |
| Fuel Dock | 25 | 45.9% | 49.3% | 125 | 72.2 | 46.3 |
| Co-op Counter | 23 | 51.4% | 55.3% | 167 | 76.9 | 49.9 |

The largest flat in each full image is the 4,752 px band backing (8.3%). Above the band, including sky, the largest flats are 881, 3,761 and 2,189 px respectively. All three exceed the target of 50 regions over 64 px. I kept broad enamel shading and quiet sky around the silhouettes. NAV rear and front measure 79.7% and 78.8% edge on opaque pixels. The motion atlases measure 50.0% and 34.1%.

Both grids and motion builds passed. Palette lint reported zero failures. I reviewed the rooms at 3×, native and quarter size, including colour and greyscale comparisons with Brassmoor. Temporary comparison sheets are /tmp/k.png and /tmp/kq.png. The NAV composite is /tmp/kport.png.

## For Tim

Please check the small phone with figures present. Can you still see the stove between the regulars and read the chalk prices over the queue? Watch a passing ship through the dock sky and a mirrored arrival behind the NAV gate. I checked static composites and sampled motion frames, without running a live arrival.

## Revision 1

Full 216×264 PNG measurements, including the button band.

| Room | Colours before → after | Edge before → after | Flat >64 before → after |
|---|---:|---:|---:|
| Cantina | 36 → 38 | 52.8% → 64.7% | 138 → 79 |
| Fuel Dock | 25 → 27 | 45.9% → 55.5% | 125 → 83 |
| Co-op Counter | 23 → 25 | 51.4% → 63.2% | 167 → 84 |

All three remain above the target of 50 and within Brassmoor’s 51–116 range. The largest flat remains the 4,752 px band backing. I kept the passing-ship sky, chalk field and gauge faces clear. The count includes long single-pixel runs as well as broad panels.

- **Cantina** gained a curved roof rib and flue collar, an oilskin, snapshots, a wireless and a pellet scuttle with a scoop.
- **Fuel Dock** gained welded hull plates, a lit column, a reel and catch pan, chocks, and a foreground bollard with a lunch tin and trailing hose.
- **Co-op Counter** gained catwalk lamps, a hose and valve wheel, a tally slate, empties, a queue rope, coins and a sleeping cat.

Cold highlights pick out the shoulders of the tanks and the rails. Heater grilles cast two bands of warm light around a hot centre on the Dock and Co-op decks.

Rebuilt and reviewed at 1×, 3× and quarter size, plus greyscale against Brassmoor. Room palette lint passed with zero failures. The previews are static. Check the foreground hose and queue rope with live figures on the smallest phone. Placement data and NAV art are unchanged.

## Revision 2

Dome seams now converge at the cap. Three riveted bands and two welds follow each cylinder. Hull 08 keeps long curved plate lines. Cold highlights, worn enamel, stencils and personal belongings remain.

Two solid bands surround a narrow hot reflection on each deck. Plate seams converge toward the heater. The Dock has a continuous bright rail and clear standing space beside the relocated catch pan and chocks.

| Room | Colours | Edge | Flat >64 |
|---|---:|---:|---:|
| Cantina | 38 | 55.3% | 111 |
| Fuel Dock | 26 | 44.8% | 106 |
| Co-op Counter | 25 | 55.4% | 122 |

Rebuilt all three rooms. Palette lint passed with zero failures. Reviewed static PNGs at 1× and quarter size plus 4× crops, including the Dock in greyscale from y170 to the button band. The Dock has the lowest edge density after clearing the hull and deck. Placement data stays unchanged.
