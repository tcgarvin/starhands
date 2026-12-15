# Bellweather art

Painted by Astra (Codex), reviewed and wired by Claude, 15 Dec 2026, against the Bellweather column of
"The six of 15 Dec 2026" in `docs/art/locations.md`. Brief: `tools/art_src/v4/bellweather/brief.md`
(common part `tools/art_src/v4/brief_sound_common.md`). Source: `tools/art_src/v4/bellweather.py`
(venues and jsons), grids `tools/art_src/space/port_bellweather*.txt`.

- Review sheet: `review.png` (`python3 tools/art_src/v4/location_review.py bellweather`), docking check:
  `docking.png` (empty; a Dray half in at our bay, two ships at other berths, front layer over).
- Wired: placeholders removed from `game/data/locations/bellweather.json`; `BAYS` and `BERTHS` in
  `game/ui/ship_view.gd`.
