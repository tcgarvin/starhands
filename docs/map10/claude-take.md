# Claude's take: ten ports and express runs

Written before reading Codex's, from `brief.md`.

## Six new ports
The old four sit in a 10 x 12 box. Doubling the map means doubling its span, not just its port
count: the new six go around the outside, roughly 27 x 23 units in all, so the four old ports
become "the Inner Ring" and a corner-to-corner trip is three or four lanes.

| Port | Kind | At | Makes | Needs |
|---|---|---|---|---|
| Keelwright | Orbital shipyard: an open lattice of slipways with hulls half-built in them | (-8, 0) west | nothing traded (hulls, later) | parts, timber, glass, fuel, rations |
| Fernhollow | Forest moon: a timber town on stilts among giant trees, under a huge planet | (-6, 9) west, shadow side | timber | parts, fuel, rations |
| Saltglass | Desert world: a canyon town of mud domes and solar glass furnaces | (6, -14) far sunward, near the Lamp | glass (from local sand and fuel) | fuel, rations, parts |
| Dimmet | Tidally locked world's twilight band: tea terraces lit by lanterns in endless dusk | (-6, -9) sunward west | tea | fuel, parts, crops |
| Updraft | Cloud city in a violet gas giant's upper air: gondolas and balloons | (19, -3) east past Kettle | fuel (skimmed gas, a second source) | rations, parts, timber |
| Fathom | Ocean under an ice moon's shell: a town in air-domes on the sea floor | (17, 9) east, shadow side | rations (fish and kelp, a second source) | fuel, parts, glass |

## Goods: three more, eight in all
- **Timber** (Fernhollow): Cinder Cut's shoring and the Yard's fittings use it. Cinder's register
  already says "timber and iron bracing": now we know where it comes from.
- **Glass** (Saltglass, from local sand + fuel): Sunstead's glasshouses and Keelwright's viewports.
- **Tea** (Dimmet): drunk at every port in small amounts; a luxury with a high value, the cozy good.
Second sources for two staples at the far end of the map (Updraft fuel, Fathom rations) keep long
hauls from being the only way the edges eat. Keelwright is a pure sink, the big new demand.

## Ramps
Nine ramps are unclaimed: SHELL, PEACH, COCOA, VIOLET, NEBULA, BLUE, MOSS, LIME, NEON. Twelve are
needed. Bend: each new port claims one **signature** ramp nobody else ever dominates, and a second
dominant that is either another unclaimed ramp or STEEL/IRON (neutrals, one port each). The test that
matters is still the review sheet (name the port at quarter size, value in greyscale).
- Keelwright: STEEL + BLUE, accent CYAN (weld light). Shape: trusses and grids.
- Fernhollow: MOSS + COCOA, accent LIME (glowing fungus). Shape: verticals: trunks, stilts, ladders.
- Saltglass: PEACH + SHELL, accent YELLOW-free... accent ICE (the glass itself). Shape: stepped strata and mesas.
- Dimmet: NEBULA + IRON? No: NEBULA + VIOLET, accent PEACH lanterns (if not dominant elsewhere). Shape: tiers of overlapping eaves.
- Updraft: NEON + ... (gas giant pinks) with LILAC; shape: suspended teardrops on cables.
- Fathom: BLUE conflicts with Keelwright. Fathom: CYAN? Cinder's accent. Here the budget runs out.

So: Saltglass PEACH + SHELL, Fernhollow MOSS + COCOA, Dimmet NEBULA + VIOLET, Updraft NEON + LIME?
(acid storms)... It doesn't close nicely. Honest answer: give Keelwright STEEL + IRON (a neutral
yard of bare metal; the one place made of neutrals, lit by CYAN welds) and Fathom BLUE + LIME (deep
sea and bioluminescence), Updraft NEON + accent PEACH clouds... Codex to check.

## Lanes and express runs
Lanes (12 new): Keelwright-Brassmoor, Keelwright-Fernhollow, Keelwright-Dimmet, Dimmet-Brassmoor,
Dimmet-Sunstead, Saltglass-Sunstead, Saltglass-Kettle, Fernhollow-Cinder, Updraft-Kettle,
Updraft-Saltglass?, Fathom-Kettle, Fathom-Cinder, Fathom-Updraft.

Express runs: a ship's route has two ends and an optional `via` list of ports she passes without
docking, along real lanes. Her leg is the whole path; contracts go end to end (the via ports
don't trade with her). Two or three express services: Brassmoor-Updraft via Kettle, Keelwright-Kettle
via Brassmoor (the long trunk), Fernhollow-Fathom via Cinder. Aboard, NAV shows the via port sliding
past behind her (station scale, a few berths, no docking), and the route plate says "via Kettle Reach".
On the chart the express ship's dot follows the lanes, and the route list says "via".

A hand crosses the map by express or by changing ships; teleport stays for 10 CR.

## Landmarks
- West (Keelwright, Fernhollow): **the Forge**, a red dwarf? No: Fernhollow's parent planet, **Grandmother**,
  a huge cloudy green-grey world, visible from the west.
- Far sunward (Saltglass, Dimmet): the Lamp is already there, bigger as you approach.
- East (Updraft, Fathom): Updraft's gas giant, **the Bellows**, a violet storm-banded giant (no ring,
  unlike Tallow); Fathom's moon orbits it too.

## Chart
Fixed scale ~7 px per unit doesn't fit; make the chart a map you drag, at ~8 px per unit, opening
centred on you, with region names written faint across the empty space (THE INNER RING, THE WESTERN
YARDS, THE BELLOWS). Scale bar ("1 hour by Courser"). Ports stay the same size; distances feel real.

## Risks
Art: 6 ports x 5 paintings = 30 paintings, plus landmarks. Cut first: the trade venues could share
the Exchange board UI, but the paintings can't be cut by the rules. Economy: three new goods across
ten ports is 80 rows; the sim must say they stay in bounds. Ships: ~26 new ships to name.
