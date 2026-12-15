# Your port: Last Post (id lastpost)

Read `tools/art_src/v4/brief_orchard_common.md` first (the contract, files and checks); this is
the port-specific part. `<id>` is `lastpost`.

## Who Last Post is
A retired colony liner, moored for good at the far end of the Orchard, a hundred years after her
last passenger. The ballroom is still polished; old stewards in livery keep her as she was;
visitors come in their best. Her passenger kitchens make rations (from crops). Faded grandeur,
loved and kept, not a wreck: polished wood, worn carpet runners, brass-free (Brassmoor owns
brass) fittings in COCOA wood and PEACH leather, numbered doors.

- **Primary PEACH (CHESTNUT SIENNA PEACH APRICOT): yours alone.** Secondary COCOA (ESPRESSO
  COCOA BRONZE TAWNY): polished panelling, parquet, leather. Accent RED (WINE CRIMSON RED ROSE)
  for carpet, velvet ropes, livery, a few lamps. Neutrals for darks; space is VOID. Avoid BRASS
  and GOLD as materials (Brassmoor's); BRONZE and TAWNY can do the metal trim.
- **Shape family: ranks of tall rectangular doors and deep lintels.** Long repeated rows of tall
  doors, door frames with deep heavy lintels, rectangular panels, recessed bays, pilasters. Tall
  verticals with heavy horizontals above. No arches (Sunstead), no domes, no round portholes
  (Brassmoor), no diagonals (Cinder).
- **Key light: soft peach light from one long wall of windows**, low and sideways, raking across
  the floor in long tall rectangles of light (one per window) with soft shadow between, dust in
  the beams. Warm, gentle, mid-value overall: not Brassmoor's lamp pools in a dark hall, not
  Sunstead's overhead glare.
- **Outside:** endless empty passenger balconies along the liner's flank, receding; the Wishbone
  (a broken comet: two long diverging LIME/CHARTREUSE tails, ICE fragments between, a tiny bright
  head) through the windows; a small one is fine.
- Band skin: **SIENNA and TAWNY**. UI skin in `game/data/locations/lastpost.json` (read only).

## The venues (art names from game/data/locations/lastpost.json)
1. **The Ballroom** (social) `lastpost_ballroom`, size "full": the polished parquet floor
   (COCOA/BRONZE boards with a long reflection of the windows in it), the long wall of tall
   windows onto the balconies and the Wishbone, a little **mechanical orchestra** on a dais (an
   automaton band: a drum, a bellows, a pianola, a violin arm: small, many readable parts, the
   room's focal point), a velvet rope, small tables with lamps, a dance card left on a chair, a
   steward's trolley with glasses, a chandelier made of tall rectangular crystal drops (not
   round), a clock. 4-6 feet.
2. **The Lifeboat Doors** (ships) `lastpost_doors`, size "mixed": the old launch bay: a rank of
   tall numbered lifeboat doors along the liner's flank, one standing open onto space (WINDOWS,
   pure VOID, so real ships pass outside) with a ship (Dray or Courser) moored in the old
   lifeboat cradle and davits, a launch rail, painted door numbers, an old muster board with
   passenger names, life rings stacked (the one round thing allowed), a steward with a clipboard
   implied by a desk and lamp, a velvet-roped gangway. 2 feet, plus speck lanes.
3. **Baggage Claim** (trade) `lastpost_claim`, size "mixed": a baggage carousel (a long flat
   belt with a heavy rectangular hood and destination plates, trunks and cases riding it), claim
   tickets on a spike and a wall of numbered pigeonholes, a claim desk with a bell and ledger, a
   price board of the four goods (FUEL, RATIONS, PARTS, ORE) as an old departure board with
   flip letters, labelled trunks stacked, a porter's trolley. 2 feet.

## The port from space
The liner's flank, enormous, never seen whole: a tall wall of hull in PEACH/SIENNA paint, faded,
with **ranks upon ranks of tall rectangular doors and balconies** (tiny, 1-2 px windows and door
slots in long rows, deck after deck), deep lintel lines between decks, and five **berths as
open lifeboat doors** at different heights on the left face, each with davit arms, guide lights,
a painted number. The hull runs off the top, bottom and right; deeper in (right), superstructure
and a funnel base or promenade decks, quieter. Must read as a ship's side (not a station) at a
quarter size, unlike the other ports.
