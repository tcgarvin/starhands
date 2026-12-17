# Locations: what makes each one different

14 Dec 2026. Tim: "We really want all these locations to feel different and unique. So that's
going to mean different themes, different palettes, different types of structures, moons,
stations, worlds, whatever, all of it." And: no more recoloured copies of Brassmoor (Kettle
Reach's placeholders today are exactly that; they go).

This is the register. Every location claims its identity here **before** any painting is
started, and a new location may not reuse what another has claimed. Read it before painting
any venue, port exterior or sky landmark. The quality bar is still `docs/art/v4-quality-bar.md`;
this page is only about being different.

## The rules

1. **Its own kind of place.** Each location is a different kind of thing: a ring station, a
   refinery cluster, a glasshouse ring, a hollowed asteroid, later a moon's surface, a planet's
   town, a wreck. Never two of the same kind.
2. **Its own two main ramps.** Each location claims two dominant ramps from Spacehands 96 and
   one accent. No other location may use those two as dominant, and its accent may not be
   another location's dominant. Neutrals (NAVY's darks, IRON, VOID) are shared, but at most
   one location may make a neutral its dominant.
3. **Its own shape language.** One main shape family per location (big curves; cylinders and
   domes; long parallel arches; jagged rock and diagonals). Two locations may not share one.
4. **Its own light.** A different key light: where it comes from, its colour, and how dark the
   room is overall. Line the four ports up in greyscale: their average values should differ.
5. **Its own outside.** What the windows, the mouth or the sky show is particular to the place,
   including its sky landmark (below).
6. **Same slot, different idea.** Every port has a social, a ships and a trade venue. The same
   slot at two ports must not share a structure: Brassmoor's Docks is a gantry berth, so no one
   else's ships venue is a gantry berth.
7. **No recolours.** A palette-shifted or cropped painting from another location is never
   final art. The placeholder system is only for a day or two while the real painting is made.

## The review (before a painting is accepted)
Put the new painting beside every accepted painting of the same slot, and beside its own
port's other venues, at 1x and at a quarter size, in colour and greyscale.
- At a quarter size in colour, can you name the port without reading anything?
- In greyscale, is its overall value clearly different from the same slot elsewhere?
- Does it use its port's ramps and shape family, and none of the others' dominants?
- Does it match its siblings (same port) more than it matches its neighbours (same slot)?
Record the comparison sheet in `docs/art/<port>/` with the painting.

## The register

| | Brassmoor | Kettle Reach | Sunstead | Cinder Cut |
|---|---|---|---|---|
| Kind | Ring station, the hub | Refinery cluster on an ice-collector spar | Glasshouse farm ring | Settlement inside a hollowed asteroid |
| Dominant ramps | NAVY, BRASS | ENAMEL, FLAME | GREEN, YELLOW | DEEP, ASH |
| Accent | PLUM | ICE | SAND | RED (and CYAN for cutter arcs only) |
| Shape family | Big curves: the ring, round windows, gantry arches | Cylinders and domes: pressure tanks, boilers, fat pipes with collars | Long parallel arches: glass vaults, trellis, terraces | Jagged rock and diagonals: shafts, timber and iron bracing, cages |
| Key light | Warm lamp pools in a dark hall | Firebox glow from below, cold window light from above | Bright white-gold overhead "sun"; the lightest place in the game | The darkest: red work lamps, headlamps, white arc flashes |
| Crowd | Busy, crowded | A few regulars, unhurried | Farm hands, families, a supper crowd | Shift crews in hard hats, dust on everything |
| Outside | The great ring curving away, traffic | Ice collectors' sails and drifting ice shards; the Steam | Mirror petals throwing sunlight; the Lamp | No windows: the cut's mouth onto the belt; the Ember Veil |
| Social | Noodle Bar | Cantina (round, low, around a boiler) | The Long Table (supper under the vines) | The Lamp Room (miners' bar in the old lamp store) |
| Ships | Docks (gantry berth) | Fuel Dock (hose booms swing out to the hull) | Landing Terrace (pads among planters, open to the vault) | The Mouth (ships cradle on rails just inside the rock) |
| Trade | Freight Exchange (crane between cradles) | Co-op Counter (a hatch and a chalk board in the tank farm) | Seed & Grain (sacks, scales, a seed library) | Assay Office (ore samples, a furnace, a heavy scale) |
| Band skin | UMBER, BRASS | OXIDE, CELADON | LEAF, LEMON | MAHOGANY, ASH |

Names of the new venues are suggestions for Tim to change.

### The six of 15 Dec 2026 (ten ports)

Tim asked for ten. Spacehands 96 has 24 ramps, so ten ports can't each own two: **the rule bends**
(Claude and Codex, `docs/map10/`). Each new port owns one **primary** ramp that no other location uses
as a dominant, ever. Its **secondary** may recur at one other port, as long as no two ports share a
pair and the secondary is nobody's primary. Accents may recur; an accent is never anyone's dominant.
The old four keep both their dominants exclusive. With colour carrying less, shape, light and value
carry more: the quarter-size and greyscale review is the real test.

| | Milkglass | Bramblewick | Last Post | Bellweather | Stitch | Undertow |
|---|---|---|---|---|---|---|
| id | milkglass | bramblewick | lastpost | bellweather | stitch | undertow |
| Region, at | The Orchard (-7, -7) | The Orchard (-9, 5) | The Orchard (-17, -1) | The Sound (17, -7) | The Sound (19, 5) | The Sound (27, 1) |
| Kind | A settlement on the frozen salt sea of a small moon | A living tree grown in vacuum; people live between its roots | A retired colony liner, moored for good | A floating town in a gas giant's upper air | A shipyard woven from tensioned cables | A town on the sea floor of an ocean world |
| Primary, secondary | SHELL, STEEL | MOSS, COCOA | PEACH, COCOA | VIOLET, STEEL | NEON, IRON | BLUE, NEBULA |
| Accent | ICE | PLUM | RED | SAND | CYAN | LIME |
| Shape family | Thin horizontal strata, stepped shelves | Forks, knuckles, branching fingers | Ranks of tall rectangular doors and deep lintels | Tapered kite sails, trailing pennants | Square mesh, basket weave, interlocking combs | Droplets, scallops, hanging lobes |
| Key light | Near-white daylight thrown up from the salt; the brightest floors | Broken light through leaves, deep shade | Soft peach light from one long wall of windows | Lavender sunset at floor level, bright silhouettes | Hard white strip light from the left, stark shadows | Dim blue light rippling down through water; the dimmest after Cinder |
| Crowd | Salt cutters in goggles, bathers | Pickers, climbers, children in the roots | Old stewards in livery, visitors in their best | Riggers, weather traders | Riggers and weavers at the looms, sparks | Divers, listeners, quiet families |
| Outside | Pink salt flats, crawler tracks, a black horizon; the Wishbone | Roots running off into space, drifting seed pods | Endless empty passenger balconies; the Wishbone | Thunderheads far below, weather balloons | Unfinished hulls hanging in the web; the Steam | Kelp forests, enormous passing shadows; the Chimes through the surface |
| Social | The Baths (steaming salt pools) | The Swing (hammocks strung between roots) | The Ballroom (a little mechanical orchestra) | Bandstand (a wind-powered organ) | The Quilt (a communal mending loft) | Listening Room (hydrophones) |
| Ships | The Trench (cut below the ice) | The Tendrils (grappling tendrils close round each hull) | Lifeboat Doors (the old launch bay) | The Mast (a windward mast with tether collars) | The Loom (it opens round the ship) | The Lock (a flooded lock draining round the hull) |
| Trade | Salt Steps (an auction on numbered steps) | Hanging Baskets (pick-your-own) | Baggage Claim (a carousel and claim tickets) | Weather Market (snapping awnings) | The Drawers (a wall of dispensing drawers) | The Tubes (pneumatic goods tubes from the seabed) |
| Band skin | BLUSH, PALE | MOSS, BRONZE | SIENNA, TAWNY | INDIGO, MIST | MAGENTA, IRON | ORBIT, COBALT |
| Makes | fuel | crops | rations | fuel | parts | rations |

Their exteriors follow "The ports from space": 256x224, the berth face at the left with five
**numbered** berths (ours the `# bay`, the rest `# berth x y`), guide lights, the structure running off
every edge, never seen whole. The planet ports (Bellweather, Undertow) are no exception: you see the
town's berths, not a planet.

## The sky field (16 Dec, replaces the landmarks below)

Tim, 16 Dec: the landmarks read as icons, several on screen at once. The sky should be quiet
background, like a skybox in EVE: "in the star field there might be 0, or 1, or very rarely 2
features... not obvious icons or obvious entities", and "the background objects do not need to
correlate one-to-one with regions or planets. It's just a texture", made of "multiple pieces of
artwork that sit on the starry sky", some large, some small.

So the sky is one texture over the whole map (`game/core/sky_field.gd`), a pure function of
position with a fixed seed, and new ports simply sit inside it:
- **Sky colour.** Each anchor of an 11-unit grid picks one of four near-black colours (NIGHT, SOOT,
  SABLE, GRAPE) or plain VOID, and the sky is the colour weighing most around her, solid. Tim, 17
  Dec: no dither in the steady sky (an earlier version dithered hues over VOID and read as a
  crosshatch). Crossing into a new colour, NAV wipes to it over 4 seconds as a thickening dither.
- **Pieces.** Astra's generic background art (`tools/art_src/space/field/`, exported to
  `game/art/space/field/`): three wisps, three hazes, a dust blot that hides stars, a dust lane, a
  star knot, two far smudges, the edge of a dark planet rising from the bottom, and six rocks that
  code scatters into asteroid fields. They're scattered over a 7-unit grid (60% of slots full),
  each seen within 2.6 to 4.2 units of its spot. At most two are in view, and usually there's one
  or none. Each slides in from the top or bottom edge as she nears it, so nothing pops in.
- **Bearing and turning.** A piece's place across NAV comes from its bearing against her heading:
  ahead on the right, abeam in the middle, behind on the left. When her heading changes (a new
  lane, or swinging past a port on an express run), the sky turns at about 7 degrees a second
  instead of jumping.
- **Compass.** A small pixel compass at NAV's right, under the menu chip, has its gold tip toward the
  chart's up, and turns as she does. The chart draws the same compass, fixed.

The chart no longer draws landmark marks. The landmark art below is kept but not drawn.

## Sky landmarks (retired 16 Dec)

Tim, 14 Dec: the things in the star field are map markers, so you can look past the stars and
think "I know that nebula, we must be near Kettle". Each region has one landmark, unlike any
other in silhouette and colour, and two distant galaxies are visible from everywhere as a
compass. How they move is in `docs/economy/README.md` ("The map and the sky").

| Landmark | Where | Kind | Look |
|---|---|---|---|
| The Lamp | Sunward, above Sunstead | The system's star | A hard white-gold disc with long YELLOW rays; nothing else is that bright |
| The Steam | Beyond Kettle Reach | Reflection nebula | Soft ICE and CYAN billows, like breath on glass |
| The Ember Veil | Beyond Cinder Cut | Dark dust cloud lit from behind | A black ragged shape with a RED and FLAME rim |
| Tallow | Over the trunk, between Brassmoor and Kettle | Ringed gas giant, near enough to grow and shrink | Banded SAND and COCOA, a thin tilted ring |
| The Wheel | Far, behind Brassmoor | Face-on spiral galaxy (compass) | NEBULA and LAVENDER arms, a bright core |
| The Needle | Far, opposite the Wheel | Edge-on galaxy (compass) | A thin VIOLET streak with a dust lane |
| The Wishbone | The Orchard, past Last Post (-21, -6) | A broken comet (15 Dec) | Two long diverging tails, LIME and CHARTREUSE, with ICE fragments between them; a tiny bright head |
| The Chimes | The Sound, past Undertow (30, -3) | Five eclipsing moons in a chain (15 Dec) | Five discs, each smaller than the last, each a different thin PEACH or APRICOT crescent on black |

The Wishbone (15 Dec) by Astra too, at (-21, -6) in `game/core/landmarks.gd`.
Painted by Astra, 14 Dec: grids in `tools/art_src/space/sky/` (each regional and near one in
two or three sizes drawn separately, plus a tiny dim chart mark), exported to
`game/art/space/sky_<name>.png`. Placement is `game/core/landmarks.gd`: map positions, sizes by
distance, and NAV's bearing rule. Regional landmarks are seen only within 12 map units, so seeing
one means you're in its region; Tallow sits on the shadow side of the trunk, so it passes below the
ship, clear of the Lamp. Comparison sheet: `docs/art/sky/landmarks_sheet.png` (round 1 of the Steam
and Ember Veil, before review: `docs/art/sky/round1.png`). The old looping backdrops are gone.

## The ports from space (NAV)

Tim, 15 Dec: the ports must be huge next to the ship, never seen whole, with many berths, and
one or two real ships docked. Astra redrew all four at 256x224 (`tools/art_src/space/port_<id>.txt`):
only the berth face and the structure behind it show, running off the top, bottom and right of
the picture. Each has five berths on its face (ours is the `# bay`, the rest `# berth x y`, copied
into `BAYS`/`BERTHS` in `game/ui/ship_view.gd`), and NAV draws up to two of the real ships in
port (`World.ships_at_port`) at the other berths, each always at the same one. Berth guide lights
and signs of life are motion layers (`tools/art_src/motion/port_<id>/`). Comparison sheet:
`docs/art/ports_big/comparison.png`.

## Adding a location
Add a column to the register first: kind, two dominant ramps and an accent nobody else has,
a shape family nobody else has, key light, outside, three venues that differ from every other
port's same slot, and a sky landmark if it's a new region. Then paint.
