# Location screens: three venues

Agreed by Tim, 13 Dec 2026 (design doc: https://claude.ai/artifact/7Pury4srpuYE9RWvxjPjWV).
This replaces the earlier tappable-painting and harbour-office plans
(`home-view-brief.md`, `home-view-codex.md`). Built in `game/screens/port.gd`.

## The model

Every location (port, planet or station) has exactly **three venues**. Each
venue has a fixed job and a local name. **There is no overview.**

| Slot | Job | Brassmoor | Kettle Reach |
|---|---|---|---|
| social | People here, crews hiring, guild notice, **Comms**, **Locker** | Noodle Bar | Cantina |
| ships | The **WORK** lever, **All Work**, berths and arrivals, your ship or fleet, the **Chart** | Docks | Fuel Dock |
| trade | Price board (fuel, rations, parts), "trading opens soon", the tug for sale | Freight Exchange | Market (dark) |

- **Paintings are never tappable.** Each venue has its own painting, so each
  place keeps its own sense of place (Escape Velocity, not a menu of hotspots).
- **Navigation is the button band**: three buttons across the bottom 24 px
  of every painting. The painting reserves and paints the band's backing.
  Code draws the buttons from the location's **skin** (frame colours, font,
  normal, pressed and dark states), so they match across that location's
  paintings. Exactly one button is always pressed: the venue you're in.
- A location can mark a slot **dark** ("No market at Kettle Reach"). The
  button stays in its place, unlit, and tapping it shows a short note.
- You **arrive at Ships** (you came by ship), and first sign-on lands there
  too. Reopening the app returns you to the venue you were last in (saved).

## Layout

- The **counter** (below the painting) has a **fixed height of 160 design px
  on every phone**, including the bottom safe inset, and **never scrolls**.
  Every venue's content must fit it. Boards drop rows that don't fit.
- The **painting takes the rest**: 160 px on 180x320, about 262 px on 195x422.
  It is bottom-anchored with the band at its bottom. Quiet ceiling or sky
  fills above when the art is shorter. Paintings are 216x264 and compose so
  the bottom 160 px reads on its own.
- The screen owns this height; `RoomView.SCENE_H` stays for other screens.

## On every venue

- **Header**: the location name top left, credits top right, each on a dark
  plate so they read over busy art.
- **Pinned goal**: a small paper ticket next to the credits. Tap it for the
  Goals sheet. Pin exactly one goal: Save for your tug, Reach Electrical
  grade 3, Visit Kettle Reach, Work 5 shifts. Goals show progress and get a
  DONE stamp when complete. Done stays done. The pin is never swapped
  automatically.
- **Dispatch**: a one-time stamped slip at the top of whichever counter you
  open into, e.g. "ARRIVED · KETTLE REACH / Grey Tern +24 CR". It is built
  from ledger and log records newer than a saved last-seen marker and goes
  away when tapped. The shift report marks things seen, so a shift you just
  watched being paid doesn't come back as a dispatch.

## Ships (Docks)

- **WORK lever**: one tap starts the best shift right now. Ranking: a
  dockside shift at the station you last worked, then dockside at any other
  open station, then **JOIN SHIP** underway, which opens a terms sheet first
  (destination, time in space, berth and grade, shift pay and berth wage).
  With nothing on offer it reads **FIND WORK · Magpie due in 3m** and opens
  All Work. The pick is kept while it stays valid, so it doesn't flicker
  between ships, and it is re-checked on tap. It shows whether you're
  rested, tired or worn out.
- **My ship** line (only if you own one): "SUNNY · Bound for Cinder Cut".
  It opens her NAV, SHIP and DECK from afar (`screens/aboard.gd`). Use
  `--own=SUNNY --lane=cinder --away=9` to test it, `--mine` to be aboard,
  `--screen=afar` to open her views.
- **ALL WORK** (station strip plus berths and arrivals) and **CHART** (both
  ports, the lane, ships in transit as moving dots from `World.ship_at`,
  ETAs, what's docked where, and you).
- **Berths & arrivals** board: tap a berth to sign on.

## Social (Noodle Bar)

People here (you first, "+N" past two lines), crews hiring (tap to sign
on), "No guilds in Brassmoor yet", and **COMMS** (channels Port, Crew,
Guild: port traffic comes from the real timetables) and **LOCKER** (skin,
hair, colour, beard, hat, outfit, colour, trousers, using the v3 look layers
and saved through `Game.set_look`).

## Trade (Freight Exchange)

The tug for sale (price, what you have, how far to go) and a read-only price
board. Prices are deterministic per port and drift with galaxy time (two
slow swells), with a rising, falling or steady word. Trading opens soon.

## People in the paintings

- Each painting's json gives `feet` (x in the 180 design frame, y in the
  painting) with `crowd` [facing, action] per spot, player first, and
  `lanes` [x0, x1, y] for crowd specks (x in the 216 painting frame).
- Fill order: **you first**, then NPCs from `World.crowd()`. These are crews
  of docked ships and dock hands at the Docks, hands between berths in the
  social venue, and traders at the exchange. The crowd is deterministic per
  15-minute window, so every client agrees on it. Real players will slot in
  here later.
- Full-size 32x40 people stand at the feet spots, on the near deck. In
  "mixed" venues (Docks, Freight) the rest become **crowd specks** walking
  the lanes behind the rail. These are 3x6 figures drawn by code from a
  person's hair or hat, skin, outfit and trouser colours, with a two-frame
  walk. They aren't identifiable and need no drawn art. Your own speck
  carries a gold pip. The Noodle Bar is "full" (no specks). Past capacity,
  a plate says "and N others".
- Figure sizes are always read from `Crew` and `Specks`, never hard-coded.

## Data

`game/data/locations/<port>.json` gives each slot's name, art (a painting in
`game/art/rooms/`), size ("full" or "mixed"), dark flag and note, plus the
band skin and the base prices of goods. Until a venue's painting exists,
`placeholder` builds one from another painting (region, zoom, palette shift
"warm" or "cool"). Kettle Reach uses cool-tinted Brassmoor paintings for now.

## Code map

- `core/places.gd`: location data, skins, art and placeholders, prices
- `core/world.gd`: `crowd()`, `port_traffic()`
- `autoload/game_service.gd`: `venue/set_venue`, `pick_work/best_work/work_still_good`,
  `goals/pin_goal`, `dispatch/mark_seen`, `owned_ships`, `set_look`, `dev_place`
- `screens/port.gd`: the location screen. Boards update in place every
  second and are never rebuilt. The screen rebuilds only when the crowd changes.
- `ui/button_band.gd`, `ui/specks.gd`, `ui/work_lever.gd`, `ui/goal_tab.gd`,
  `ui/dispatch_slip.gd`, `ui/rows_board.gd`, `ui/counter_rows.gd`, `ui/sheet.gd`,
  `ui/sheets/*`
- Dev args: `--venue=`, `--at=kettle`, `--open=goals|allwork|chart|comms|locker|buy|fleet|join`,
  `--tap-band=<slot>`, `--arrive`, `--own=<name>`, `--credits=<n>`, `--no-devbar`
- Tests: `game/tests/test_venues.gd`
