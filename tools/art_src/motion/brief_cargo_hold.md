## This run: the tug's cargo hold works while you're at the Cargo station

Cargo is now a duty station (docs/cargo/README.md will describe it; game/screens/cargo.gd): in port,
the hand works the transfer lift (a Logjam-style puzzle under the picture). The picture above is the
tug's hold, foundry_tug/deck_cargo (you already gave it a tie, a strip light end and an alert beacon;
keep those). The room should react to the work. Two new state keys, set by the cargo screen:

| key | meaning |
|---|---|
| working | true while a Cargo shift is running in this room (the hand stands at x~100, feet y 91) |
| hoisting | true for about 1.6 s each time a tier of crates is lifted out in the puzzle (it can come again before the 1.6 s is up, often in a burst) |

What I'd like (subtle, your call on the details):
1. While working: the hold's work lighting comes up a touch, or a control lamp / lift panel shows
   it's live (something small that says "the lift is running"), and some low-key background life
   (a cargo net swaying, a strap ticking, a status lamp blinking) that reads as port work.
2. While hoisting: a short, satisfying beat that reads as "a load went up": e.g. a hook or chain
   from an overhead rail jerks up with a strapped crate, or a hatch in the ceiling opens and a load
   rises through it, or the stack's top crate is lifted. It must look good repeated quickly, and
   fall back to rest cleanly when hoisting goes false (a prop with when {"hoisting": true} vanishes
   the moment the state drops, so design the loop to read even if cut short).
3. Nothing when not working (the room is as now, e.g. aboard in flight).

Use "when" with these keys (they combine with underway/alert). No new code. Build, then write
astra_out.md for deck_cargo. Don't touch any other painting.
