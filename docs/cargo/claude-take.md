# Claude's take (written before reading Codex's)

**Mapping.** The board is the hold seen side-on, 8 bays wide, 10 tiers deep. Logs are crates
(1-4 bays long, colour = length). A full tier from wall to wall is lashed as one load and the
crane takes it: lifted out to the dock when unloading, swung down into the deep hold when loading.
What rises is the cargo lift bringing the next tier up from the ramp. Key logs are the job's
crates: gold contract crates, plus (unloading) crates the owner is selling and (loading) supply
cans for her stores. Kegs become a cargo sling (its tier takes the tiers above and below with it).
Snags become ballast blocks (bolted down, can't be slid, fall, go with their tier).

**Load and unload are one puzzle, two words.** A turnaround is the dwell: the first half
unloads, the second loads, measured by turnaround work done (robots at x1, hands faster). The
shift's goal line, crate tags and the room's crane say which. No second rule set to learn.

**Stat: turnaround, as real crates (revised after Tim's second note).** Each dwell has a
manifest: unload N crates, then load M. Robots move one crate every ~20 s, so robots alone take
the whole timetabled dwell. A hand's shift moves the crates the puzzle actually cleared (every
crate in every full tier the crane took), and those come off the manifest. She casts off when the
manifest is done: depart = dwell start + robot time for what's left after hands' crates. A pure
fold over the voyage's cargo events, so the timetable stays a function of events. A hand moves
~2-3x a robot's pace, so two or three hands halve the turnaround. The SHIP stores fill as the
loading half proceeds and the hold empties as unloading does.

**A shift** = one Logjam level: free the goal's key crates. Ends cleared, or topped out (the
stack hits the hatch). share = keys freed / goal; spare = headroom rows left. Clock: Logjam's
row clock (the lift comes up anyway), plus hold-to-pass.

**Curve.** Grade 1: 3 keys, short crates common, 22 s; slings from 3, ballast from 8; long
crates rise slowly; clock 1%/grade to 9 s floor; keys 4 at 5, 5 at 12, 6 at 20, 7 at 30.

**Risk.** Turnaround changing the timetable surprises players holding berths; and loading vs
unloading may feel like a label only.
