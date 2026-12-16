# Cargo station: Hoist

**Changed 15 Dec 2026 (Tim):** Cargo has no seat. In port everyone aboard, or ashore at the dock, can load at once, each on
their own puzzle, all drawing on the one manifest; under way everyone has a flight station (`World.has_work`, the
"everyone" flag in `World.STATIONS`). Each ship got a second flight seat in its place.

14 Dec 2026. The fourth duty station, and the first worked only in port. Tim's Logjam prototype
(docs/cargo/logjam/, copied from the project knowledge folder) reframed as the tug's transfer lift
between the dock and the hold. Code: game/puzzles/hoist/, game/screens/cargo.gd.

## What Tim asked for
- "A puzzle available before launch and after landing": load supplies and contract cargo; unload
  contract cargo and anything she's selling.
- "Robots can get it all done, but star hands working the duty make it go much faster."
- "Maybe it's not speed that increases like a multiplier, maybe it's actually a concrete completion
  of some of the stuff to be moved."

## The manifest (the stat Cargo feeds)
- Each turnaround (a ship's dwell in port) has a manifest of crates: unload first, then load
  (ShipInfo.HULLS manifest/unload: freighter 45, hauler 36, salvager 45, tug 60, barge 96, miner 120;
  Codex's numbers). Ships without a Cargo seat just refuel and keep their fixed dwell.
- Robots work the manifest at a steady pace that takes exactly the timetabled dwell (one crate every
  dwell/manifest seconds, 20 s on Molly's Folly).
- A Cargo shift's gold crates are real crates off the manifest (only what's still on it counts),
  stored as a voyage event {t, station: "cargo", crates}. World.dwell_secs folds those events:
  every crate takes its robot time off the dwell, so she casts off sooner; as the last crate goes,
  at the earliest. The timetable stays a pure function of events, as for speed.
- Cargo is outside ShipStats (Codex): it never touches speed. It's "docked_only": not a berth you
  sail in, not offered underway, refused in flight ("the hold stays lashed till port"). Aboard in
  port, tapping Cargo drops you straight into it from your berth; in flight the station sheet says
  when she docks.
- SHIP view stores follow the turnaround (ShipInfo.supplies with World.turnaround): the hold empties
  while she's unloaded, then fuel, rations, spares and the hold fill as she's loaded. The STORES well
  says "unloading/loading · N crates to go".

## A shift
- The bay is 8 wide, 10 tiers deep. Drag a crate sideways (or tap it, then tap open floor); it stops
  at anything in the way, and anything with nothing under it drops. A full tier is a lift load: the
  crane takes it. After every move the lift brings the waiting tier (shown under the grille) up.
- The lift clock is the working pace: 20 s at grade 1, 2% shorter a grade, floor 8 s. It waits for
  the first move of each batch. HOLD TO PASS (half a second) calls the next tier now; a tap only
  says what it does (Tim's Logjam note).
- The job: gold crates, in 3 batches (Logjam's levels). A batch's first gold crate is in the bottom
  tier, the next waiting, the rest come up one a tier. Move a whole batch and the lift clears down
  (everything above the lowest 3 tiers goes). A shift is capped by what's left on the manifest, so
  the last few crates of a turnaround make a short shift that sends her off.
- Chains (Logjam's rule): a second clear in one move also grabs the lowest gold crate, a third two
  more. Slings (kegs) take the tiers above and below; ballast (snags) can't be slid.
- Ends: all gold crates moved, the stack pushed past the hatch, or she casts off under you.
  share = gold moved / gold dealt; spare = how far below the hatch the stack stayed (peak tier).
  Log [["s", n], ["m", id, x], ["p"]], replayed by ShiftRules.replay_hoist.
- The chit leads with what it did for her: "12 CRATES MOVED · 4M SOONER", crates still to move, and
  when she casts off.
- The room: the tug's hold (Astra): while you work, the left shutter is open on the lift shaft with
  its pilot lamps; each tier lifted sends a strapped crate up the shaft (states working, hoisting).

## Curve (HoistCurve)
Grade 1: 3 batches of 3, 3 tiers dealt, one-bay crates common. 2: slings. 3: 4 tiers dealt.
4: 4 a batch. 5: ballast (more at once every 10 grades). 10: 5 a batch, 4 tiers stay. 20: 6.
30: 7, 5 tiers stay. 40: 8. One-bay crates thin and four-bay ones grow with grade, at a quarter of
Logjam's pace. Bots (game/tools/hoist_sim.gd, a quarter of moves slow): the first-timer stand-in
(60% random) clears 65% at grade 1, ~55% at 5-10, 20% at 20; the one-move bot 92% at 1, ~80% to
20, 25-40% at 30-40. Its spare is 45% at grade 1 falling to ~15%, so ratings climb a quarter to a
half grade a shift early and settle.

## Claude and Codex
Both takes are in this folder (claude-take.md, codex-take.md). Agreed: Logjam, one puzzle with
loading and unloading as the direction of the work, not two rule sets. Codex's ideas adopted: only
gold crates are manifest crates (one gold crate = one crate, no conversion), batches with the
clear-down relief inside one shift, the chit's headline, keeping Cargo out of ShipStats. Claude's
kept: slings/ballast names, capping a shift by what's left. Not built yet: Codex's preview of the
second clear in a softer colour (Tim found chains a windfall in Logjam; worth trying if he wants
them findable), committing clears against the manifest live while two hands work at once.

## Restowing (Tim, 14 Dec 2026: every puzzle is always playable)

When no manifest needs a hand, Cargo is still there in any port's sheds: the
same Hoist shift, uncapped, settled as **restowing**. It pays a nominal wage
(`GameService.RESTOW_PAY` = 10 CR rested; every ship pays 14 or more), trains your grade,
and does nothing for any ship.

- Aboard, Cargo drops you straight into the puzzle only while she's docked
  with crates left on her manifest. Underway or after her turnaround, there
  is no restowing aboard (Tim, 15 Dec 2026: a ship with nothing to move
  won't pay for it; "packs tighter" was judged too subtle). The Cargo sheet
  says why (`GameService.cargo_idle_why`) and the crew board reads
  "next port".
- At any port, the Cargo sheet lists ships that need loading first, then
  always a **<Port> sheds** card (context `{kind: "warehouse", port}`) to
  restow the stacks with no ship involved.
- The tally reads RESTOW, the manifest gauge stays dark, and the chit reads
  HOLD RESTOWED · nominal pay.

## Chains play as beats (Tim, 14 Dec 2026)

Tim: everything cleared at once and you couldn't tell why. The board now
keeps its own picture of the hold and plays a move's events one beat at a
time, as Logjam did: the slide, the fall, each full tier marked and held
(cream for the first, gold for chain links) before the crane lifts it out,
what was above drops, the next tier is marked, and so on; then the new tier
comes up and anything it sets off plays on as part of the same chain. Each
link is called out on the board (TIER LIFTED, CHAIN x2, +1 GOLD, THE CRANE
TAKES 1 GOLD, BATCH MOVED). Input and the lift clock wait while a move plays
out. Timings are the `T_*` constants in `hoist_board.gd`.
shots/cargo_chains.gif is a bot playing it.
