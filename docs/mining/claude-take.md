# Mining: Claude's take

## The puzzle: Tumble, reframed as cutting a tumbling rock
Tumble (build/knowledge/tumble-design.md) is the SameGame-type: tap a touching group of two or more
of one kind and it goes, everything slides to the low side, a group is worth its size squared, the
tray can be tipped (three tips, earn more with big groups), nothing refills, and the bar is dealt
as a share of the dealer's own line so every bar can be filled. It was passed over for Cargo
because it has no clock. Mining is where it belongs: the tray is a rock held in the rig's grapple,
the kinds are seams of ore, the low side is where the rig's spin pulls the rubble.

**The time component: the rock spins.** The rock tumbles slowly in the grapple: every SPIN seconds
(20 s at grade 1, 2% shorter a grade, floor 9 s) the low side turns a quarter clockwise by itself,
and everything slides. It's predictable (a dial shows the next low side and the time to it), so
it is a free tip on a clock: cut this group before the turn, or wait for the turn to bring two
seams together. Thruster tips (the old tips) are spent to choose the low side yourself and reset
the spin dial. Each rock is held for a fixed number of turns (6 at grade 1) before it drifts out
of the grapple; what you cut is kept. Clear the hopper bar before then and the rock is done early:
blocks left are bonus ore.

A shift is 3 rocks (like Hoist's 3 batches). No lives: a rock that drifts off is just the next rock.

## What a shift does for the ship
Same shape as Hoist, which Tim liked: **concrete completion, not a multiplier.** On the field the
ship's robots fill her hold at a steady pace that takes exactly the timetabled mining dwell. Ore a
hand cuts is ore the robots don't have to, so she heads home sooner (World.dwell_secs folds mining
events exactly as it folds cargo events). Ore per trip stays her hold size; hands raise ore per
day by shortening trips. One rock cleared = its hopper's worth, about 4 to 8 crates; a good shift
about 15 to 20 crates off a hold of 120 (a few minutes sooner, like Hoist).

## Voyages
A mining ship runs a two-ended route like any other, but one end is a field, not a port:
Cinder Cut <-> **the Scree** (an asteroid field in the Ember Veil, map (5, 8.5), 2.5 units out).
The timetable gets per-end dwell: load at Cinder (20%: Hoist unloads ore and loads stores), leg out
(10%), mine at the Scree (60%: the mining dwell), leg home (10%). Two ships, quick and slow:
- **Pickaxe** (quick): cycle 3 h. Load 36 min, 18 min each way, mine 1 h 48 min. Hold 80.
- **Grubstake** (slow, big): cycle 5 h. Load 1 h, 30 min each way, mine 3 h. Hold 160.
Seats: electrical, engine, helm (speed the legs), cargo (loading), and two mining seats.
Mining is docked-only at the field, like Cargo is docked-only at ports.

## Economy
Cinder's "the cut" production drops to a trickle (20/day, the old hands working the face) and the
mining ships bring the rest (about 90/day at robot pace: 80 x 8 + 160 x 4.8 per day). A delivery
is capped by warehouse space, so a full shed still stops the miners. Rerun economy_sim; the bounds
test must still pass. Contracts and the Exchange need no change: ore is already ore.

## Always playable
Mining is always open:
- aboard a mining ship at the Scree: the real thing;
- at Cinder Cut: **the Face** (the cut's own face, in the port), nominal pay, any time; it adds a
  little to Cinder's ore (the trickle above is what the face makes, so that's consistent);
- everywhere else (and aboard any ship): **sample rock** at the assay bench, nominal pay, trains the
  grade.

## Names
Station **Mining**; puzzle **Hew** (one-syllable verbs like Shunt, Burn, Sweep, Hoist); field the
Scree; ships Pickaxe and Grubstake.

## First build
World: per-end dwell and the field location; the two ships; mining events folded into the field
dwell; ore delivered on arrival at Cinder into the warehouse. The Hew puzzle with curve, bots and
sim, the screen (room above: the rig's grapple through a window onto the rock), help pages, report
chit "18 CRATES CUT · 3M SOONER". Economy rerun. Robots first, so the ships run before any hand
plays.
