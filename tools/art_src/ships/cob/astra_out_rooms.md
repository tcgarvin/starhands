# Foundry Cob · Stage 4

[Outside, bridge, main deck and small sprites at 4× and 1×](preview/plan_sheet.png)

## SHIP placement

Coordinates are zero-based pixels from the upper left. The bow points right and port is up. Each centre has a solid 7×7 patch for a crew figure and its outline.

- `engine` on the main deck — **(29, 27)**
- `workshop` on the main deck, station `electrical` — **(48, 37)**
- `cargo` on the main deck, station `mining` — **(49, 14)**
- `galley` on the main deck — **(66, 25)**
- `hall` on the main deck — **(79, 17)**
- `bridge_at`, top-left of the 31×27 inset on `top.txt` — **(60, 14)**
- `helm_seat`, local to the inset — **(20, 11)**, giving **(80, 25)** on the ship

Use the hold centre for both `rooms.cargo` and `spots.mining`. The ladder occupies x 77–83, y 30–36 on both decks. The room bounds in `rooms_layout.json` are unchanged.

## Cutaways

On the [136×56 main deck](preview/plan.png), two iron shafts run into green drives with hot brass hubs. Under the port hopper, copper, gold, malachite and cobalt spill down the chute. A separate bin holds amethyst and quartz. The Mining console faces the forward bulkhead, with a view of the grip on its screen.

Across the bulkhead, the Electrical cabinet sits beside the workbench, clear of the passage from the engines. A cup sits on the galley table opposite the stove and sink. The port gangway leads through a glazed door into the hall, with the ladder on the starboard side.

The [bridge](preview/plan_bridge.png) keeps the white blaze and looks through the original three panes over the jaws. The helm has a padded seat, brass wheel and instrument banks. A chart and a pair of red-handled grapple levers sit aft.

## Small sprites and motion

I redrew [NAV](preview/nav.png) at 46×19 and the [distant ship](preview/far.png) at 18×8. NAV keeps the open hopper, both bells and three rows of sky between the tips.

On top and NAV, the paired intake floods dip to amber together every 4.2 seconds on `tug_running`. The small lights inside the jaws stay steady. Underway, a cool glint crosses both drive lips in five frames over 1.57 seconds on `tug_drive`. Main shares the top drive frames and keeps its lights steady.

All four grids passed `grid.py`. I checked the bridge over the hull, matching ladder pixels, all six crew patches, the unchanged outline and grapple, and all three packed motion atlases. The Cob uses the Foundry family's existing DECK paintings.
