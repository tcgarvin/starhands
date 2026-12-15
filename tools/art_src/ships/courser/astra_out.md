# Foundry Courser · Stage 1

[Four outside views at 4× and 1×](preview/four_views.png)

I wanted her to look as if the gangway were the last thing keeping her at the dock. The tall fin leans aft over a single green barrel. From above, the hull swells just ahead of the engine, then runs a long way down to the nose lamp. The narrow waist at the exposed iron drive and the flare of the bell give her a different outline from the Dray even in solid black.

The red hatch puts the last post straight into the hold. Its slot has a bright worn lip, a white envelope below it and a catch at the bottom. The crew can take a late bag with the gangway folded. I gave her a cream roof and carried the red stripe right over the hatch on top. The Dray’s orange brass, white trim, round lights and warm bridge glass belong to both boats.

## Size and checks

| View | Pixels |
| --- | --- |
| [Top](preview/top.png) | 112 × 40 |
| [Port side](preview/side.png) | 112 × 56 |
| [Front](preview/front.png) | 40 × 56 |
| [Rear](preview/rear.png) | 40 × 56 |

All four grids passed `grid.py` with the Dray’s unchanged key. I checked the colour views at both sizes and the silhouettes at 4×. The end silhouettes match when mirrored. A separate check found all 11 [landmarks](landmarks.txt) on painted pixels with matching shared coordinates.

## Room for the next pass

I checked these clearances inside both silhouettes. Coordinates are zero-based and inclusive. The main deck meets the gangway at z 45 and the bridge sits at z 19.

- The engine has x 19–38 through the middle of the barrel.
- At x 40–53 the hold fits on the port side at y 5–16, directly behind the red hatch. That gives 14 × 12 pixels, about 37% of the Dray’s 23 × 20 hold. Electrical has y 18–34 to starboard.
- The galley nook at x 55–64 gets the first round light. The hall at x 66–88 gets the second. The 13 × 18 door sits above the steps to the port gangway.
- A ladder at x 70–77, y 21–27 lands inside the cabin, leaving the forward glass clear for the helm.

These are space checks for the room review. Bulkheads and interior art are still open.

## Names

Keep all three. **Foundry** sounds like a maker’s mark cast into a Brassmoor engine cover. A **Dray** hauls goods from the docks, and a **Courser** is a swift horse. The pair gives the yard a naming tradition and tells me which boat to hire for a heavy load and which for the last post.
