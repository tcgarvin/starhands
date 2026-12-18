# Maintenance prototypes — Balance & Trim

I'd give these two deliberately different pleasures. **Balance is about developing an eye. Trim is about developing a touch.** Both should make a rattling machine sound beautiful when you've got it right.

## Shared prototype shell

Two standalone HTML files, inline CSS/JS, portrait-first, canvas, no dependencies. Match Shunt's chrome. Stats show Grade, Round, Score. Keep the timer and danger meter inside the instrument panel. Pause freezes everything. Help includes illustrated instructions and a grade picker (1–30). Remember grade, theme and sound preference locally.

Six rounds per shift. Promote one grade for five successes, two for six with an excellent score (≥900). Never demote. End banner shows score, results, promotion and Play Again.

Use Web Audio. Give both machines a continuous mechanical sound whose roughness tracks error. That's half the reward.

## 1. Balance

**The fun:** Seeing a heavy spot, instinctively reaching for a weight opposite it, then discovering that two smaller weights at angles do the job beautifully. The last weight snaps home, the wobble disappears, the motor sings.

**The danger:** Blind combinatorial searching, or spending fifteen seconds watching a wheel you've already solved spin up.

### Play

- Large stationary wheel, rotating dashed strobe behind it. Eight sockets. Brass fixed masses labelled in grams. Three chunky tray bins holding 5g, 10g and 15g weights, with stock counts.
- The imbalance is the vector sum of all masses at their respective angles. Draw a line from centre to the resulting dot. Scale 1g to 2% of wheel radius, clipping at 70%.
- Drag a weight near a socket to magnetically snap. **Show a hollow preview dot immediately**, retaining the real dot until release. Let players sweep around the rim to feel the geometry. Drag installed weights to move, tap to return. One per socket.
- A bright inner green circle marks the finishing tolerance. A translucent outer circle contracts from 25g to that tolerance over 20 seconds.
- Inside finishing tolerance on release immediately locks **BALANCED**. No waiting. Outside the contracting circle, vibration rises by `8 + 2 × excess grams` percentage points/sec. Inside, recover 15/sec. At 100% or timeout, **ROUGH** within twice finishing tolerance, otherwise **THROWN**.
- Balanced earns 100 + up to 60 for remaining time + up to 40 for accuracy (linear to zero at tolerance). Rough earns 40. Thrown earns zero. Advance after 1.2 seconds.

### Curve

| Grade | Sockets | Solution weights | Tolerance | Time |
|---|---:|---:|---:|---:|
| 1 | 8 | 1 | 3g | 20s |
| 6 | 8 | 2 | 2.5g | 20s |
| 12 | 12 | 2–3 | 2g | 19s |
| 20 | 12 | 3–4 | 1.5g | 18s |
| 30 | 12 | 4–5 | 1g | 16s |

Generate backwards from legal placements. Represent their opposite resultant as one fixed mass, later split into two vectors summing exactly to it. Start with two of each weight. Gradually remove spare stock and block up to three unused sockets. Enumerate solutions to reject accidental shortcuts. Introduce between-socket masses around grade 4.

**Juice:** Metallic clacks pitched by weight, accelerating strobe, juddering housing (keep touch targets stationary), sparks on thrown, a bright concentric pulse and perfectly smooth rising whine on balance.

## 2. Trim

**The fun:** Learning to anticipate the machine. One well-judged tug brings three needles home together. Then you're holding your breath through the last fraction of a second.

**The danger:** Chasing lag, fighting invisible randomness, endlessly losing a nearly completed settle.

### Play

Four vertical instruments, shared horizontal green stripe, red ends. Each has a white needle, brass valve handle and faint target tick showing where the needle is heading.

Drag anywhere in a column, relative to finger movement. Full board height moves the valve 100 units. Support simultaneous fingers.

- Needle target = `valve + coupling × sum(adjacent valves) + disturbance`. Missing neighbours contribute zero. Valve range ±65. Display ±50. Needle approaches target exponentially, time constant 0.20s.
- Disturbance is a slow sinusoid with independent phase per gauge, amplitude 5, period 12–18s, plus a persistent offset.
- Start with two offsets of ±20. Green is ±10. Red begins at ±38.
- All green fills a shared settle bar in 1.5s. Leaving green drains it at half speed. Allow corrections throughout.
- Any red builds strain at 20%/sec, otherwise recover 12%/sec. Full strain trips the machine, resets valves and disturbances, and retries the round. Three trips end the shift.
- Settle earns 100 + `max(0, 100 − 5 × elapsed seconds)` since the previous settle, including retries. After 0.7s, kick one or two offsets by 18–28, keeping offsets within ±25 and ensuring at least one target leaves green. Preserve valve positions.

### Curve

| Grade | Gauges | Coupling | Green | Lag | Drift period |
|---|---:|---:|---:|---:|---:|
| 1 | 4 | .10 | ±10 | .20s | 12–18s |
| 10 | 5 | .18 | ±8 | .28s | 10–15s |
| 20 | 6 | .24 | ±7 | .35s | 8–12s |
| 30 | 7 | .26 | ±6 | .42s | 7–10s |

Interpolate both puzzles' curves. From grade 15 introduce negative coupling on individual links, clearly marked with opposing arrows. Illuminate affected neighbours while dragging.

**Juice:** Each green needle adds a note to a chord. The settle bar lights six sequential lamps. Full chord, pneumatic thunk, brief golden flash, then a visible pressure kick.

**My bet:** Balance will win the first minute. Trim might win the fiftieth shift. I'd particularly watch whether Tim starts making deliberate multi-gauge corrections in Trim and whether he starts solving Balance wheels before touching them. Those are the signs each puzzle has legs.