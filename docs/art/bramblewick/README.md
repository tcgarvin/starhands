# Bramblewick art

Painted by Astra (Codex), reviewed and wired by Claude, 15 Dec 2026, against the Bramblewick column of
"The six of 15 Dec 2026" in `docs/art/locations.md`. Briefs: `tools/art_src/v4/bramblewick/brief.md` and
`brief_r2.md` (common part `tools/art_src/v4/new_port_common.md`); Astra's notes:
`tools/art_src/v4/bramblewick/astra_out.md`. Source: `tools/art_src/v4/bramblewick.py` (venues, jsons and the
exterior grids `tools/art_src/space/port_bramblewick*.txt`), motion `tools/art_src/motion/port_bramblewick/`.

- Review sheets: `review.png` (venues, `python3 tools/art_src/v4/location_review.py bramblewick`),
  `exteriors.png` (`exterior_review.py bramblewick`), `docking.png` (Astra's docking check).
- Wired: placeholders removed from `game/data/locations/bramblewick.json`; `BAYS` and `BERTHS` in
  `game/ui/ship_view.gd`; guide lights on the clock "bramblewick_bay" (`game/art/motion/port_bramblewick.*`).
