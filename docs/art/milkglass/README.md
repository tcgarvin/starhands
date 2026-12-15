# Milkglass art

Painted by Astra (Codex), reviewed and wired by Claude, 15 Dec 2026, against the Milkglass column of
the register (`docs/art/locations.md`, "The six of 15 Dec 2026"). Source: `tools/art_src/v4/milkglass.py`
(venues, jsons, the exterior grids and PNGs, the docking review); briefs and logs in
`tools/art_src/v4/milkglass/`; grids `tools/art_src/space/port_milkglass*.txt`.

- Venues: The Baths (social, full), The Trench (ships, mixed, open sky over the slot with the Wishbone), Salt Steps (trade, mixed). Location data `game/data/locations/milkglass.json` (placeholders removed).
- Port from space, 256x224: bay 21 112, inside 30; berths (34,29) (25,70) (30,154) (17,197). Copied into BAYS/BERTHS in `game/ui/ship_view.gd`.
- Review: `review.png` (python3 tools/art_src/v4/location_review.py milkglass: every port's same slot,
  1x and quarter, colour and greyscale), `exteriors.png` (tools/art_src/v4/exterior_review.py milkglass),
  `docking.png`, and `ingame.png` (both Orchard ports at 180x320).

Still to do: guide-light motion layers (`tools/art_src/motion/port_milkglass/`); Astra hit its usage
limit before that step.
