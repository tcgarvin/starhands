# Logjam: design notes

Mobile slide-and-drop puzzle on a rising board. "Logjam" is a working title.
Playable page: https://claude.ai/artifact/LxAhG9UDzw3Uc4Ejm6mcpX
The page is one self-contained HTML file. The rules engine is inlined at the top of its script (`Logjam = ...`) and has no DOM dependencies. It is saved beside these notes as `claude/logjam-engine.js`, and the bots and simulator as `claude/logjam-sim.js` (`node logjam-sim.js one 300` plays 300 runs with the one-move bot; a third argument is a JSON object of `CFG` overrides, a fourth the share of moves that are slow). `Logjam.debug()` in the page returns the live state for tests.

This is the project's sixth game. Critical Mass (`claude/quorum-design.md`) is the dropper, Changeling (`claude/changeling-design.md`) the chess-style mover, Shunt (`claude/shunt-design.md`) the Bejeweled-type, Keystone (`claude/keystone-design.md`) the piece-fitter and Hunch (`claude/hunch-design.md`) the deduction game. Logjam is the one where the board comes at you: rows rise from below (as in Puzzle Pirates' bilging), and the only verb is sliding a log sideways and letting gravity do the rest. The base mechanic is a well-proven mobile genre (sliding-bar drop puzzles); the key logs, the chain rule and the level structure are what is added here.

## Rules as they stand (version 1, with pass)

- River 8 wide, 10 deep. Logs lie flat and are 1 to 4 cells long.
- **Slide one log sideways** as far as you like through open water. It cannot pass another log.
- **Anything with nothing under it falls.** A log falls as one piece: it stops as soon as any part of it lands.
- **A row that is full from bank to bank floats away.** What was above falls, and that can fill another row (a chain).
- **After every move a new row comes up from below** and pushes the whole jam up one. The row is shown under the river before it arrives. Logs hanging over its gaps fall into them, and that can clear rows too.
- **Wait too long and the row comes up anyway.** A bar above the waiting row is the clock. It waits for the first move of each level. Pause stops it and covers the river.
- **Pass (added after version 1).** The player may take the next row at once without sliding anything. It costs exactly what waiting out the clock costs, and it starts the clock if the level's first move has not been made. `Logjam.pass(st)` in the engine.
- **If the jam is pushed past the top, the run is over.**
- **The goal: free the gold key logs.** Each level has a set number. One is in the bottom row when the level starts, one is in the row that is waiting, and the rest come up one a row. Clear a key log's row to free it. The count beside the score only goes down.
- **Free them all and the jam breaks:** everything above the lowest few rows washes away, and the next level's key logs start to arrive. The lowest rows stay as they are.
- **Chains.** When one move clears more than once, the second clear also frees the lowest key log outright, wherever it is. The third frees two more, the fourth three more. A clear set off by the new row coming up is part of the same chain. Each clear in a chain scores double the one before.
- **Powder kegs** (from level 2): one cell, slides like a log. When its row clears, the rows above and below go with it, full or not.
- **Snags** (from level 4): grey rocks, one cell. They cannot be slid. They fall, and they go when their row clears.
- If nothing in the river can be slid (it is empty, or everything is hemmed in), the next row comes up at once.
- **Score:** 100 per row cleared, doubled for each clear before it in the chain; 150 x level per key log freed; for breaking a jam, 400 x level plus 50 x level per empty row at that moment; 500 for emptying the river.

### What gets harder each level

| Level | Key logs | Rows left when the jam breaks | One-cell logs | Four-cell logs | Keg chance per row | Snags at once | Think time |
|---|---|---|---|---|---|---|---|
| 1 | 4 | 3 | common | rare | 0 | 0 | 20 s |
| 2 | 5 | 3 | | | 16% | 0 | 18.6 s |
| 4 | 6 | 4 | | | 14% | 1 | 16.1 s |
| 7 | 7 | 5 | fewer | more | 11% | 2 | 12.9 s |
| 10 | 9 | 6 | | | 8% | 3 | 10.4 s |
| 14 | 9 | 6 | few | common | 4% | 4 | 7.8 s |
| 19 | 9 | 6 | rare | most common | 4% | 4 | 7 s |

New rows have 1, 2 or 3 open cells; rows get fuller as levels rise. Key logs are 2 or 3 long when the row allows. **Every number here is a first guess**, tuned against bots only.

## Display and touch

- The river is one dark canvas in both themes so logs look the same everywhere. Gold is kept for key logs.
- **A log's colour is its length** (1 pale, 2 amber, 3 red, 4 green), and a seam marks each cell so lengths can be counted. This is the lesson from Keystone, where the straight three and four were hard to tell apart.
- **Key log:** gold, glowing, with a key on it. **Keg:** red with a spark. **Snag:** a grey rock with a pin through it.
- **Goal strip** beside the score: "4 key logs to free" and one gold diamond per key log, which empties as each is freed.
- **Drag a log** sideways. It follows the finger and stops where it would hit something; the water it can reach is lit. Let go to move it; bring it back to where it was to cancel.
- **Or tap a log, then tap the open water** in its row where it should go.
- **Preview while dragging:** a dashed outline where the log would come to rest, and a pale band across each row that would clear. The line under the river says the same in words ("Clears 1 row and frees 1 key log"). First clear only; the rest of a chain is for the player to see.
- **The waiting row** sits under the river, dimmed, labelled NEXT ROW, with the clock as a bar above it. The bar turns red in the last 4 seconds.
- **Pass button** at the bottom right, under the thumb, beside the coaching line: "Hold to pass". Holding it for about half a second fills it gold and then passes. A short tap does nothing but say what the button is for. From the keyboard, Enter or Space on it passes at once.
- **The top two rows glow red** once the jam is within two rows of the top.
- Moves play as beats: slide, fall, the row flashes and goes, fall, next clear, then the new row comes up. Chains call out "CHAIN x2" and "KEY LOG FREED". When a jam breaks, the washed rows drift off downstream.
- **How to play** opens by itself on the first visit: six cards, each a small river that plays itself with a finger on it, one line under each. (Tim, on Shunt: nobody will read a wordy how-to; make it visual.)
- **First move help:** until the first move ever made in this browser, after a couple of seconds the river shows a good slide by itself, with a finger on it.
- A banner at the start of each level states the goal and names anything new.
- Tapping a snag, or a log that is hemmed in, shakes it and says why.
- Keyboard: arrows choose a log, Enter picks it up, left and right slide it, Enter lets go, Escape cancels, hold N to pass, P pauses. Keys are listened for on the whole page, so they work without clicking the river first.
- Header buttons: Pause, Help (with the sound switch), Restart (two taps once a run is under way).
- The run is kept in the browser and restored on reload (paused, if it was under way). Best score and jams broken are remembered.

## Decisions and why

| Decision | Reason |
|---|---|
| A sliding-bar game | The brief's list is covered five ways already; what none of the five has is a board that advances on the player. This genre is among the most played on phones, so the base is known to be fun. One verb, one finger, and every move has a physical result. |
| The next row is always shown | It makes the rise something to plan for, not a surprise. A log left hanging over the gap that is about to arrive is a deliberate play. |
| What the new row sets off counts | Tim, on Critical Mass: combos he had not set up had "nothing to do with the skill". Here the arriving row is visible before the move, so a clear it causes is one the player could see coming. It joins the chain of the move that brought it. |
| **The goal is key logs, not survival** | Tim, on Keystone: survival plus chains for bonus is not enough; he wants a goal. A key log is a real term (the log that holds a jam), it gives each level a job with a count that only goes down, and it makes specific rows matter the way lamps do in Shunt. |
| Key logs arrive from below, one a row | First build dealt a whole jam with the key logs in it. A key log dealt into the top row had nothing above it to fill its row, and the one-move bot could spend 60 moves failing to free it. Arriving at the bottom, a key log is easiest to free when it is new and gets harder the longer it is left, which is the right pressure. |
| The jam breaking leaves the lowest rows | A full reset every level meant a strong player never felt the river. Washing away everything above the lowest few rows is a real reward, forgives a messy level, and keeps the part of the board the player has been working. The rows left grow from 3 to 6 as levels rise, so later levels start with less room. |
| One move, one row | Every move costs room and every clear gives it back, so a set-up move that clears nothing has a plain price. Same idea as charge in Shunt, but the currency is the board itself. |
| The clock sends the row early | Tim liked the clock in Shunt being the same currency as a move. Here waiting costs exactly what a wasted move costs. |
| **Chains free key logs, and more each time** | Tim, on Shunt: a chain of 4 should be worth far more than a chain of 2, and a big chain could end the level. Second clear frees one, third two more, fourth three more. A chain of three usually ends an early level. Without this rule the one-move bot clears 3 levels at the median instead of 6. |
| No "chain holds the river" rule | Tried: a chain of two stopped the next row. It was a second thing to learn for the same event and it fired on under 2% of moves. Dropped. |
| Kegs get rarer | Kegs are the strongest relief in the game (three rows at once). With kegs at a flat 16% the two-move bot never loses. They start common, as a treat to learn on, and thin out. |
| Short logs get rarer, long ones commoner | One-cell logs fill any gap. With plenty of them and few fours, the two-move bot plays for hundreds of levels. This is the main structural ramp; the clock is the other. |
| Preview shows the first clear only | As in Shunt and Keystone: the chain is the thing to be good at. |
| **A pass button, on a hold** | Tim: Logjam needs a pass button at the bottom, perhaps touch and hold. Before it, the only way to take the next row without disturbing the jam was to wait out the clock (20 seconds on level 1), and every slide changes something, so a player with a setup waiting for the next row had to spoil it or sit. The hold is there because a pass costs a row and sits where the thumb rests; a stray tap should not cost one. |
| Input is locked while a move plays | A move takes about half a second to play. Queuing the next drag was not built. |

## Simulation results (version 1)

Whole runs on defaults. 300 runs per row, 40 for the two-move bot. Levels are jams broken (10th / median / 90th percentile).

| Player | Levels | Median score | Moves per run | Moves that clear | Chain of 2+ | Chain of 3+ |
|---|---|---|---|---|---|---|
| Random | 0 / 0 / 1 | 650 | 12 | 28% | 3.3% | 0.3% |
| First-timer stand-in (60% random) | 0 / 3 / 8 | 15,450 | 53 | 41% | 6.6% | 0.4% |
| 30% random, else one move ahead | 1 / 6 / 11 | 50,500 | 99 | 47% | 6.1% | 0.2% |
| One move ahead | 1 / 6 / 11 | 44,650 | 87 | 50% | 4.8% | 0.2% |
| Two moves ahead | 13 / 20 / 28 | 463,250 | 236 | 49% | 9.2% | 0.7% |

Moves per level (median): one-move bot 5, 7, 9, 10, 10, 11, 12, 14 for levels 1 to 8; two-move bot 4, 5, 6, 7, 8, 9, 10, 10.

Variations, one-move bot, levels:

| Setup | Levels |
|---|---|
| Defaults | 1 / 6 / 11 |
| One move in four slow (the clock sends a row) | 2 / 5 / 11 |
| 30% random, one move in four slow | 1 / 5 / 10 |
| Chains free no key logs | 1 / 3 / 7 |
| No kegs | 2 / 5 / 9 |

Things the numbers say:

- **Looking two moves ahead is worth far more than one** (20 levels against 6). The one-move bot dithers when nothing clears at once; a setup move followed by the drop is the whole game. A person sees those two-step plays naturally, so a careful player may sit well above the one-move bot, and the clock is then what stops them.
- **The stand-in for a first-timer does better than in Shunt** (3 levels against 1). The jam breaking forgives a lot. If level 1 to 3 feel like a walkover: fewer rows washed, or 5 key logs from the start.
- **Chains are rare for bots** (5 to 9% of moves), rarer than in Shunt. The bots do not hunt for them. Whether a person can build them on purpose is the main thing to learn from play.
- An earlier ramp without the keg and log-length changes had the two-move bot at 124 levels at the median: without them the game has no ceiling.

Checked on 24,000 random and greedy moves: nothing is ever left floating, no full row is left standing, there is always a move to make, and the key-log count always matches the board.

The bots try every slide and see its full result, which a person cannot do against a clock, and they do not get tired or bored. The sims say that skill pays and levels are clearable, not that the game is fun.

## Playtest notes

**Tim, version 1 (5 Dec 2026):** not too easy early on, and it gets hard enough. Chains do not feel on purpose, but they do feel satisfying and fun.

**Tim, later the same day:** needs a pass button at the bottom, possibly touch and hold. Built as described above. The bots do not pass, so the simulation tables are unchanged.

**Keyboard bug, found by Tim the same evening:** the keys did nothing. They were listened for on the river canvas, and the canvas only ever got the focus when the how-to sheet was closed, which happens by itself on the first visit only. So the keys worked on a first visit and never again; the pass button did not cause it. Fixed by listening on the page. Checked: arrows and Enter slide a log, a held N passes, a short N does not, P pauses, all with no click first.

**"Fall bug", found by Tim the same evening (screenshot: a key log hanging over open water):** not gravity. The rules had the board right; the picture was wrong. A log picked up with the keyboard is drawn where it is being held. If the clock ran out, or the player passed with N, while a log was held, the hold was dropped but the log stayed drawn where it had been held, one or more cells from where the rules had it. In the screenshot the pale one-cell log is really under the key log. Three fixes: letting go (for any reason) puts the held log back; a second finger no longer takes over a drag from the first; and the page now makes the picture agree with the rules before and after every move, so nothing of this kind can outlive a move. Checked: the keyboard-hold-then-pass case reproduced the fault before the fix and is clean after; 3,700 moves and passes through the page's own move path, to level 18, with the picture compared to the rules after each one, no differences. `Logjam.test` in the page has the hooks (`commit`, `pass`, `flush`, `closeBanner`).

So the difficulty numbers stand for now. Chains are landing as a windfall, not as a plan. That matters more here than in Shunt because a chain frees key logs, so a windfall moves the goal.

## Open questions

- **Is the slide fun in the hand?** Drag feel, the snap, the half-second a move takes to play.
- **Does the goal read?** Gold logs, a count of diamonds, a banner. One key log is in the river at the start of a level and the rest arrive; does that feel like one job or like upkeep (Tim's objection to loose rubble in Keystone)?
- ~~Is it too easy early?~~ Tim: not too easy early, hard enough later.
- **Chains are not findable yet** (Tim: they do not feel on purpose). Options: show the second clear in the preview in its own shade; mark the logs that would fall when a row goes; or leave chains as a bonus and stop them freeing key logs.
- **Is the chain reward the right size?** A chain of three frees three key logs, most of an early level.
- **Does the clock belong?** 20 seconds a move on level 1, 7 by level 14. It is the main thing that will stop a careful player.
- **Should a level's first key log be more visible?** It is in the bottom row, where the eye may not start.
- **The jam breaking.** Is washing the top away satisfying, or should the whole jam go? A full reset is one number (`keep`), but then nothing carries between levels.
- **More specials**, not built: a long keg; a log lashed to its neighbour (two move as one); an upright log two rows tall; a wild log that changes length when slid; an ice row that needs clearing twice; a key log that must reach the bottom row.
- **A tap-only mode?** Tim expects most mobile players to tap. Tap, then tap, works now but dragging is the natural way in this genre.
- **Undo?** Keystone has one for slips. Here a slip costs a row.
- Theme: "Logjam", the river, key logs, kegs and snags are placeholders (a log drive; the key log is the one that holds the jam; powder was how jams were broken). Tim may reframe it as he did the reactor.
- Graphics pass has not started. Sound is synthesized tones.
