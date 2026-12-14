# Brief: unlock cards (visual tutorials as the sign of progression)

Spacehands (this repo). Three duty puzzles: Electrical = Shunt (game/puzzles/shunt,
ShuntCurve), Engine = Burn (game/puzzles/burn, BurnCurve, docs/engine/README.md), Helm =
Sweep (game/puzzles/sweep, SweepCurve, docs/helm/README.md). Each curve has a "fresh" key
naming what's new at a grade; nothing shows it. Today each shift opens with a text-only ready
card (see game/screens/helm.gd _show_ready). Grades move slowly (StationSkill: +1, +0.5,
+0.25 per cleared shift depending on margin, a little down on poor shifts), so a steady player
gains roughly a grade every 2-4 shifts early, slower later.

Tim, today: "We did a lot of work on the tutorial in the pre-pixelized versions of the
puzzles, including animations. I wonder if we invest there, make our intros/tutorials way
friendlier, and use the very fact of that pop up as a way for users to get the hint that
they're unlocking new things in the puzzle. There's probably a whole thing we need to do to
make sure there are enough unlocks and that we're spacing them appropriately for each puzzle.
We want the tutorials to focus on visual learning, not walls of text. Those tutorial popups
can take up more of the screen, too. Probably centered vertically."

The old JS how-to (knowledge folder: shunt-how-to-play.md, and the How to play lines in each
*-design.md): cards, one at a time, each a tiny board of the REAL engine playing itself in a
loop with a white ring for the finger, one headline, at most one line under it. Tim asked for
that after calling a wordy how-to unreadable.

Also in the knowledge folder: each prototype's design notes list mechanics that were cut or
not yet ported (Hunch's Lantern and Recall items; Shunt's dud, peek; Scurry's specials...).

Give your independent take (600-1000 words):
1. A per-puzzle unlock schedule (grade: what unlocks), for Shunt, Burn and Sweep, from grade 1
   to ~40. How many unlocks, how spaced, and what kinds (new challenge vs new tool/helper vs
   a variety twist that isn't harder). Use what each curve already has, move things, and
   propose new unlocks where gaps are too long. Stay within each game's design (no strays).
2. What the first shift's intro is (how many cards) vs a later unlock card.
3. The unlock card itself: layout on a 180x320 portrait screen, what plays, how it's dismissed,
   whether it can be replayed (a manual/logbook?), how it marks "new".
4. What you'd avoid.
