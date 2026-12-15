# Brief: asteroid mining (a new duty station and mining voyages)

Spacehands (repo: this folder) is a cozy mobile 16-bit pixel MMO with idling, in the spirit of
Puzzle Pirates. You are a star hand with no ship, working shifts at duty stations aboard
robot-crewed NPC ships. Read first: `docs/economy/README.md` (four ports, warehouses, freight),
`docs/cargo/README.md` (Hoist: the port-only Cargo puzzle whose crates fold into a ship's dwell),
`docs/robot-crews-speed.md`, `game/core/world.gd` (ships, timetables), `docs/art/locations.md`.
Unported puzzle prototypes by Claude for Tim are in `build/knowledge/*-design.md` (Tumble,
Crucible, Keystone, Meld, Jostle, Pluck, Stray, Lasso, Changeling, Critical Mass). Critical Mass
is reserved for a future Reactor station. Burn (Scurry), Sweep (Hunch), Hoist (Logjam), Shunt are
taken.

## Tim's ask (14 Dec 2026)
"Before we add ship ownership, let's add asteroid mining as a game and get some bots running
mining. Mining should probably take a while. Thinking 20% loading, 20% transit, and 60% mining by
time, as a basic thought."

## Standing rules
- Every duty-station puzzle has a time component (a working pace), and a long, gentle difficulty
  curve by grade (show ideas early, stretch real difficulty slowly; StationSkill moves a fraction
  of a grade per shift).
- Every puzzle is always playable (Cargo has restowing at any port's sheds at nominal pay when no
  ship needs a hand).
- The world is MMO-shaped: ships are entities with timetables that are pure functions of galaxy
  time plus shift events. Robots do every job at x1; hands make things go faster or further.
- Cinder Cut is the mining port (a settlement in a hollowed asteroid; dark, red work lamps, white
  arc flashes, jagged rock and timber bracing; the Ember Veil beyond it). Ore feeds the warehouse
  economy (Brassmoor's parts works use 2 ore + 1 fuel). Today Cinder's ore comes from a fixed
  "the cut" production rate in game/data/economy.json.

## Questions
1. Which puzzle for the mining station, and how is it reframed? What is its time component?
2. What does a hand's shift do for the ship (the stat it feeds)? How does ore from a shift map
   to the ore a ship brings home?
3. How do mining voyages fit the timetable model (load at Cinder Cut 20%, transit 20%, mine 60%)?
   Where do they mine?
4. How do robot mining ships feed the economy (replace or share Cinder's fixed production)?
5. "Always playable": where can a hand mine when no mining ship is at the field?
6. Names: the station, the puzzle, the field, the ships.
7. What is the smallest first build, and what do you disagree with in Claude's take
   (`docs/mining/claude-take.md`, if you are shown it)?

Write a concise design take (under ~900 words), concrete numbers where you can.
