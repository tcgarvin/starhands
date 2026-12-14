# Engine station: Burn

13 Dec 2026. The second duty station. Tim's Scurry prototype (knowledge/claude/scurry-*),
reframed as the ship's drive: a pulse of plasma (the burn) runs through the engine's conduit
and never stops; you turn conduit sections ahead of it. Code: game/puzzles/burn/,
game/screens/engine.gd.

## Why this one
Claude and Codex each wrote a take without seeing the other (claude-take.md, codex-take.md),
then Codex answered both (codex-rebuttal.md).
- Claude: Scurry -> Engine. The clock is the game itself (Tim's rule that duty stations have a
  working pace), Tim asked for this game and liked v1, it feels nothing like Shunt, and Engine
  feeds speed.
- Codex first: Critical Mass -> Engine (best reactor fiction, valves are a clear goal), Scurry ->
  Helm. After reading Claude's take it changed its mind: Scurry for Engine now, Critical Mass
  saved for a Reactor station on bigger ships.
- The old plan's Tumble -> Cargo was passed over: Tumble has no clock by design, and Cargo feeds
  no ship stat yet.

## A shift
- One floor (7 x 8 here, Scurry's was 7 x 9, to fit the console). Fill the DRIVE gauge before
  the burn dead-ends: each section run +1, a fuel cell +5, a crossing +5, BOOST multiplies.
- A dead end is a flame-out and ends the shift with partial credit (gauge share), unless a
  **breaker** is left (Codex's must-have): the burn pools in a socket where it stopped, holds a
  few seconds, you tap the socket to aim it, and it goes on. Two breakers to grade 5, then one.
  A shift saved by a breaker counts as a pass, not a cruise, for the rating.
- Scurry v2's rules otherwise: no path preview, the trail locks then lets go and is relaid,
  crosses and double bends are never relaid, bolts, slag (stones), boost stops itself with a
  tile in hand, the rim is all bends.
- Fairness (Codex): a floor whose start can't run 5 sections whatever you do is redealt.
- Settlement: the log is fixed 1/60 s steps plus taps and boosts; the game service replays it
  (ShiftRules.replay_burn). share = gauge, spare = how far ahead of a walking pace you lit it,
  rescaled so walking is a tight clear and boosting most of it is "clearly beating it".

## Curve (BurnCurve)
Grade 1 burns at 0.50 sections/s with a 6 s wait, trail 12, goal 30, first section joined.
Double bends at 2, bolts at 4, slag at 14. Each grade: +1.2% pace, +1 gauge, a section of
trail every 4 grades. Scurry's level 1 is about grade 10 here. Bots (game/tools/burn_sim.gd)
hold flat through grade 12 and decline slowly to grade 50; bots tap faster than people, so a
person's grade will sit lower, which the rating handles.

## Codex points not taken
- A lit predicted route and red marker at the break: Tim removed exactly that from Scurry v2
  ("sometimes the interesting thing is that you make a mistake"). The breaker covers the
  fairness worry instead.

## Open
- The room above is still the workshop (it lights up with the drive). An engine-room painting
  belongs with the aboard-ship views work.
- Ships ask one grade for any station they're joined at.
- Engine is open on ships with an engine seat (7 of 10). Aboard, you can move to another
  station's seat from its sheet (the robot there stands down).

## Rev 2 (13 Dec 2026): the exhaust port

Tim's first playtest: "It has a start, needs an end." The shift no longer
ends the moment the gauge fills. Each floor deals an **exhaust port** on the
rim (never a corner), at least 4 sections from the start at grade 1 and
further as grades rise (max 7). It sits shut behind a louvred shutter with a
red telltale and is a dead end like the hull. When the gauge fills, the
lamp goes green, the port opens (blue blast cone, chevron pointing out), and
the shift is cleared when the burn runs out through it, from any side. A
full gauge that flames out before the port pays 90%.

The run out made every grade harder for the bots, so the curve was eased to
keep it long and gentle: gauge 28 + 0.8 a grade (max 80), trail a section
longer every 5 grades (max 24), bolts every 8 grades, slag every 14, grace
shrinking half as fast. Bots now path to the open port round slag and trail.

## Rev 3 (14 Dec 2026): 7x7 at 23 px

Tim: make the floor 7x7 and every section a pixel bigger. Sections are 23 px
with a 7 px conduit (a two-pixel core), so the board is 167 px square and
the housing 15 px shorter, giving the room above more height. The smaller
floor crowds faster, so the gauge grows 0.6 a grade (max 70) and the trail
starts at 11, a section longer every 6 grades (max 21).
