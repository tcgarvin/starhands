# Balance and Trim: agreed prototype spec (Fable + Codex, 18 Dec 2026)

Fable read Codex's spec (proto-codex.md) and reconciled it with its own. Built as proto/balance.html and proto/trim.html.

Balance trains an eye; Trim trains a touch. Both should make a rattling machine sound beautiful once it's right.

## Shared shell
- Standalone HTML, canvas, portrait-first, Shunt chrome. Stats: Grade, Round, Score. Timer and danger meter inside the panel. One coaching line.
- Help: rules, grade picker 1-30, feel toggles. Grade, sound and toggles saved locally.
- Shift = 6 rounds. +1 grade for 5 successes, +2 for 6 with score >= 900. Never demote. End banner: score, per-round results, promotion.
- Continuous machine tone whose roughness tracks error.
- Curves interpolate linearly between grade 1, 10 and 30.

## Balance
- Stationary wheel, strobe ring. Fixed brass lumps in grams. Tray 5/10/15 g with stock. One weight per socket.
- Imbalance = vector sum of mass x rim direction. Hub dot at 1 g = 2% of radius (clip 70%).
- Inner circle = finishing tolerance. Outer circle contracts from 25 g to tolerance over the round time.
- Outside the outer circle vibration rises (8 + 2 x excess g) %/s; inside recovers 15 %/s. At 100% or timeout: ROUGH within 2x tolerance, else THROWN.
- Generated backwards from a legal placement; reject shortcut solutions.
- Drag from tray, snap within 40 px; drag installed weight to move; tap to return.
- Toggle Preview (default live hollow dot / on drop). Toggle Finish (default lock on release / hold SPIN 4x, judged at full revs).
- BALANCED 100 + up to 60 time + up to 40 accuracy; under 0.5 g = DEAD TRUE. ROUGH 40, THROWN 0.

| | G1 | G10 | G30 |
|---|---|---|---|
| Sockets | 8 | 8 (12 from 12) | 12 |
| Solution weights | 1 | 2-3 | 4-5 |
| Tolerance | 3 g | 2.2 g | 1 g |
| Time | 20 s | 19 s | 16 s |
| Spare stock | 2 each | solution + 2 | solution + 0-1 |
| Blocked | 0 | 1 | 3 |
| Lumps | 1 on a socket | 2 between sockets (from 4) | 2 |

## Trim
- Gauges share a green stripe, red both ends; display ±50, valve ±75.
- Target = valve + c x (adjacent valves) + disturbance; needle chases with time constant tau.
- Disturbance = offset + drift; start with two offsets of ±20.
- All green fills a six-lamp settle bar in 1.5 s; drains 1x when not. After a settle, 0.7 s telegraph then one or two offsets step 18-28 (within ±25, one target leaves green). Valves keep positions.
- Red builds strain 20 %/s, recovers 12 %/s. Full = TRIP: reset and retry; 3 trips end the shift.
- After 20 s on one settle drift doubles ("running hot").
- Drag anywhere in a column, relative, full height = 100 units, multi-touch. Pipes show coupling; negative links in a different colour with opposing arrows.
- Toggles: Lag (snappy x0.5 / standard / heavy x2), Drift (sine / ramp / off), Target tick (auto fade grades 4-6 / always / never).
- Settle = 100 + max(0, 100 - 5 x seconds since last settle).

| | G1 | G10 | G30 |
|---|---|---|---|
| Gauges | 4 | 5 | 7 |
| Coupling | 0.12 | 0.20 | 0.30 |
| Green | ±10 | ±8 | ±6 |
| Tau | 0.35 s | 0.50 s | 0.70 s |
| Drift amp | 5 | 6 | 8 |
| Drift period | 12-18 s | 10-15 s | 7-10 s |
| Kicks | 1 | 1-2 | 2 |
| Negative links | 0 | 1 | 2 |

## Where they differed
| Point | Codex | Fable | Picked |
|---|---|---|---|
| Balance preview | Live hollow dot | Reveal on drop | Live default; toggle |
| Balance finish | Instant lock | SPIN throttle | Lock default; toggle |
| Trim lag | 0.20-0.42 s | 0.6-1.0 s | 0.35-0.70 s; toggle |
| Trim drift | Sinusoid | Linear reversing | Sine default; toggle |
| Target tick | Always | Gone by grade 3 | Fades grades 4-6; toggle |
| Settle drain | 0.5x | 2x | 1x |
| Negative coupling | From 15 | From 5 | From 10 |
| Grade range | 1-30 | ~10 | 1-30 |
| Scoring | Flat time bonus | Streak multiplier | Flat |

Watch: does Tim solve Balance wheels before touching them; does he make deliberate multi-gauge moves in Trim. If Balance with live preview + lock feels like scrubbing, flip both toggles.

## Built (18 Dec 2026)
- Balance: proto/balance.html, artifact https://claude.ai/artifact/Swq2zXkRKKYFXMXSizKtHG (slug d21c3b77-b6af-409c-a23c-433aa7c59f1b)
- Trim: proto/trim.html, artifact https://claude.ai/artifact/WdumoUeswKVpFFgG9Js5on (slug f00051ab-e722-43b0-9255-9c06534e5349)
- Builder's choices: the clock waits for the first touch of a shift (as Shunt does); generated wheels start inside the outer ring (resultant 6-22 g); a THROWN wheel shows the hidden answer; window.__proto steps the loop for tests.
