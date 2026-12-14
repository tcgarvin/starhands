---
name: location-art
description: Use before painting or reviewing any Spacehands location art (a port venue, a port exterior, a station, moon or planet, or a sky landmark such as a nebula or galaxy), and before adding a new location. Keeps every location distinct from every other.
---

# Location art: keep every place different

Tim (14 Dec 2026) wants every location to feel unique: different kinds of place, palettes,
structures and light. Recoloured or cropped copies of another location are never final art.

1. Read `docs/art/locations.md`: the rules, the register, the sky landmarks and the review.
2. New location: add its column to the register first (kind, two dominant ramps and an accent
   nobody else has, a shape family nobody else has, key light, outside, three venues that
   differ from every other port's same slot, its sky landmark). Commit that before painting.
3. Paint against `docs/art/v4-quality-bar.md` and the register column, using only Spacehands 96
   (`game/core/palette.gd`); `tools/art_lint.sh` must pass.
4. Before accepting a painting, run the review in `docs/art/locations.md`: a comparison sheet
   of the same slot at every port, plus the port's own other venues, at 1x and quarter size, in
   colour and greyscale. Save it in `docs/art/<port>/`. If it could be mistaken for another
   port at a quarter size, it isn't done.
