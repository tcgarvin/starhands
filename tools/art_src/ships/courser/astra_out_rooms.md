# Foundry Courser · Stage 4

[Outside, bridge, main deck and small sprites at 4× and 1×](preview/plan_sheet.png)

## Placement for SHIP

Coordinates are zero-based pixels from the upper left, with the bow to the right and port at the top. Each centre has a solid 7×7 patch for the figure and its outline.

- `engine` on the main deck — **(34, 20)**
- `workshop` on the main deck, station `electrical` — **(49, 24)**
- `cargo` on the main deck — **(49, 13)**
- `galley` on the main deck — **(60, 20)**
- `hall` on the main deck — **(73, 16)**
- `bridge_at`, top-left of the 38×23 inset on `top.txt` — **(54, 8)**
- `helm_seat`, local to the inset — **(24, 10)**, giving **(78, 18)** on the ship

The current Courser entries in `ship_info.gd` place Electrical to port and cargo to starboard. Use the centres above for both the station spots and the walking positions. The hold sits directly under the red port hatch.

## The cutaways

The [112×40 main deck](preview/plan.png) keeps the outside silhouette. A single shaft runs from the bell to the green barrel and its hot brass hub. Two tied mail sacks sit beside two crates. Across the bulkhead, a cyan meter lights the electrical cabinet above the workbench. The galley has a red banquette, a table with a cup, a sink and a stove. The gangway leads through the port door into the hall.

The [bridge inset](preview/plan_bridge.png) keeps the cream rim and red stripe. A chart desk sits aft of the padded helm seat, with a brass wheel between the instrument banks at the three forward panes. I adjusted only the helm bounds in `rooms_layout.json` to follow the cabin from the aft wall to the glass. The ladder occupies x 68–75, y 23–29 on both decks.

## Small sprites and motion

I redrew [NAV](preview/nav.png) at 38×14 and the [distant ship](preview/far.png) at 15×6. The far sprite keeps a brass point at each end for the fin and lamp.

The bow lamp dips to amber every 4.2 seconds on `tug_running` in top and NAV. Underway, a cool glint travels down the bell in five frames over 1.57 seconds on `tug_drive`. Top and main share the same drive frames. The main deck keeps a steady lamp, following the Dray’s drive-only plan.

All four grids passed `grid.py`. I checked the inset over the hull, the six crew footprints, the matching ladder pixels and the packed motion frames. The Courser reuses the Dray’s DECK paintings.
