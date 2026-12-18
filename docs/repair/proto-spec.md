# Stitch: prototype spec (Fable, 18 Dec 2026; for Codex's review)

One page, `docs/repair/proto/stitch.html`, in the Balance shell: canvas, portrait, stats Grade / Plate n/6 / Score, Help, end banner. **(?)** marks calls I'm unsure of.

## Board
- A crack is a graph on a jittered 5x7 lattice, joined by crooked lines. Studs at every end and junction, plus one on a bare ring. Bends are not studs.
- **Par** = sum over each separate crack of max(1, odd studs / 2). Per crack, not per plate: two hairlines are par 2. Computed in code.

## Rules
- **Strike:** thumb down within 56 px of a stud with open crack. The head runs along open crack, forward only.
- **At a junction** the head waits, then takes the open exit nearest the thumb's bearing (within 60 degrees, thumb 20 px out). Passing through a stud repeatedly is fine.
- **Welded seam is closed to the torch**, hot or cold. No retracing; otherwise every plate is two strikes.
- **Overheat: off by default (?).** On a graph, "crossing a fresh seam" can only mean pushing into one, which is a thumb slip, not a decision. Default: the head refuses. Toggle on: 0.5 s of pushing trips the torch, ends the strike, costs 3 s of warmth.
- **A stretch commits at the next stud.** Lift mid-crack: the bead glows 0.5 s; touch near it to continue the same strike, else it fizzles back to the last stud **(?)**.
- **A strike ends** on lift, or at a stud with no open exit. It counts if it closed a stretch.
- **RESET** re-cracks the plate, strikes to zero, unlimited; the clock keeps running and FIRST GO is lost. No other undo.

## Time and scoring
- **Warmth** bar starts at the first strike, so looking is free. Drains over 30 / 26 / 22 s (grades 1 / 2 / 3); each later strike costs 1.5 s. Empty fails nothing.
- At par: **SOUND** 100, up to 50 for warmth left, 25 **FIRST GO** (no reset). Par + 1: **PATCHED** 60. Worse: **ROUGH** 30.
- Over par: ring the stud where the losing strike ended (strikes used + par of what's left > par); SHOW PAR replays a par solution as dotted strokes. Toggle: warn live **(?)**.
- +1 grade for five plates at par. Never demote. Picker 1-5.

## Six plates
Hand-authored for grades 1-3 (18 node and edge lists), randomly mirrored. Grades 4-5 and FRESH PLATE are generated: random tree on the lattice plus 0-2 loop edges, par 2-4 **(?)**.

| # | Shape | Par | Teaches |
|---|---|---|---|
| 1 | Hairline, three bends | 1 | Drawing |
| 2 | Fork (Y) | 2 | One strike isn't always enough |
| 3 | Loop with a tail | 1 | Take the tail first from the junction: stranded |
| 4 | Hairline plus a separate looped crack | 2 | Par adds per crack |
| 5 | Two loops joined by a bridge | 1 | Cross the bridge early: stranded |
| 6 | Box, one diagonal, two whiskers | 3 | Planning the lot |

Grade 2 adds a whisker or loop to each (par to 3). Grade 3: 9-14 stretches, par to 4, plate 4 has three cracks.

## After plate six
Banner: score, six tiles (strikes/par, mark), promotion, then:
- **FRESH PLATE**: one generated plate, unscored, repeatable.
- **BEAT PAR**: replays this shift's over-par plates; if none, the slowest.
- **LEAVE POST**: shift logged, title card.

Tally each choice locally and show the counts in Help.

## Feel
- Plate fills the top two thirds; stars drift behind open crack only.
- **Thumb (?)**: default Offset, head aims 64 px above the thumb, fading in over 0.3 s. Toggles: Direct, Loupe (magnified inset).
- **Torch speed (?)**: limited to about 1.5 plate widths a second, for weight. Toggle: free.
- Snapping: the thumb can be anywhere; only bearing and progress matter.
- Bead orange, silver in 1.2 s. Last stretch: starlight pinches out, short hold, clunk, plate drops 2 px.
- WebAudio: hiss while welding, tick per stud, fizz, clunk. Mute in Help.

## Help toggles
Overheat (off / on), Thumb (offset / direct / loupe), Torch speed (limited / free), Par warning (at end / live).

## Watch
Does Tim plan before striking once he knows the odd-stud rule? RESET or accept PATCHED? Which button after plate six?
