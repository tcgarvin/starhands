# Unlock cards: visual intros as the sign of progress

Draft, 14 Dec 2026, for Tim's review. Claude and Codex wrote independent takes
(claude-take.md, codex-take.md) and agreed on the shape; the differences are called out.

Tim: make the intros and tutorials far friendlier, visual not text, larger and centred, and let
the popup itself be the hint that you're unlocking new things; make sure each puzzle has
enough unlocks, well spaced.

## The card
- A large brass-framed card, 164 x 224 of the 180 x 320 screen, centred vertically, over the
  dimmed station (mock: shots/unlock-card-3x.png, live in the build with --mock-unlock).
- Top: station and grade. A red NEW stamp with a slow glint. One headline.
- The middle (~110-140 px square): the REAL engine on a tiny authored board, drawn by the real
  board code, playing the new thing in a 4-6 s loop with a ghost finger (the white ring from
  the old JS how-to). A rule change shows up in the demos without redrawing them.
- One short line under it. One button (START SHIFT). No forced viewing time.
- Shown once per player and station, recorded permanently: easing down a grade and coming
  back doesn't replay it. The first shift at the new grade always contains the new thing.
- First shift ever at a station: three cards, swiped, with Skip. Later unlocks: one card.
  Ordinary shifts: the ready card shrinks to the goal in one line, rested, START. The
  difference in ceremony is part of the reward.
- A station **manual** on the station sheet: every card you've earned, replayable, and the
  next one as a silhouette ("Next at grade 9"). This folds in progression idea 2.
- Never celebrate balancing (shorter clocks, less charge, longer trails). Not every unlock is
  harder: tools and variety alternate with challenges.

## Schedules
Kinds: **intro**, **tool** (something new in your hands), **challenge**, **variety** (new
shapes, not harder). * = new to the game, to be built. Roughly an unlock every grade or two
early, every 3-4 in the middle, every 4-5 later; no gap longer than 5 grades through 40.

### Electrical: Shunt
| Grade | Unlock | Kind |
|---|---|---|
| 1 | Push a tile in · four touching pop · light the dark before the charge runs out | intro (3 cards) |
| 2 | Star | tool |
| 3 | Bolt | tool |
| 4 | Cross and ring panels | variety |
| 5 | Cell (charge back) | tool |
| 7 | Corner panels | variety |
| 9 | Anchor | challenge |
| 12 | Checker and stripe panels | variety |
| 16 | Full blackout panel | challenge |
| 19 | Peek* (drag part way to see what would pop) | tool |
| 22 | Stones | challenge |
| 26 | Split panels* (two dark islands) | variety |
| 30 | Sixth colour | challenge |
| 35 | Overcharged cell* | tool |
| 40 | Spiral panel* | variety |

### Engine: Burn
| Grade | Unlock | Kind |
|---|---|---|
| 1 | Turn the sections · feed the drive · out the exhaust port | intro (3 cards) |
| 2 | Double bends | variety |
| 4 | Bolted sections | challenge |
| 6 | BOOST (Codex: stage it here) | tool |
| 9 | Crossings pay (cross back over your own burn) | tool |
| 12 | Fuel-rich floors* | variety |
| 15 | Slag (moved from 14) | challenge |
| 19 | Coolant* (shortens the hot trail when run through) | tool |
| 23 | Twin exhausts* (either port clears) | tool |
| 27 | Slag walls* | challenge |
| 31 | High-output fuel* | tool |
| 35 | Cross-rich floors* | variety |
| 40 | Spare breaker* (pick one up during the run) | tool |

Codex also: soften grade 6, which today takes away a breaker and the pre-joined first section
at once.

### Helm: Sweep
| Grade | Unlock | Kind |
|---|---|---|
| 1 | Numbers count contacts · mark and lock each sweep · more marks, more readings (ends on the reveal) | intro (3 cards) |
| 2 | 1+ fog | intro, delayed |
| 4 | Six contacts | challenge |
| 6 | Ping* (Hunch's Lantern: once a shift, read one fog sector) | tool |
| 7 | Uncertain openings (no free contact) | challenge |
| 9 | Sixth sweep | tool |
| 11 | Thinner readings | challenge |
| 13 | Recall* (once a shift, lift one locked mark; never says if it was right) | tool |
| 16 | Wide scope, eight contacts | challenge |
| 20 | Patrol patterns* (openings along one edge) | variety |
| 23 | Sparse readings on the wide scope | challenge |
| 27 | Kit choice* (an extra Ping or Recall) | tool |
| 31 | Nine contacts | challenge |
| 35 | Survey patterns* (openings in two patches) | variety |
| 40 | Second Ping* | tool |

## Where Claude and Codex differed
- BOOST: Codex would stage it to grade 6 (a tool to look forward to). Claude would keep it
  from grade 1, since it's part of Burn as Tim has played it. Tim's call.
- Ping (Lantern): Claude at 6, Codex at 13 with Recall at 27. The table uses 6 and 13, to
  give Sweep a tool early (its first grades are all challenge).
- Peek in Shunt: Codex at 19; Claude earlier. Kept at 19; test whether beginners want it.

## Build order (proposed)
1. The card, the manual, the three intro cards per station, and cards for every unlock that
   already exists in the curves (no new mechanics). Moves a few grades to match the tables.
2. New mechanics one station at a time, Sweep first (Ping and Recall are Hunch's, already
   designed and tested there).
