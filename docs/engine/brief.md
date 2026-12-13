# Brief: the next duty-station puzzle for Spacehands

You are a game designer working with Claude on Spacehands (repo here: a Godot 4.8 iOS game,
"cozy Star Wars" pixel-art space MMO in the spirit of Puzzle Pirates). Read README-level context
from docs/ (robot-crews-speed.md, location-screens.md, art-direction-v3.md) and the code in
game/ (game/core/world.gd STATIONS, game/core/ship_stats.gd, game/autoload/game_service.gd,
game/screens/electrical.gd, game/puzzles/shunt/*).

Tim's prior prototype puzzles (design notes + JS engines) are in the knowledge folder added
to this session: crucible, changeling, keystone, hunch, logjam, jostle, tumble, meld, lasso,
scurry, pluck, stray, critical mass (quorum-design.md), shunt.

Shunt is now live as the Electrical station and Tim says it works well. He wants the next
station puzzle. Constraints (Tim's standing rules):
- Every duty-station puzzle needs a time / working-pace element (Shunt: the clock eats charge
  while you think).
- Much longer, gentler difficulty curve than the prototypes: introduce concepts early, hold
  difficulty for a long time, move up only when the player is clearly cruising
  (StationSkill: fractional grade per shift).
- A shift is one puzzle (~1-3 minutes), partial credit, replayable deterministically from an
  action log by the authority (ShiftRules.replay_*).
- Shifts feed ship stats (ShipStats): speed = helm 0.35, engine 0.35, electrical 0.30;
  cargo currently feeds no stat. Robots man every seat; a hand stands the robot down.
- Stations not yet built: Cargo ("stow the hold so nothing shifts"), Helm ("hold the course
  through traffic and debris"), Engine ("keep the drive in balance and the heat down").
- The original plan doc said Cargo = Tumble next, Helm = Crucible or Lasso, Reactor = Critical
  Mass, Hull = Keystone, Bilge = Logjam. That plan predates the time-element rule.
- Art: 16-bit pixel, Spacehands 96 palette, the machine is a diegetic enamel console with the
  room above it reacting to the puzzle.

Please give your own independent recommendation (around 600-900 words):
1. Which prototype should be the next station, and which station it belongs to. Rank your top
   three with one-line reasons. Weigh: fit to a ship station's fiction, a natural time element,
   how well Tim liked it in playtest notes, how different it feels from Shunt, touch on a phone,
   and whether it feeds a stat that matters now.
2. How to adapt your pick into a shift: what one shift is, what ends it, partial credit, what
   the time pressure is, how the room/console reacts.
3. A gentle grade curve sketch (grades 1..30+): what's introduced when, what tightens slowly.
4. Deterministic replay: what the action log looks like.
5. The biggest risk and how you'd test it.
Be concrete and opinionated. Disagree with the old plan if you think it's wrong.
