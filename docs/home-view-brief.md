# Home view (ashore) – design brief, round 1

Written by Claude, 13 Dec 2026, for Codex to critique and riff on.

## Tim's ask (paraphrased)
When you open the app, or you're at a planet/station and not aboard a ship,
what is in front of you? Today the port screen is tuned for a hand looking
for a job: port painting, tug savings, a station strip (Electrical live,
Cargo/Helm/Engine "soon"), and a berths/arrivals board. Screenshot:
game/screens/port.gd, render in build/snapshots.

V1 should be more general. Players will soon hold several roles and need to
reach each quickly from login:
- get to work (shifts, berths) – the main thing today, must stay one tap
- manage your own ship (supplies, crew) – not yet, but needs a home
- fleet management (several ships)
- galaxy map
- comms / crews / guilds
- market (prices)
- character customization
- a pinned quest/goal (Tim likes "pinning keeps it on the front page")
NOT a grid of icons. "Something more intuitive and pleasing."
Must feel like an MMO (shared ports, other people, ships coming and going)
even while single-player. 180x320 design (phones run ~195x422). A parallel
thread is redrawing art with bigger (Starbound-ish) characters and a taller
scene (128 -> 160..192 px), less flat.

## Claude's proposal: "the port is the menu"
Puzzle Pirates spirit: places in town, not menu items.

1. **Scene (top, ~170 px): the concourse painting is navigable.** Places in
   the painting are tappable and carry a small hanging enamel sign so they
   are discoverable: DOCKS (the bay under the deck, your ship's berth),
   MARKET (crates/stalls), CANTINA (comms, crews, guild notices), the big
   window/clock = CHART (galaxy), and YOU (your own figure = locker/character).
   Header in the scene: port name (tap = chart), credits.
2. **Pinned ticket** under the scene: the one thing you're working toward
   (default: your tug savings). Tap to swap the pin from a short goals list.
3. **GET TO WORK**: a big brass primary control with the best live offer on
   it ("Electrical, Grey Tern, now · ~52 CR"). Opens a Work sheet: shifts by
   station and berths.
4. **Your ship slot**: as a hand, an empty dashed berth ("no ship yet").
   Later shows your ship (supplies, crew, status); with several, a fleet
   carousel. Captain role lives here.
5. **Port ticker** at the bottom: a live line of port happenings ("Grey Tern
   docked, 2 berths open", "Pip made Electrical grade 3") – MMO pulse; tap
   for Comms.
Each place opens as a sheet over the port (like the station sheet today);
future areas are believable stubs.

## Open questions for Codex
- Is diegetic place-navigation intuitive enough on a phone, or a trap?
- Better metaphor for the bottom half? (ledger, wristcomp, ticket wallet…)
- How should it change when you're aboard vs ashore vs owning a ship?
- What is the first thing a returning player should see ("while you were away")?
