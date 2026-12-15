Stage 4 is complete for the **Foundry Courser**.

- Main deck — 112×40
- Bridge inset — 38×23
- NAV sprite — 38×14
- Distant sprite — 15×6
- All three motion atlases built successfully.

[View the preview sheet](tools/art_src/ships/courser/preview/plan_sheet.png) · [Read the coordinate handoff](tools/art_src/ships/courser/astra_out_rooms.md)

All four grids passed validation. I verified all six 7×7 crew clearances, the bridge overlay, and the matching ladder positions.

I adjusted only the helm bounds in `rooms_layout.json`. The handoff also flags the existing reversed cargo and Electrical coordinates in `ship_info.gd`.

No Dray files or game code were changed. Nothing was committed.