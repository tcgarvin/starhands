# Unlocks as the face of progression

I'd make the tutorial popup the game's equivalent of a little promotion ceremony. You sit down at Electrical, expecting another shift, and discover that you're now trusted with a new piece of equipment. Eventually, seeing that panel come up should feel good in itself.

That means making sure the player is regularly **getting something**, even as the puzzles get harder.

## 1. The unlock schedules

I'd aim for 11–13 discoveries per station through grade 40, including the introduction. Something new almost every grade initially, every three or four grades in the middle, every five or six later. At the expected rate of advancement, even four grades can represent a dozen shifts.

I'd distinguish three kinds of unlocks. **Tools** give the player new powers, **challenges** introduce a problem to solve, and **variety** changes what a familiar puzzle looks or plays like.

An asterisk marks a proposed addition to the current game.

### Electrical · Shunt

Shunt is already closest to having a good progression. Its biggest untapped resource is the variety of panel layouts already in the curve.

| Grade | Unlock | Kind |
|---|---|---|
| 1 | Basic panel, five colours | Intro |
| 2 | Star — eject to clear its colour | Tool |
| 3 | Bolt — eject to clear a line | Tool |
| 4 | Cross and ring panels | Variety |
| 5 | Cell — recover charge | Tool |
| 7 | Corner panels | Variety |
| 9 | Anchor — sink it to release locked lines | Challenge |
| 12 | Checker and stripe panels | Variety |
| 16 | Full blackout | Challenge |
| 19 | Peek* — drag partway to preview a pop | Tool |
| 22 | Stones — pop beside them | Challenge |
| 26 | Split panels* — two separate dark islands | Variety |
| 30 | Sixth colour | Challenge |
| 35 | Overcharged cell* — a rarer, larger refill | Tool |
| 40 | Spiral blackout pattern* | Variety |

I'd stretch out the existing pattern introductions and guarantee the new pattern on its debut. Peek is particularly attractive because an experienced player can appreciate what it's giving them. I'd test whether beginners need it earlier.

I'd leave the seventh colour at 50. Six is already a substantial jump.

### Engine · Burn

Burn has the biggest hole. Its last genuinely new piece arrives at 14. I'd build progression around the pleasure of planning a really good run.

| Grade | Unlock | Kind |
|---|---|---|
| 1 | Conduits, fuel, breakers and exhaust | Intro |
| 2 | Double bends | Variety |
| 4 | Bolted sections | Challenge |
| 6 | BOOST | Tool |
| 9 | Crossing bonus | Tool |
| 12 | Fuel-rich floors* — clustered fuel cells | Variety |
| 15 | Slag | Challenge |
| 19 | Coolant* — shortens the burning trail when collected | Tool |
| 23 | Twin exhausts* — either port clears the shift | Tool |
| 27 | Slag formations* — obstacles arranged in short walls | Challenge |
| 31 | High-output fuel* — a particularly valuable cell | Tool |
| 35 | Cross-rich floors* — more opportunities to double back | Variety |
| 40 | Emergency breaker* — collect a spare during the run | Tool |

BOOST and crossing rewards exist today. I'd stage their availability, retaining ordinary crosses from the beginning, and recalibrate early gauge targets accordingly. I'd also soften the current grade-six loss of both a breaker and the joined opening section.

The interesting new pieces should change **where I want to go next**. That keeps the game about routing.

### Helm · Sweep

Sweep needs the most restraint. Its appeal is making commitments under uncertainty. Hunch already had two excellent ideas for giving experienced players more control over that uncertainty.

| Grade | Unlock | Kind |
|---|---|---|
| 1 | Five contacts, five sweeps | Intro |
| 4 | Six contacts | Challenge |
| 7 | Uncertain openings | Challenge |
| 9 | Sixth sweep | Tool |
| 11 | Thinner readings | Challenge |
| 13 | Lantern* — uncover one chosen fog reading | Tool |
| 16 | Wide scope, eight contacts | Challenge |
| 20 | Patrol patterns* — openings concentrated along one edge | Variety |
| 23 | Sparse wide-scope readings | Challenge |
| 27 | Recall* — withdraw one locked mark | Tool |
| 31 | Nine contacts | Challenge |
| 35 | Survey patterns* — openings in two separated patches | Variety |
| 40 | Equipment choice* — take an extra Lantern or Recall | Tool |

Lantern and Recall would each be once per shift, with no inventory between shifts. Lantern can only inspect known-safe fog. Recall never tells you whether your mark was right. I'd preserve the existing deal-quality checks for the new opening patterns.

## 2. The first shift

**Three cards per station**, with an immediately available Skip. Each teaches one thing through a complete little action.

| Shunt | Burn | Sweep |
|---|---|---|
| Push a tile in | Turn the pipes | Read the numbers |
| Four touching pop | Feed the drive | Mark and lock |
| Light the dark squares before charge runs out | Escape through the green port | More marks buy more readings |

Sweep's final animation should include the end reveal. Burn's first breaker rescue deserves a contextual demonstration when it actually happens.

Later unlocks get **one card**. Ordinary shifts get a much smaller ready display with the current objective, rested status and Start. The difference in presentation is part of the reward.

## 3. The card itself

I'd give it almost the whole screen. On the 180×320 canvas, a **164×248 pixel panel**, centred at `(90,160)`, leaves enough of the dimmed station visible to establish where you are.

```text
┌────────────────────────┐
│ ELECTRICAL     GRADE 9 │
│       ✦ NEW ✦          │
│                        │
│      THE ANCHOR        │
│                        │
│   ┌────────────────┐   │
│   │                │   │
│   │   Live board   │   │
│   │    animation   │   │
│   │                │   │
│   └────────────────┘   │
│                        │
│ Sink it to free the    │
│ locked lines.          │
│                        │
│    [ START SHIFT ]     │
└────────────────────────┘
```

Reserve roughly 140×140 for the demonstration. Use the real pixel pieces, real engine and real effects on a small authored board. A white finger ring tries the locked row, moves elsewhere, makes a pop underneath the anchor, and watches it sink. The locks disappear. Hold the result briefly. Repeat.

Aim for a four-to-six-second loop. One headline and one short supporting sentence. No compulsory viewing time. Reduced motion gets a Play button.

I'd use a gold NEW stamp, a short equipment sound and one restrained glint. The first actual shift should contain the thing you just learned.

Add a **station manual** accessible from the station and ready screen, with illustrated entries for discoveries and a few silhouettes ahead. Record discoveries permanently per player and station. Losing and regaining a grade shouldn't replay the ceremony.

## 4. What I'd avoid

- Celebrating smaller timers, longer trails or less charge. Those are balancing changes.
- Making every unlock another obstacle. Players should occasionally look forward to an easier shift.
- Showing every special on day one.
- Adding route previews to Burn or correctness feedback to Sweep. Both undermine deliberate design decisions.
- Building fifteen mechanics just to fill a calendar.

I'd prototype the three introductions and one excellent unlock per station first. Then play through the progression with accelerated grades, followed by normal advancement. The question I'd keep asking is **“When that panel appeared, was I pleased to see it?”**