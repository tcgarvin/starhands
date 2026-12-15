# Foundry Cob · Stage 1

[Four outside views at 4× and 1×](preview/four_views.png)

**Keep Cob.** It’s a short, sturdy word for a short, sturdy horse. Dray, Courser and Cob sound like three jobs you could ask the same yard to build for. I’d keep Little Ember and Moth as the individual boats’ names.

## The grip

I hung the jaws on a diagonal. One reaches over the rock from port, the other cups it from below to starboard. That leaves a bite of sky between the fingers in both long views. From ahead you can see straight through the middle to the two floodlights and the intake. The small lamps under the yellow bands point into the empty grip. I’d start a motion test with the rock centred near x 117, y 28, z 40.

Most of the length ahead of the gangway belongs to the grapple. I gave the Cob the beam to carry her load under a much shorter roof than the Dray’s. The twin bells straddle a stubby fin, the feet spread wide and the hopper sits low enough for the bridge to look back over its lip. There are scraps of all six Hew ores down in the chute. A streak of grit has taken the white paint off below it.

## Dimensions and checks

| View | Pixels |
| --- | --- |
| [Top](preview/top.png) | 136 × 56 |
| [Port side](preview/side.png) | 136 × 64 |
| [Front](preview/front.png) | 56 × 64 |
| [Rear](preview/rear.png) | 56 × 64 |

All four hand-drawn grids passed `grid.py` with the Dray’s key plus Spacehands 96 colours for dust, hazard paint and ore. I checked the previews together at both sizes and beside the two other Foundry hulls. The end silhouettes match exactly when mirrored. All 19 [landmarks](landmarks.txt) land on painted pixels and agree on their shared axes.

I also tried the top outline by hand in solid ink at 46 × 19. The hooks still turn inwards with three clear rows between the tips. That was a temporary silhouette study. The finished NAV sprite belongs to the later pass.

## Room clearances

These rectangles fit inside the top and side silhouettes. Coordinates are zero-based and inclusive, with x increasing towards the grip, y towards starboard and z down. The gangway meets the main deck at z 51. The bridge floor is at z 21.

| Space | Top x | Top y | Side z | Fit |
| --- | --- | --- | --- | --- |
| Engine room | 17–34 | 10–45 | 25–50 | Across both drives |
| Ore hold and Mining | 36–58 | 5–26 | 25–50 | Port, 23 × 22 under the hopper. The aft round light looks into this room. |
| Workshop and Electrical | 36–58 | 28–48 | 25–50 | Starboard under the service hatch |
| Galley nook | 60–72 | 6–42 | 25–50 | Forward round light |
| Gangway hall | 74–90 | 8–39 | 25–50 | Extend the threshold to port for the door and steps. |
| Helm | 63–87 | 16–37 | 8–20 | Inside the roof cabin, with extra space forward under the rake |

A ladder at x 77–83, y 30–36 clears both decks. I’d put the Mining console against the forward wall of the hold with a live view down the jaw lamps. The hall and galley are in the way of a direct sightline from the hold. Bulkheads and room art are still open.
