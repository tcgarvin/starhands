Hand-drew both assets in `tools/art_src/ui/modal/`.

- [frame.txt](tools/art_src/ui/modal/frame.txt) — 48×48 brass bezel with compass-star medallions, enamel wave inlays and a recessed NIGHT ground.
- [crest.txt](tools/art_src/ui/modal/crest.txt) — 48×18 winged nameplate with twin cyan lamps.

**Palette** — 17 Spacehands colours, using the existing key. Brass, gold, cream, sea-green enamel and deep navy.

**Placement** — Plaque `(9, 5, 30, 8)`. Place the crest at `(frame_width / 2 - 24, -4)` relative to the frame. Keep centred content below y=13.

Optional animation: pulse the ICE lamp pixels at `(4, 8)` and `(41, 8)` to CYAN on unlock.

Both grids pass validation, including exact eight-pixel repeats. Checked at 120×80 and 168×224.