## This run: the Foundry tug's seven deck rooms

Paintings game/art/ships/foundry_tug/deck_{engine,cargo,bunks,galley,hall,forepeak,helm}.png,
216x104 each, side-on, fore to the right. These are your own hand-drawn rooms (sources in
tools/art_src/ships/foundry_tug/deck_*.txt with key.txt there). Keys for the motion layer are
foundry_tug/deck_engine etc.

For each room: what naturally moves (engine glow and gauges, a galley kettle's steam, a bunk's reading
lamp, console readouts, viewports where stars could drift when underway...). Use "underway" where
it's real (the engine room thrums, viewports show stars streaming only underway). Give the rooms that
have a natural place for it an alarm lamp for "alert" on the shared "alert" clock (rotating beacon or
slow pulse); rooms with nowhere for one simply don't react.

The helm deck already has a live monitor drawn by code over its glass (the scope screen in
deck_helm.png): don't animate that monitor's glass.
