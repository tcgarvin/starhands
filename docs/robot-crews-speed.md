# Robot crews, ship speed and what a shift is worth to the ship

Draft, 13 Dec 2026, revised after Codex's critique (docs/robot-crews-codex.md).
Built for Electrical: game/core/ship_stats.gd, World timetable, GameService.

## Changes of 15 Dec 2026 (Tim, with ship ownership)
- Robots fly at half the pace; every station flat out is x80 (`range` 79), which is 40 times the old robot pace (it was 10).
- What's left of a boost when she docks carries over to her next crossing (`World.chain`); it still fades by half every
  five minutes in flight.
- A station's boost is all its seats' together, up to the cap, not their average: a second hand adds, an empty seat
  costs nothing.

## Changes after Codex
- Formula is `speed = 1 + RANGE x weighted_boost`, boost 0..1 per seat over
  the robot (same thing, cleaner knobs: robot pace, max multiple, per-station
  weights are independent).
- Seats average within a station before weights (two electricians don't
  tip the balance).
- While only Electrical has a puzzle, weights cover only built stations
  (`only_built`), so the full x1..x10 range is testable now. Electrical's
  share drops automatically as Helm and Engine arrive.
- Boosts hold while docked, so a dockside shift charges her for departure.
- Arrival is solved in closed form between events (bisection), no stepping.
  Worked voyages fold into the timetable anchor an hour after arrival.
- A shift is tied to the voyage and seat it started on; the server's clock,
  not the client's, says how long it took.
- The chit leads with the ship: "BROUGHT HER IN ~2M SOONER", station % and
  speed before/after, "FULL" at the cap.
- Robot legs are 4x the old legs (old leg times were full-crew-ish); a hand
  alone on Electrical at grade 1 holds about x5-6.

Tim's ask: Tim's ask: no fake players on ships. Every ship is kept
moving by robots, which are slow; a hand who teleports aboard takes over a
station from its robot and speeds the ship up. A full, rested, skilled crew
should be about 10x a robot ship. The post-shift chit shows what you did for
the ship. Everything below is data, so we can tune it forever.

## Words
- **Robot**: the ship's own droid at a station ("bot" on the roster). Always
  there, never tires, works at the robot floor. Not a person, no name.
- **Station output** (0..1): how well a station is being worked right now.
  Robot floor 0.10. A hand's shift raises it; it fades back to the floor.
- **Ship stat**: speed first. A stat is a weighted mix of station outputs.

## The model
1. Each ship has, per station, an output level `L`. With nobody on it,
   `L = floor` (0.10).
2. A finished shift adds `gain = GAIN x quality`, capped at `CAP` (1.0).
   `quality = performance x grade_factor x rested_factor`:
   - performance: cleared 1.0 (+ up to 0.2 for spare charge), else
     0.8 x lit share.
   - grade_factor: 1 + 0.08 x (grade - 1). Higher grade panels are worth more.
   - rested_factor: 0.5 + 0.5 x rested. Tired hands still help, half as much.
     (Hidden, like the rested pay bonus: no visible meter.)
3. Above the floor, `L` decays exponentially back toward it: half-life
   `HALF_LIFE` (5 min). So output is a fading boost, refreshed by working.
4. `speed stat = sum(w_s x L_s) / sum(w_s)` over the stations the ship has.
   Weights live in one table (`STAT_WEIGHTS`): speed = helm 0.35,
   engine 0.35, electrical 0.30, cargo 0 (cargo will feed other stats).
   A ship without a helm spreads speed over what it has, so on a small ship
   each hand matters more.
5. Ship speed = `speed stat / floor` times robot speed. All robots: x1.
   Every station at 1.0: x10. That's the 10x, and it's just `1 / floor`.

Additive on station output, not multiplicative on speed: stacking stays
linear and readable ("Electrical 10% -> 70%"), several stations feed one stat
through weights, and no combination runs away.

## Voyages become distance, not time
Today a leg is a fixed time and a ship's position is a pure function of the
clock. Now a leg is a **distance**; the robot crossing time is the old leg x
`ROBOT_LEG_SCALE`. Position stays deterministic: a voyage's arrival is a pure
function of (departure time, distance, the list of shifts worked on it). A
server replays the same list. Ships nobody touches still run on the
closed-form timetable, so a week away is still one calculation. When a voyage
with work on it ends, the ship's timetable re-anchors at its real arrival.

Each shift becomes an event on the voyage: `{t, station, gain}`. Arrival is
found by stepping the speed curve from departure (cheap: minutes of game time,
a few hundred steps).

## Teleport, not shuttles
Joining a ship underway is a teleport (log: "teleported aboard"). Every
station on every ship is always staffed: by a robot, or by a hand who has
stood the robot down. One hand per station seat. Signing on before
departure works the same way. NPC hands no longer sign on to ships.

## Pay shouldn't punish speed
The berth wage was per minute in flight, so a faster ship paid less. Now it's
a **fare per leg**, paid for the share of the distance you were aboard for.
Shift pay is unchanged (base always full, rested bonus on top).

## The chit
Under the pay, a "FOR THE SHIP" block:
- `Electrical 12% -> 71%`
- `Speed x1.3 -> x2.9`
- `Brings her in ~4 min sooner` (arrival with your shift minus without it,
  computed by the same replay).
Docked (dockside shifts): "Charged for departure" with the level she'll leave
at, or nothing if it fades before she casts off.

## Tuning knobs (one table, ShipStats.CFG)
floor 0.10, cap 1.0, gain 0.13, half-life 300 s, rested factor 0.5..1,
grade +8%/grade, spare bonus 0.2, stat weights per station, robot leg scale.
Targets: a grade 1 rested hand working back to back holds a station near
55%; a strong hand ~80-90%; a tired one ~35%. One shift alone is worth a few
minutes on a typical leg.

## Open questions for Tim
- Name for robots: "bot", "droid", "drone", "tin hand"? (Draft uses bot.)
- Should a shift during the dwell (dockside) carry into departure? Draft: yes,
  it's the same decaying output.
- Later: does the ship owner (or the voyage) pay hands by contribution, like
  Puzzle Pirates booty shares? The fare-by-distance is the simple stand-in.
