# Asteroid mining

Built 14 Dec 2026. Tim: "let's add asteroid mining as a game and get some bots running mining.
Mining should probably take a while. Thinking 20% loading, 20% transit, and 60% mining by time."

Designed with Codex (`brief.md`, `claude-take.md`, `codex-take.md`). Both picked the same puzzle; the
differences are listed at the end.

## In one paragraph
Cinder Cut's ore now comes from two robot miners, **Little Ember** and **Moth**, that run six-hour round
trips to **The Scree**, a rubble field off Cinder Cut. Each trip is 72 minutes loading at Cinder Cut,
36 minutes out, 216 minutes mining, 36 minutes home: 20% loading, 20% transit, 60% mining. A hand can
join a miner on the field and work the new **Mining** station, whose puzzle is **Hew**: every scoop cut
is one the robots needn't, so she heads home sooner and the ore reaches the warehouse sooner. Hew is
also always playable from anywhere as **Work the Face** (sample rock from Cinder Cut's face, nominal pay).

## The miners (World.SHIPS, World.FIELDS)
| | Little Ember | Moth |
|---|---|---|
| Owner | npc:sev (rate x1.1) | npc:rasp |
| Hull | Foundry Cob (ore tender, `docs/ships.md`) | Foundry Cob |
| Route | Cinder Cut to The Scree | same, three hours behind |
| Times | dwell 4320 s, leg 2160 s, mine 12960 s | same |
| Hold | 10 crates = 500 scoops | same |
| Seats | electrical, mining, helm, engine, cargo, mining | same |

- A **field** is a place on the chart (`World.FIELDS`, The Scree at (5, 8.5)) that ships dwell at but
  hands never land on. Its dwell is the ship's `mine`, not `dwell`; `World.half(sh, v)` and `_span`
  handle the two unequal halves of a miner's round.
- Mining work is folded into the field dwell exactly like Hoist crates into a port turnaround
  (`World._fold`): 50 scoops shorten her time on the field by 50/500 of 216 minutes.
  `World.mining(id, voyage, t)` gives `{total, left, phase}`.
- **Economy**: a miner home from the field lands her hold as ore at Cinder Cut, all of it up to the
  warehouse's target, tapering to nothing at capacity (`Economy._deliver`). Cinder Cut's own production
  ("the cut") dropped from 90 to 10 a day; the miners bring about 40 each. Sim (30 days): Cinder Cut
  ore between 1.24 and 1.72 of target, never at capacity, all other rows in their old ranges.

## Hew (game/puzzles/hew)
SameGame family, from Claude's Tumble prototype (`knowledge/claude/tumble-*` in project files).
- An 8 x 8 rock in the grapple. Tap a **seam** (two or more of one ore touching) to cut it; the rest
  slides to the low side. A seam is worth its size squared.
- **Turn** the rock (swipe, or the four TURN levers) to make another side the low side: three turns a
  rock, plus one for every cut of ten or more (five at most). A turn is allowed even when nothing
  would slide (Tim, 17 Dec): you're often setting the low side for the cut you're about to make.
- The **hopper** is dealt per rock as a share of what the dealer's beam search cut on that same rock
  (so every hopper can be filled), marked in 10 scoops. Every full mark is a scoop, filled or not.
- The **grapple clock**: each rock is held for `think` seconds (75 s at grade 1, down to 45 s), shown as
  12 red work lamps. Fill the hopper and the next rock comes straight in. Three rocks a shift; a shift
  is capped by what's left of her hold.
- Unlocks (HewCurve): bolts from 3, geodes from 5, a fifth ore at 8, slag from 11, a sixth ore at 20.
  The hopper share is 30% of the dealer's line at grade 1, +1 point a grade, to 75%.
- Seeded and replayable: the log is `[["s", n], ["c", cell], ["t", dir]]`, settled by
  `ShiftRules.replay_hew`.

Sim (`tools/hew_sim.gd`, 16 shifts, 5 s a move): grade 2, a first-timer bot fills 25% of rocks, a steady
one 100%, a keen one 94%; grade 8, 6% / 31% / 81%; grade 20, 0% / 12% / 31%. Every bot still cuts
20 to 30 scoops a shift, so an unfilled hopper still moves her home.

A keen shift of about 30 scoops brings a miner home about 13 minutes sooner.

- **Busy crews** (Codex's risk: hands flooding Cinder Cut with ore). `economy_sim.gd -- 14 9999 6` puts
  six 30-scoop Mining shifts an hour aboard each miner on the field. Field visits rise from 56 to about
  85 a fortnight, but ore mined only rises about 10% (924 to 1,022) because a miner's hold tapers
  above target: Cinder Cut's ore peaks at 2.29 of target and never reaches capacity.

## What a hand sees
- Cinder Cut's Exchange shows the next miner due home ("Ore due: Little Ember, 2h 12m, 10 crates from
  The Scree"), so a hand can see the ore a freighter is waiting on (Codex).
- Station sheet (Mining): miners out on the field you can join (from Cinder Cut or aboard), and the
  "The Face, Cinder Cut" card, always there.
- Aboard a miner on the field: Mining seats go straight into Hew; the crew board shows scoops to go.
  Arriving at the field keeps you aboard (you're paid the leg) and she brings you back to Cinder Cut.
- Report chit: "N SCOOPS CUT · Xm SOONER", her hold in crates, and when she heads home.
- Help book: four basics pages and five unlock pages, each with a live demo on the real rules.

## Where Claude and Codex differed
- **Automatic spin**: Claude wanted the rock to turn on its own on a timer; Codex said a timed slide
  can undo a planned join under your thumb. Adopted Codex: a grapple clock per rock, turns only by hand.
- **Supply**: Claude's ship sizes would have brought 1,408 crates of ore a day against a target near
  90. Codex's numbers (10-crate holds, 50 scoops a crate, two ships, the cut down to 10 a day) adopted.
- **Grapple time**: Codex proposed 60 seconds a rock. Built as 75 s at grade 1, easing down to 45 s by
  the high grades (`HewCurve.think`), in line with the other stations' long gentle curve.
- **Hopper share**: Codex proposed 45% of the dealer's line, +1 a grade. The sim showed first-timers
  filling almost nothing at 45%, so it starts at 30%.

## The Helm on a field (Tim, 15 Dec 2026)
"When we're mining, the Helm should cause a multiplier on mining... careful that people realize it's
not because they did anything, it's because someone else on another station did something." And:
navigating, the Helm finds a route; mining, it finds where the best ore is.
- A miner on her field takes a Helm hand (Helm sheet: "Hunting ore at The Scree · Mining x1.0"). The
  same Sweep puzzle, rethemed: the scanner shows seams of ore, not contacts ("ORE", "MARK SOME ORE",
  "ASSAYING", "ORE LOCATED", copper lumps at the reveal, no course line; briefing "RICH ROCK BELOW").
- A field Helm shift's boost (`{grip: true}` events) is not speed. It multiplies her mining:
  `1 + MINE_HELM (3) x` her Helm seat's boost, held for the stay (x1 to x4). One good shift is about
  x1.6. It speeds the robots' mining too, so it brings her home sooner on its own (a keen bot's shift:
  20 minutes sooner). `World._mine_walk` folds robots, Helm and Mining events in time order.
- A Mining shift's scoops count times the multiplier. The Mining console shows the Helm wheel and
  "x1.6"; the chit says "48 SCOOPS IN HER HOLD", then "You cut 30" and "TESTER at the Helm x1.6 +18",
  so the extra is plainly the Helm's work. The Helm's chit: "Her mining x1.0 > x1.6", stamp ASSAYED.

## The Foundry Cob
The miners' own model (Tim: every base ship type has its own art), hand-drawn by Astra
(`tools/art_src/ships/cob/`): a squat Foundry hull with a diagonal grapple at the bow, an ore hopper with
scraps of all six Hew ores, twin drives and spread feet. Mining seats are worked from the ore hold
under the hopper; her model bonus is Mining shifts x1.20. The SHIP tab shows her ore, not freight.

## Fields are places; hands' ships mine (Tim, 17 Dec 2026)
Tim: "I don't know how to set course to a place where you mine... we're not mining at an outpost. We
have to go somewhere... later there might be places that are risky to get to or risky to mine at...
you might even be able to sell your ore not at the mining outpost, but at some other outpost that
wants ore." And: tune mining so idle profit is neither impossible nor too lucrative; as a baseline,
the idle modes should earn about the same.

**Fields on the map** (`World.FIELDS`). A field is its own place, joined to the ports near it by spur
lanes (`lanes`), with `rich` (how fast ore comes out of it, 1 today) and `risk` (0 today, kept for
risky fields later). Spurs are dead ends: `World.shortest_path` takes a field only as an end, never
on the way, and `World.neighbours` (ports' lanes, the robots' trade lanes) is unchanged.
- **The Scree** (5, 8.5), off Cinder Cut.
- **The Shingle** (23, 6.5), new, between Stitch and Undertow: the Sound had no ore, and Stitch's
  looms want it.
- The chart draws each field as a drift of rocks with its name, and its spurs in rust dots; tap it for
  what it is, ships mining there, the ports that want ore, and SET HER COURSE HERE if your ship can mine.

**A hand's Cob.** The yard at Brassmoor sells a Cob as well as a Dray (`World.YARD`, both 7,500; BUY
A SHIP has a DRAY / COB pick). Her seats: Electrical, Mining x2, Helm, Engine. Her hold is 10 crates,
for ore or freight.

**Captained.** SET COURSE lists the fields too (a Cob only): the crates of room she has and how long
her robots take to fill it. On the field she mines (`World.mining`; hands at Mining and the Helm
speed it as on the world's miners), and once full she lies there for orders (NAV: "Hold full of
ore. Awaiting your orders."). Cast off whenever you like: she leaves with every whole crate cut so far
(`World.ore_cut`). The ore goes into her hold as her own cargo at no cost (`Economy._off_field`), to
sell at any port from the trade sheet like any other cargo. She mines only the room her hold has when
she sets out (fleet `dig`). There's no market on a field: prices shown are the nearest port's, and
fuel for the run in that her lockers lack comes from a tender at that price.

**Idle.** A Cob's robot captain weighs mining runs (`Economy.digs`): each field, sold at each port that
uses or makes ore and isn't already over twice its target, ranked by what the run makes an hour kept
up from that market. While one pays he mines (sails out, fills her hold, takes the ore to the best
market, `Economy.sell_ore`), else he trades like a Dray. IDLE MODE shows the runs first ("Mine The
Shingle +NNN, 10 ore to Stitch, +NN an hour").

**Pacing** (retuned 17 Dec: Tim, "36 hours seems too long for mining, for idle"; a captain working
mining may beat idle but shouldn't beat a captain working trading, and no hard cap). Ore costs a
miner nothing but time and upkeep, so a hold of it is worth far more than a trader's margin on one.
A hand's Cob robots fill her hold in **12 hours** on a field of richness 1 (`World.COB_MINE`; the
world's miners keep their 3.6 h), and her cutters wear **0.09 crates of parts for every crate of ore
cut** (`economy.json` `cut_wear`), billed when she leaves the field, from her lockers first, the rest
at the nearest port's price. Wear by the crate, not the hour, so a slow fill doesn't turn into a
loss (wear by the hour made the fill a cliff). `economy_sim.gd -- cobs=N ships=N` prints each kind's
CR a day by purse (`mine=` and `wear=` to try others). Results (warmed 30 days, 6 Drays and 6 Cobs,
40 days, 12 h fill):

| cutter wear a crate | idle Cob CR/day | idle Dray CR/day |
|---|---|---|
| none (36 h fill, the first tuning) | 313 | 293 |
| 0.05 | 525 | 304 |
| 0.08 | 369 | 298 |
| **0.09** | **317** | **298** |
| 0.10 | 259 | 307 |
| 0.12 | 155 | 307 |

`test_fields.gd` keeps idle mining within 0.6 to 1.6 of idle trading.

Captained, one ship, 30 days (`captain_sim.gd -- mine=1`, against the same captain trading):

| | trading | mining |
|---|---|---|
| robots only (`work=1`) | 501 CR/day | 266 CR/day |
| worked hard, 10x robots' pace (`work=10`) | 9,168 | 6,779 |

So a working mining captain earns well above idle but stays under a working trader. If that ever
flips, slow what a hand's Hew shift is worth rather than cap it.

## Not yet
- Risky fields (the `risk` field is there, nothing reads it), richer and poorer fields (`rich`).
- Art for the fields (NAV at The Scree and The Shingle; the chart's rocks are placeholders), and a
  painted room for Work the Face (`res://art/rooms/cinder_face.png` is used if present).
- A Cob's robot captain never mixes freight with ore; he mines or he trades.
