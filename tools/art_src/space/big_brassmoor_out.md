# Brassmoor rim

Two 176 × 224 grids. Five numbered brass gantries follow the outer curve. Warm ceiling lamps reflect on the sills, with projecting hoists, signal pairs, cargo and service galleries along the face. Three bands of cabin lights run around the rim beside a recessed spoke and the inner hub. All berths are empty for live ships.

| Gantry | Marker |
| --- | --- |
| 4 | `# berth 32 32` |
| 5 | `# berth 17 72` |
| 6 | `# bay 13 112`, `# inside 36` |
| 7 | `# berth 18 152` |
| 8 | `# berth 32 192` |

Both grids passed grid.py. The 4× silhouette check caught an opaque approach lane, now cleared. At the mouth a 48 × 19 hull extends 24 pixels into the gantry, with the nose just under the near lip. Gantry 6 carries the foreground through x 83 to hide the entire ship at the end of arrival, including one pixel of vertical bob.

Integration remains with the game pass. Export both layers and update the old Brassmoor coordinates in ship_view.gd before checking the moving and mirrored views. No extra colours needed.

Widened to 256 × 224. The inner ring now sweeps past a brass-capped spoke. Original columns 0–175 are unchanged, and the added foreground is clear.
