# Brief: more ports and a simple economy

Spacehands (this repo): a cozy, phone-portrait, 16-bit pixel-art space MMO in the spirit of
Puzzle Pirates, with an idle side. Godot 4, GDScript. Read `game/core/world.gd`,
`game/core/places.gd`, `game/core/ship_info.gd`, `game/data/locations/*.json`,
`docs/cargo/README.md` and `docs/location-screens.md` first.

## Today
- Two ports: Brassmoor (HUB, a ring station, has a Freight Exchange) and Kettle Reach
  (FRONTIER fuel stop on the edge of the belt, market dark). One lane between them.
- Ten NPC ships (robot crews, NPC owners and flags) run fixed two-port timetables. A ship's
  position is a pure function of galaxy time plus the shift events players log on her voyages,
  so every client agrees without ticking a simulation.
- Players are hands: they sign on to berths and work duty-station puzzles (Electrical = Shunt,
  Engine = Burn, Helm = Sweep, Cargo = Hoist, in port only). Work makes ships faster
  (ShipStats) or turns them around sooner (Cargo moves real manifest crates). Pay is credits.
- Prices are fake: `Places.price` is a port's base price for fuel, rations and parts drifting
  on two sine swells. Manifests are a crate count per hull, not goods. Nothing is produced or
  consumed. "Contract cargo" is a word on the Cargo screen.
- Next milestone: earn your first ship, a tug (7,500 CR). Mining and ship ownership come after.

## The task
Tim agreed to add more ports, and a simple economy, before ship ownership and mining:
- Raw materials come from known, predefined places on the map: ore and metals, crops, fuel
  feedstock and so on. A player should be able to learn the map ("Kettle is where fuel comes
  from").
- A simple production chain to start.
- Borrow what fits from Tim's Space Sim (`/home/timg/code/spacesim`: `docs/sim-design.md`,
  `docs/commodities.md`, `data/processes.yaml`, `docs/spaceport-design.md`,
  `docs/contracts-design.md`, `docs/decision-log.md`), but with much less emergent
  behaviour. Space Sim is an agent-based market sim with order books, actor brains, money
  created by government work; its decision log is a record of coordination failures (fuel
  stranding, idle ships, nobody standing ready to buy fuel, created money propping up the
  fleet).
- It is an MMO: the design must hold up with many players (hundreds to thousands on one
  shard), many player-owned ships later, and players who log off for a week. Determinism and
  the "pure function of time plus events" approach matter.

Constraints: cozy (no griefing, no total loss), attention-bounded, small content budget (each
port needs a painting per venue, three venues: social, ships, trade), phone portrait UI.

## What we want from you
Your own independent take, 900-1400 words, as Markdown:
1. A map: how many new ports for the first step (and why that many), each with a one-line
   identity, what it produces and what it needs. Lane layout.
2. The goods list and the production chain (keep it small; say what you cut).
3. How prices and stock work: what state exists, who holds it, how it changes with player and
   NPC activity, how it stays deterministic and cheap to compute for many clients, and how it
   resists exploitation (a thousand players all doing the best trade; bots).
4. How it touches play now: contract cargo on NPC ships, Hoist manifests, the Freight Exchange,
   hand pay; and later: your own tug, mining.
5. What to take from Space Sim and what to leave, with reasons.
6. The three biggest risks and your first build step.
Be concrete (numbers, data shapes). Disagree with the brief where it's wrong.
