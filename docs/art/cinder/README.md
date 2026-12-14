# Cinder Cut art

Painted by Astra (Codex), reviewed by Claude, 14 Dec 2026, against the Cinder Cut column of
`docs/art/locations.md`. Source: `tools/art_src/v4/cinder.py` (venues, jsons and the exterior
PNGs), grids `tools/art_src/space/port_cinder*.txt`, briefs and Astra's notes in
`tools/art_src/v4/cinder/`. Review sheet: `comparison.png` (python3 tools/art_src/v4/cinder/compare.py),
plus Astra's `review.png` and `docking.png`.

- Lamp Room (social, full), The Mouth (ships, mixed, traffic window over the cut's mouth with the
  Ember Veil), Assay Office (trade, mixed). Location data: `game/data/locations/cinder.json`
  (port id `cinder`; prices come from its warehouse, `game/data/economy.json`).
- Exterior 116x96, `# bay 18 53`, `# inside 12` (the code's convention: her left edge goes 12 px in).

Wired 14 Dec: `World.PORTS` and lanes (Brassmoor and Kettle Reach), `ship_view.gd` BAYS. Still to do:
motion sidecars.
