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

## Sky landmarks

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
