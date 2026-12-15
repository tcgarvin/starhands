# Your port: Milkglass (id milkglass)

Read `tools/art_src/v4/brief_orchard_common.md` first (the contract, files and checks); this is
the port-specific part. `<id>` is `milkglass`.

## Who Milkglass is
A salt-cutters' town on the frozen pink salt sea of a small moon, in the Orchard (old settled
space, beyond Brassmoor). Under the salt is ice, which they melt and crack into fuel: it makes
fuel. Salt cutters in goggles and padded suits; bathers in the steaming salt pools. The sky is
black (no air) with a hard horizon; the moon is small, so the horizon curves a little.

- **Primary SHELL (CLAY BLUSH SHELL IVORY): the pink salt. Yours alone.** Secondary STEEL
  (STEEL HAZE MIST PALE): cut faces, frost, goggles, machines. Accent ICE (DEEPSEA GLASS FROST
  ICE) for the ice under the salt, meltwater, steam. Neutrals for darks; the black sky is VOID.
- **Shape family: thin horizontal strata, stepped shelves.** Salt beds in fine level bands (1-3
  px layers in alternating CLAY/BLUSH/SHELL/IVORY), terraces and benches cut as steps, long low
  buildings, ledges, slabs stacked flat. Level lines everywhere (Cinder Cut owns diagonals;
  Sunstead owns arches; Kettle owns cylinders and domes; Brassmoor owns big curves). No arches,
  no domes, no round portholes.
- **Key light: near-white daylight thrown UP from the salt**: the floors are the brightest thing
  in the room (IVORY, PALE), undersides of shelves and ceilings are lit from below, shadows fall
  upward and in under ledges. The brightest floors in the game. Greyscale mean should be high,
  but distinct from Sunstead (Sunstead is overhead gold sun; Milkglass is cold-pink glare from
  below against a black sky). Keep real darks: the black sky and deep cut shadows give contrast.
- **Outside:** pink salt flats, crawler tracks, a black horizon. The Wishbone (a broken comet:
  two long diverging LIME/CHARTREUSE tails, ICE fragments between, a tiny bright head) hangs in
  the black sky over the flats; a small one is fine in a venue sky.
- Band skin: **BLUSH and PALE** (e.g. a BLUSH face, PALE trim line). The UI skin is in
  `game/data/locations/milkglass.json` (read only).

## The venues (art names from game/data/locations/milkglass.json)
1. **The Baths** (social) `milkglass_baths`, size "full": steaming salt pools, the town's social
   heart. Stepped pools cut in level terraces (shallow to deep), ICE-blue water with FROST
   highlights and wisps of steam rising (hand-placed, a few curling columns), towels on racks,
   goggles hung on pegs, a heater or pump with pipes, a bench shelf, slippers left at the edge, a
   drinks shelf or tea urn, a tally of bath tokens, a window strip onto the salt flats and black
   sky. People at the pools' edge and on the benches: 4-6 feet.
2. **The Trench** (ships) `milkglass_trench`, size "mixed": a long berth cut down below the ice:
   the ship sits in a slot trench with stratified salt walls on both sides (the cut shows the
   strata and the ICE layer underneath), the black sky and a strip of open space above (WINDOWS
   there, pure VOID, so real ships pass). A moored ship (Dray or Courser) lowered into the slot,
   held by flat clamps or slings from a level gantry beam (not Brassmoor's arch gantry: a straight
   flat beam across the trench), fuel lines of melted ice (ICE-tinted pipes), salt-crawler at the
   lip, ladders down the strata, cut blocks stacked flat. Walking plane on a ledge in front: 2 feet,
   plus speck lanes behind.
3. **Salt Steps** (trade) `milkglass_steps`, size "mixed": an auction on numbered steps: a wide
   stepped amphitheatre of salt benches climbing upward in level tiers, each step painted with a
   big number, cut salt blocks and fuel cans lotted on the steps with chalk tickets, an
   auctioneer's lectern with a gavel and a bell, a price board of the four goods (FUEL, RATIONS,
   PARTS, ORE) in the port's colours, crates, a scale, a hanging lamp or two. 2 feet.

## The port from space
Not a planet, a berth face. The edge of the salt sea where it breaks off into a sheer stratified
**salt cliff** (the moon's surface seen edge-on, the flats on top running off the right, black
sky above the top-left can be a small pocket only; the structure must fill most of the frame):
strata in fine level bands, the town built into the cliff as long level galleries and stepped
terraces, five **berths cut into the cliff face as level slots** (trenches seen end-on) at
different heights, each with guide lights in a level row, a flat gantry beam and a number. Ice
showing as ICE/GLASS bands deep in the cut; steam venting; a crawler on the top shelf; window
rows as 1 px dots in long level lines. Up-lit undersides. It must read pink and level at a
quarter size, unlike Sunstead's vaults, Kettle's tanks, Brassmoor's ring and Cinder's rock.
