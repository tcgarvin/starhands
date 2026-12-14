# Sunstead, round 2 (Claude's review)

Read `tools/art_src/v4/sunstead_brief.md` (round 1) and your `sunstead_out.md`. The identity
is a clear win: at a quarter size nobody could mistake these for Brassmoor, greyscale means are
140-153 against 46-71, and the exterior (mirror petals over three glass vaults) is lovely.
Now the care and detail have to reach the Brassmoor v4 level. Look at
`docs/art/v4/rooms_before_after.png` beside `docs/art/sunstead/compare.png` (rerun
`python3 tools/art_src/v4/location_sheet.py sunstead` after you render). Edit only
`tools/art_src/v4/sunstead.py` (and its outputs). Do not commit.

## All three
- **Siblings should rhyme, not repeat.** The Terrace and Seed & Grain have nearly the same top
  third (big arch, the same sun disc in the same place). Give each venue its own overhead:
  Table: the vine canopy (keep). Terrace: open to the vault, the Lamp low and big with the mirror
  petals (keep the sun here only). Seed & Grain: under a timber barn loft inside the glasshouse:
  trusses, a hayloft with sacks and a hoist pulley, the light coming through a skylight strip
  as a few long YELLOW shafts, so the sun disc is not seen there.
- **Light with shadow.** The overhead sun should throw short soft shadows straight down: under
  the table, the barge, the scale, the sacks, chairs (MOSS/OLIVE/PINE, not navy), and lit tops on
  everything. Right now many surfaces are evenly lit, which reads flat.
- **Walls**: the green slat fences are long uniform stripes. Break them: posts with caps, a
  patched board, a tool hung on a nail, a climbing plant, a tap with a watering can.
- Keep the 180-wide phone crop and y104 small-phone line in mind; focal points between them.

## The Long Table (social)
- A supper crowd needs seats: give 5-6 feet, not 2, placed where people would stand or sit
  along the near side of the table and at the hatch (Brassmoor's noodle bar has 4). Player
  first, facing sensibly. Keep them on walkable floor with room between them (crew are 32 px
  tall, ~14 px wide).
- More life on the table: a loaf being cut with a knife left in it, a pot with a ladle, a
  pitcher, a basket of fruit, an overturned cup, someone's book; a lantern or two (small,
  unlit, it's daytime).

## Landing Terrace (ships)
- The seed barge is the focal point and is the weakest object: boxy panels, few components.
  Give it the construction the quality bar asks for (>=5 readable components, mounting, a
  control, a connection): landing legs with feet on the pad, a ramp or hatch down with a step,
  pod hatches with latches, an antenna, running lights, an umbilical or the irrigation hose
  plugged into it, a crew bubble with a seat visible, scuffs and a patched panel. Give it a
  silhouette with one memorable shape (a seed-pod nose, a little cupola, gull-wing pod hatches).
- More around the pad: crates of produce waiting to load, a ground crew stand or a chalk board
  of arrivals, a wheelbarrow, a sprinkler, a pad number painted on the deck, a wind sock (keep).
  Aim 14+ distinct props.

## Seed & Grain (trade)
- The drawer labels read as smiling faces at 1x. Make them label cards with a tiny seed glyph or
  a hand-written stroke, and vary them (some drawers open with seed packets sticking out).
- The scale is good; keep it the focal point. Add a ledger, an ink pot, a scoop, a stack of
  seed packets, a shopkeeper's stool, a bell on the counter.
- The price slate is fine (painted reference prices).

Report the new metrics and a short what-changed in `tools/art_src/v4/sunstead_out.md`.
