# Cinder Cut · The Mouth

Five numbered rail cradles step along the broken edge of the asteroid. The timber headers and iron knees pick up red light from the approach lamps. Behind them a sloping shaft cuts through the rock, with hoist cages, cable loops, narrow walks and smaller mine adits. The cyan flashes mark cutter work. All berths are empty.

| Mark | x | y |
| --- | ---: | ---: |
| Berth 3 | 30 | 29 |
| Berth 4 | 45 | 70 |
| Player bay 5 | 33 | 112 |
| Berth 6 | 24 | 154 |
| Berth 7 | 37 | 197 |

Player inside x is 37. The marked centres sit just outside the near posts. The front grid copies the near jaws and the rock behind them across the hull path so the whole ship disappears when its tail reaches the post.

Both grids passed grid.py at 176 × 224. I reviewed the native and 4× previews and silhouette. I broke up repeated rock stripes with chipped seams and moved the mooring marks deeper. In a 180 × 160 test crop with Cob, Dray and Courser at 4, 5 and 6, the noses tuck behind the lit braces and the tails clear the ledges. I checked continuous coverage for a 48 × 21 rectangle behind each post.

The previews and test composite stayed in memory. The game still needs its normal export and coordinate update. The existing Cinder entry in ship_view.gd used the old bay (18, 53) and inside 12 at review time. No runtime or motion changes here.

Widened to 256×224 with a deeper shaft, braced hoist and suspended cage. Original columns preserved, new front columns transparent. Both grids passed and preview reviewed.
