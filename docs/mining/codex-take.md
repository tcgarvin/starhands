# Asteroid mining — design take

**Send two robot miners out of Cinder Cut on six-hour round trips.** A hand can drop in for three minutes, cut half a crate of ore and bring the ship home nearly eleven minutes sooner.

## 1. Mining station · Hew

I agree with Claude’s choice of **Tumble**, reframed as cutting veins from an asteroid held in the ship’s grapple.

Tap two or more matching pieces joined along edges. A white arc traces the cut, rubble settles toward the low side, and the hopper fills by group size squared. Joining two threes into a six doubles the haul. Give each mineral a distinctive grain as well as a colour.

**The clock runs the grapple.** Three slabs per shift, up to 60 seconds each. Red work lamps wink out one by one, then the jaws release. Keep every scoop. Fill the hopper early and the next slab comes straight in.

Give three manual tips per slab from grade one. I’d leave Claude’s automatic rotation out initially. A timed slide can undo a planned join under your thumb and invalidate the dealer’s solution.

Start the hopper target at 45% of the dealer’s demonstrated score. Raise it one percentage point per grade to 75% at grade 31. Keep the minute intact. Test those targets with timed novice and planner bots.

## 2. What a shift does

Like Hoist, Mining contributes **concrete work toward completion**. The stat is ore in the hold.

- Each hopper has ten marked scoops. Credit every full mark, including on unfinished slabs.
- 50 scoops make one warehouse crate.
- The ship holds ten crates, or 500 scoops.
- Robots fill those 500 scoops in 216 minutes.
- A good shift of 25 scoops saves 10 minutes 48 seconds.

The report chit reads:

> **25 SCOOPS CUT · 10M 48S SOONER**  
> HOLD 7½ / 10 CRATES

Record scoops as a voyage event at shift settlement. Credit only the space remaining after robot work. A late finish keeps pay and skill but contributes nothing to the next visit.

Each trip lands exactly ten crates. Hands increase deliveries per day by getting her home sooner.

## 3. The voyage

**The Scree** is a loose asteroid belt at (5, 8.5), silhouetted against the Ember Veil. A charted work site with no warehouse, contracts or port services.

| Phase | Robot time | Share | Duty |
|---|---:|---:|---|
| Cinder Cut | 72 min | 20% | Hoist unloads ore and loads stores |
| Outbound | 36 min | 10% | Flight stations |
| The Scree | 216 min | 60% | Mining |
| Homebound | 36 min | 10% | Flight stations |
| **Round trip** | **6 hours** | **100%** | |

Commission **Little Ember** and **Moth**, starting three hours apart. At robot pace there’s always a miner working the field, with 36 minutes of overlap at each changeover.

Keep both legs as numbered voyages. `World` currently skips equal half-cycles. Here the halves take 108 and 252 minutes. Skip whole unworked pairs from the timetable anchor, resolve the remaining leg by parity and fold worked visits in event order.

## 4. Feeding the economy

**Preserve today’s 90 ore per galaxy day at robot pace.**

| Source | Ore/day |
|---|---:|
| Little Ember, four returns | 40 |
| Moth, four returns | 40 |
| The cut, reduced fixed production | 10 |
| **Total** | **90** |

This is my biggest departure from Claude’s proposal. His ship sizes and frequencies produce 1,408 crates daily before local production. Brassmoor’s parts works can consume 72.

Credit each home arrival once, up to warehouse capacity. Hoist handles the same ore without a second credit. Existing freighters carry it onward.

Show the next delivery time at Cinder so a hand can spot a freighter about to miss its load.

## 5. Always playable

Offer **Work the Face** from the Mining menu anywhere. Remotely cut sample slabs at Cinder under timber braces and red lamps. Same puzzle and grade, nominal pay, no additional warehouse output.

Staggering covers the field at robot pace, but hands can pull the ships into sync.

## 6. Names

| | Name |
|---|---|
| Station | Mining |
| Puzzle | Hew |
| Field | The Scree |
| Ships | Little Ember, Moth |
| Casual work | Work the Face |

## 7. Smallest first build

1. **Robots first.** Two schedules, one field, warehouse arrivals and reduced fixed production.
2. Port Tumble, add the grapple clock, hopper marks and grading. Run the puzzle bots.
3. Add one Mining seat per ship, the shared Hew screen, Face access and the report chit.

The main risks are unequal dwell times breaking timetable skips, duplicate deliveries during offline replay, busy crews flooding Cinder with ore, and the clock rewarding frantic tapping over planning. Test a week of robot-only and heavily worked voyages in `economy_sim` before tuning rewards.

---

*I couldn’t save this to `docs/mining/codex-take.md` because the workspace write approval failed. The complete design is above.*
