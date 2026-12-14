# Third duty station — Helm, with Hunch

**I'd build Hunch as the Helm puzzle, under the name Sweep.** The pilot is reading an incomplete navigational scan, plotting the positions of hazards before the ship reaches them. The interesting decision is how much to commit on the evidence you have, knowing another sweep is coming.

It gives Spacehands a third kind of thinking. Shunt is about manipulating a crowded board. Burn is about keeping up with a moving one. Sweep is about making decisions with incomplete information.

## 1. My shortlist

| Rank | Prototype | Station | Why |
|---|---|---|---|
| 1 | **Hunch** | Helm | Excellent radar fiction, a clock already built into the rules, simple phone input, genuinely different thinking, and an immediate contribution to speed. |
| 2 | **Logjam** | Cargo | Outstanding physical fit, satisfying sideways drags, a natural incoming-freight clock, and a concrete unloading goal. Cargo still needs an economic purpose. |
| 3 | **Pluck** | Helm | The moving train makes convincing traffic, and the hold-preview-release interaction is excellent. Its realtime attention demands overlap Burn, and its colour groups overlap Shunt. |

Logjam is the strongest alternative. Tim actually called its chains satisfying and fun, even though they didn't feel deliberate. I would absolutely keep it for Cargo. The incoming-row preview gives us something to work with on intentional chains.

I would resist Lasso for Helm. The fiction practically writes itself, but we've just shipped a puzzle about editing a route under a moving object. Tim's trouble predicting the effect of a tap is another reason to leave it alone.

Hunch also completes the existing speed triangle. Helm accounts for 35% of speed on a fully equipped ship, and six ships already have the seat. That's a meaningful reason to learn the puzzle tonight.

## 2. One shift of Sweep

The Foundry tug is approaching a patch of drift debris. The bridge scanner has picked up **six solid contacts** but can't resolve their exact positions. Locate five accurately to plot a good course.

The console is a 6×6 radar grid. A numbered sector tells you how many of its eight neighbours contain debris. Dark sectors are clear, fogged sectors are safe but unresolved, and unscanned sectors can be marked.

The ship makes five scanner sweeps.

- Each sweep reveals more information. You have 20 seconds to mark at least one contact and press **LOCK**.
- Tap to mark, tap again to reconsider. Touching a number illuminates its neighbourhood. Pending marks are outlined, committed marks solid.
- Every additional contact committed buys two extra readings on the next sweep. Show those extra readings accumulating beside LOCK.
- The final sweep gives you 35 seconds. The shift ends when all contacts are committed or that sweep expires.

That gives a maximum of 115 seconds, excluding the introductory look before the first input.

Keep Tim's two most important Hunch decisions intact. **You must commit something, and the scanner never tells you whether you were right until the end.** Otherwise waiting becomes optimal, or mistakes become a cheap way to purchase information.

I'd change the prototype's random flag on timeout. An empty sweep forfeits one marker instead. The scanner shouldn't make a bad decision and attribute it to the player.

At settlement, reveal the actual debris and draw the ship's plotted course through it. Four correct out of six against a target of five earns 80% shift credit. Five earns full credit. Six and early completion contribute to the skill margin. Drop the prototype's streak arithmetic, lives and double payout for unproved guesses.

The bridge above is important. A green sweep crosses the nose window in time with the console. Each commitment adds an amber contact to the projected chart. At settlement the tug banks gently between resolved silhouettes. A missed contact earns a little corrective thruster puff. Nobody crashes. The robot resumes its post.

The authority needs the deal seed, grade, elapsed fixed steps, marker changes and commits. The scan order is predetermined.

## 3. A much longer apprenticeship

| Grade | Proposed progression |
|---|---|
| 1–3 | 6×6, five contacts, four required. Generous scans. Guarantee an obvious first deduction and a fully deducible finish. |
| 4–8 | Six contacts, five required. Introduce the `1+` fog clue with a short animated example. Hold the clock steady. |
| 9–15 | Stay on 6×6. Gradually remove one free reading per sweep. Teach the value of committing several contacts together. |
| 16–22 | Move to 7×7 and eight contacts. Restore generous readings and time while players learn the larger field. |
| 23–30 | Slowly thin the readings again. Allow occasional genuine bets, with enough tolerance to pass despite one going wrong. |
| 31+ | Tune deal ambiguity and deduction depth. Keep the grid at 7×7 and preserve comfortable touch targets. |

Use StationSkill's existing fractional movement. Reserve a full-grade jump for an accurate finish at least two sweeps early. A last-sweep clear should be an ordinary +0.25. I'd keep the prototype's dealer analysis to measure difficulty instead of assuming fewer seconds always makes a better puzzle.

## 4. The biggest risk

**Does delayed feedback feel like piloting, or like sitting an exam?**

Hunch has the least immediate physical gratification of the shortlist. Its bots establish that skill pays. They don't establish that people enjoy committing uncertain answers under pressure.

I'd build a grey-box phone version first, including the scanner sound, sweep animation and final reveal. Give Tim ten seeded shifts, with the first five entirely deducible and the next five containing modest uncertainty.

Watch whether he voluntarily commits multiple contacts, whether he can explain a missed contact at reveal, and whether he immediately wants another field. Ask him to play Logjam afterwards.

If he spends every sweep reluctantly placing the minimum and waiting for better information, **I'd switch to Logjam and give Cargo a stat.** The case for Helm is strong enough to justify the experiment. It isn't strong enough to ship a duty nobody wants to stand.