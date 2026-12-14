# Brief: the third duty-station puzzle for Spacehands

You are a game designer working with Claude on Spacehands (this repo: a Godot 4.8 iOS game,
"cozy Star Wars" 16-bit pixel-art space MMO in the spirit of Puzzle Pirates, idle fleet side).
Context: docs/robot-crews-speed.md, docs/engine/README.md (Engine = Burn, the second station),
game/core/world.gd (STATIONS, SHIPS), game/core/ship_stats.gd, game/screens/engine.gd,
game/puzzles/burn/*, game/puzzles/shunt/*.

Tim's prior prototype puzzles (design notes + JS engines) are in the knowledge folder added to
this session: crucible, changeling, keystone, hunch, logjam, jostle, tumble, meld, lasso, pluck,
stray. (Scurry is now Burn; Shunt is Electrical; Critical Mass is reserved for a future Reactor
station on bigger ships.)

Live now: Electrical = Shunt (push-a-row match-4, the clock eats charge while you think),
Engine = Burn (realtime: a burn runs through conduit and never stops; turn sections ahead of it,
fill a gauge, run it out an exhaust port). Tim asked tonight for another station puzzle.
Not built: Helm ("hold the course through traffic and debris"), Cargo ("stow the hold so
nothing shifts"). Speed = helm 0.35, engine 0.35, electrical 0.30; cargo feeds no stat yet.
Helm is a seat on 6 of 10 ships. The Foundry tug has hand-painted rooms: engine, workshop,
cargo, bunks, galley, hall, forepeak, helm (bridge, nose window).

Tim's standing rules:
- Every duty puzzle needs a time / working-pace element.
- Much longer, gentler difficulty curve than the prototypes: introduce ideas early, hold
  difficulty a long time, move up only when clearly cruising (StationSkill, fractional grade per
  shift). A shift is one puzzle (~1-3 min) with partial credit, replayable deterministically from
  an action log by the authority.
- Robots man every seat at the robot floor; a hand stands the robot down for a shift.
- Duty screen: picture of the room above (reacts to the puzzle), console below, a ship status
  strip on top, a LEAVE button. Portrait 180x320 logical px. Spacehands 96 palette.
- Tim's notes on prototypes matter (see each design doc's "Tim, after playing" lines). He likes
  drag-to-push, dislikes enemies that interrupt area goals, wants goals not survival, no lives,
  chains made on purpose, visible "what will my tap do".

Give your own independent recommendation (600-900 words):
1. Which prototype, for which station. Rank top three with one-line reasons. Weigh fiction fit,
   natural time element, Tim's playtest feelings, how different it feels from BOTH Shunt and
   Burn (Burn is already a realtime "change the board ahead of a moving thing" game), touch on a
   phone, and whether it feeds a stat now.
2. What one shift is, what ends it, partial credit, the time pressure, how the room reacts.
3. A gentle grade curve sketch (1..30+).
4. The biggest risk and how to test it.
Be concrete and opinionated.
