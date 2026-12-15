# Last Post art

Painted by Astra (Codex), reviewed and wired by Claude, 15 Dec 2026, against the Last Post column of
the register (`docs/art/locations.md`, "The six of 15 Dec 2026"). Source: `tools/art_src/v4/lastpost.py`
(venues, jsons, the exterior grids and PNGs, the docking review); briefs and logs in
`tools/art_src/v4/lastpost/`; grids `tools/art_src/space/port_lastpost*.txt`.

- Venues: The Ballroom (social, full, the mechanical orchestra), The Lifeboat Doors (ships, mixed, door 03 open onto space), Baggage Claim (trade, mixed). Location data `game/data/locations/lastpost.json` (placeholders removed).
- Port from space, 256x224: bay 22 112, inside 39; berths (27,28) (24,70) (24,154) (28,196). Copied into BAYS/BERTHS in `game/ui/ship_view.gd`.
- Review: `review.png` (python3 tools/art_src/v4/location_review.py lastpost: every port's same slot,
  1x and quarter, colour and greyscale), `exteriors.png` (tools/art_src/v4/exterior_review.py lastpost),
  `docking.png`, and `ingame.png` (both Orchard ports at 180x320).

Still to do: guide-light motion layers (`tools/art_src/motion/port_lastpost/`); Astra hit its usage
limit before that step.
