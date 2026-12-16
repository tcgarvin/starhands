# Stitch art

Painted by Astra (Codex), reviewed and wired by Claude, 15 Dec 2026, against the Stitch column of
"The six of 15 Dec 2026" in `docs/art/locations.md`. Briefs: `tools/art_src/v4/stitch/brief.md` and
`brief_r2.md` (common part `tools/art_src/v4/new_port_common.md`); Astra's notes:
`tools/art_src/v4/stitch/astra_out.md`. Source: `tools/art_src/v4/stitch.py` (venues, jsons and the
exterior grids `tools/art_src/space/port_stitch*.txt`), motion `tools/art_src/motion/port_stitch/`.

- Review sheets: `review.png` (venues, `python3 tools/art_src/v4/location_review.py stitch`),
  `exteriors.png` (`exterior_review.py stitch`), `docking.png` (Astra's docking check).
- Wired: placeholders removed from `game/data/locations/stitch.json`; `BAYS` and `BERTHS` in
  `game/ui/ship_view.gd`; guide lights on the clock "stitch_bay" (`game/art/motion/port_stitch.*`).
