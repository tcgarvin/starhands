# Balance Lab: build spec (Fable, with Codex's sign-off folded in, 18 Dec 2026)

proto/balance-lab.html = balance.html plus a Machine picker in Help: Classic / Salvage / Rings / Twin-plane (saved). Grade 1-30, shift, tolerance, time, vibration, ROUGH/THROWN and points are Classic's unless stated. Curves: G1 / G10 / G30, lerp as now.

## Shared changes
- **Plain wheel in the mix**: round 4 of every non-Classic shift is a Classic wheel at the same grade.
- **Marks, text only, no points**, on a line under BALANCED: **One Stroke** (1 action), **First Time** (no weight handled twice), **Dead True**, **Blind** (preview off). An action = a drop onto a socket or a removal.
- Remove the SPIN toggle; lock on release always. Preview toggle stays (live / off).
- Generator rejects a wheel if any single action brings it inside tolerance when the plan needs 2 or more.

## Salvage
Somebody balanced this wheel badly. Installed weights are steel-grey discs with a slotted screw head and a chalk tick; tray weights stay brass; lumps unchanged. Same sizes, and a removed grey weight lands in the tray as stock.

**Player can**: drag a grey weight to any free socket (move), tap it or drag it off (remove), place from tray.

**Generate**: build the hidden final arrangement F (k weights) and lumps as Classic. Then derive the start:
- *Misplaced*: a weight of F sits on a wrong free socket. Fix: one move.
- *Surplus*: an extra weight on a socket F leaves empty. Fix: remove.
- *Missing*: a weight of F is in the tray. Fix: place.

| | G1 | G10 | G30 |
|---|---|---|---|
| k in F | 1-2 | 3 | 5 |
| Misplaced + surplus | 1 | 2 (one each) | 3 (at least one each) |
| Missing | 0 | 1 | 1-2 |
| Tray spares | 0 | 1 | 0-1 |

G1: tray empty; round 1 is one misplaced weight on the socket opposite its home (so the dot crosses the hub to centre), round 2 one surplus. Above G3 misplaced is 2 or more sockets from home. Start resultant 8-22 g.

**Feel**: lifting a grey weight removes its pull at once, so the dot swings while you carry it; the hollow dot shows where it lands. Removal: two ratchet ticks, a pop, the disc falls to the tray with a clink.

**Coach**: "Someone balanced this badly. Grey weights come off: drag one to a better socket." Surplus: "One weight too many. Tap a grey weight to take it off." THROWN hint: "Move the 10 g, remove the 5 g."

## Rings (and fans)
Shift: rounds 1, 2, 5 two-ring wheels; 3 and 6 fans; 4 plain.

**Two rings**: outer ring at 0.86 R, pull 1.0; inner at 0.43 R, pull 0.5. Outer 8 sockets, inner 4, staggered half a step (12 and 6 from grade 12). Dot scale drops to 1.5% of R per gram (clip 0.4 R) so it stays inside the inner ring. Snap 34 px, nearest wins. Any weight fits either ring.

| | G1 | G10 | G30 |
|---|---|---|---|
| k | 1 | 3 | 5 |
| Of which inner | 1 | 1-2 | 2-3 |
| Blocked (either ring) | 0 | 1 | 3 |

Reject if k outer-only weights also solve it. G1: one 7.5 g lump opposite an inner socket; answer a 15 on that socket.

**Fan**: 5 blades, 5 rim sockets, no inner ring (7 from grade 15). Classic generator with n = 5 and k at least 2. G1: two equal weights on the two sockets flanking the point opposite the lump.

**Feel**: while carrying, a brass lever line runs hub to weight, its length is the pull. Inner drops sound at 0.75 pitch and softer.

**Coach**: "Nearer the hub, a weight pulls half as hard." Fan: "No socket opposite. Two weights either side pull between them."

## Twin-plane
Two wheels side by side, both face-on, same orientation (no mirroring), labelled FRONT and BACK, a shaft band joining the hubs behind them. Centres at 0.26 and 0.74 of width, R = 0.235 of width, 8 sockets each, one shared tray. Dot scale 2.8% of R per gram (clip 0.6 R); outer circles start at 20 g. Snap 30 px.

**Rule**: M = lumps + weights on a face. Front dot = Mf - c Mb. Back dot = Mb - c Mf. BALANCED when both dots are inside tolerance on release. Vibration uses the worse dot; ROUGH if both within 2x tolerance.

| | G1 | G10 | G30 |
|---|---|---|---|
| c | 0.30 | 0.35 | 0.50 |
| Weights front + back | 1 + 0 | 2 + 1 | 3 + 2 |
| Tolerance | 3.5 g | 2.7 g | 1.5 g |
| Time | 25 s | 24 s | 20 s |
| Blocked, total | 0 | 1 | 2 |

Note: c does not start near zero as the joint plan said. Below 0.3 the far dot stays inside tolerance and there is nothing to see. Grade 1 is easy because only one face is heavy (12-18 g): both dots are off, one weight brings both home. Each displayed dot starts 4-18 g.

**Feel**: on a drop the near dot slides in, and 120 ms later a flash runs along the shaft and the far dot nudges the other way. Two hum tones, front on the root and back a fifth above, each as rough as its own dot; a face's strobe freezes while its dot is in tolerance. Both home: a clean chord. Hollow preview dots on both faces.

**Coach**: "Two faces, one shaft. A weight on one face nudges the other dot the opposite way. Bring both home." After a one-weight solve: "One weight, both dots."

## Built (18 Dec 2026)
- proto/balance-lab.html, artifact https://claude.ai/artifact/4KPdJYaFvGV8mLB6xPYoUp (slug 1adcbf5f-64c1-4c76-ae50-5411ed4b519d)
- Codex's review (docs: in thread) folded in: Salvage opener is 10 g; Rings dot clipped at 0.28 R; fan G1 two 10 g flanking; Twin G1 15 g with residuals under each face, 11 px minimum numerals, bigger tray hit areas; a move back to the same socket isn't an action.
- Builder's choices: the machine picker is a chip row under the title, not in Help; each machine keeps its own grade. Rings rejects outer-only and shorter solutions for 150 tries, then allows them (beating par is fine) so high grades generate in about 10 ms. Twin faces at R = 0.215 W with lump labels inside the face.
