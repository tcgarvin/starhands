# Trim — Learn the machine

**The satisfying moment:** Three needles are wrong. You remember that lifting the second control raises the fourth needle and lowers the first. One deliberate stroke brings all three into green. The rattle disappears, the lamps climb, and the machine sings.

That's the moment to build around. The current prototype gets the physical pleasure of tuning right. The rework gives you something to learn about the machine you're tuning.

## 1. A machine with a secret

Each shift generates a new, hidden interaction map. **Keep it for all six settles.** The first settle is discovery. By the sixth, you're playing an instrument you understand.

Every control affects its own needle and potentially several others. Effects can run in either direction, skip columns, and be one-way. At higher grades, a control can influence another needle more strongly than its own.

For example, lifting control B by 20 might produce:

| Needle | A | B | C | D |
|---|---:|---:|---:|---:|
| Response | −12 | +16 | — | +20 |

Lowering A won't necessarily affect B. The player discovers that distinction by trying it.

After each settle, the machine gets knocked out of alignment. The relationships survive. Your knowledge becomes increasingly useful.

## 2. Two marks, nothing else

Each column contains exactly two moving marks:

- **Needle** — a thick white horizontal stroke, turning green inside the shared target stripe.
- **Control** — a thin amber tick extending inward from the right edge. Always visible. Moves immediately with your finger.

Remove the brass square, separate fader rail, predicted destination, pipes and individual status lamps.

Drag anywhere in a column, relative to touch position. Full-height travel equals 100 units. Support simultaneous fingers.

**Reveal consequences through motion.** When a control moves four units, briefly brighten the background of every affected gauge for 220 ms. Retrigger after another eight units. No arrows, colours indicating direction, numerical strengths or permanent diagram. The flash tells you *where to look*. The needles tell you what happened.

Drift never triggers a flash.

### Phone layout

Maximum **five columns**. At 360 px, allow 16 px outer margins and 14 px panel padding on each side. That leaves 300 px, or **60 px minimum per column**, with the whole column touchable. Use a continuous green stripe and a single six-lamp meter above the gauges. Later mechanisms go below them.

## 3. Tuning

| Parameter | Grade 1 | Grade 10 | Grade 30 |
|---|---:|---:|---:|
| Columns | 3 | 4 | 5 |
| Own response | 1.0 | 0.8–1.0 | 0.6–1.0 |
| Extra directed links, total | 2 | 5 | 9 |
| Extra link magnitude | 0.60 | 0.50–0.85 | 0.45–1.10 |
| Negative links | 1 | 2 | 4 |
| Green tolerance | ±10 | ±8 | ±6 |
| Needle time constant | 0.30 s | 0.40 s | 0.50 s |
| Sine drift amplitude | 3 | 5 | 7 |
| Drift period | 14–18 s | 11–15 s | 9–13 s |
| Settle duration | 1.5 s | 1.8 s | 2.0 s |
| Controls disturbed per knock | 1 | 1–2 | 2 |

Add column four at grade 6 and five at grade 16. Interpolate other parameters piecewise, rounding counts.

**Generation.** Build a matrix `M` with gauges as rows and controls as columns. Sample distinct off-diagonal entries without replacement, assigning signs independently subject to the table. Require a connected map, a one-way link and a skipped neighbour. From grade 10, require one control affecting at least three needles. Reject matrices with condition number above 6.

**Simulation.** Controls `u` range ±50. Generate a hidden balanced setting `s` within ±28. Each frame:

```js
target = M * (u - s) + drift
needle += (target - needle) * (1 - exp(-dt / tau))
```

Use independent drift phases and periods. Display ±50, pinning overflow at the edges. Never display `target`.

Start controls at zero. Set two entries of `s` to random signed magnitudes of 16–24, others zero. Reject starts with fewer than two needles outside green or any beyond ±38.

After a settle, give a 0.7 s mechanical wind-up, then change the specified entries of `s` by 18–26, staying within bounds. Keep controls fixed. Resample until at least two targets leave green. This generates disturbances that can be undone with deliberate, learnable movements.

## 4. First wheel

Script the first-ever machine:

```
A raises A and lowers C by 60%.
B raises B and raises A by 60%.
C raises C alone.
```

Start with `s = [20, 0, 0]`. A reads −20, C reads +12 before drift.

1. **“Lift the first tick a little. Watch the other needles.”**
2. After eight units, **“See the last one fall? Keep lifting.”**
3. Both enter green together. Let the sound teach success.
4. Knock B's balanced setting up 22. **“Two needles moved. Can one tick fix both?”**
5. Next knock, disturb A again. **“Remember what the first tick does?”**

No forced gestures or pauses. First settle has no speed penalty.

## 5. Success and scoring

All needles green fills the six lamps over the stated duration. Outside green drains progress at half speed. Keep the rising notes, resolving chord and smoothing engine hum.

Red begins at ±42. Any red builds strain at 20%/s, otherwise recover 12%/s. Full strain resets controls to the previous settled positions, preserving the puzzle and map. Three trips end the shift. Remove doubled drift after 20 seconds to allow experimentation.

Score each settle `100 + max(0, 100 − 4 × seconds)`, rounded, excluding wind-up. Six settles complete a shift. Five clean settles promote one grade. Six clean and 900 points promote two.

## 6. Later mechanisms

Introduce individually, after testing the core.

- **Reverse button, grade 12.** A latching button beneath one control reverses its secondary effects while preserving its own. Both configurations are discoverable. Some knocks become much easier in the other configuration.
- **Clutch, grade 18.** Hold a button to temporarily isolate one control from its secondary links. Two seconds of clutch per settle.
- **Delayed response, grade 24.** One secondary link responds 0.8 seconds late. Learn to anticipate its arrival.
- **Shared drift, grade 28.** Two needles drift in opposition from a common oscillator. Discover which control counters both.

**Prototype priority:** Build grades 1, 10 and 30 without the extra mechanisms first. Watch whether Tim starts making predictions aloud, deliberately touches a column whose needle is already green, and solves later knocks faster than earlier ones. Those are the signs that Trim has become a puzzle.