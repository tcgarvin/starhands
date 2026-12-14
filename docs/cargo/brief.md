# Brief: Cargo, the fourth duty-station puzzle for Spacehands

You are a game designer working with Claude on Spacehands (this repo: Godot 4.8 iOS game, "cozy
Star Wars" 16-bit pixel-art space MMO in the spirit of Puzzle Pirates). Read: docs/helm/README.md,
docs/engine/README.md, docs/robot-crews-speed.md, game/core/world.gd, game/core/ship_stats.gd,
game/core/ship_info.gd (SHIP view stores, mocked), game/screens/helm.gd, game/puzzles/sweep/*.
Tim's prototype for this station: docs/cargo/logjam/logjam-design.md (+ logjam-engine.js).

Tim (today): "Let's add cargo, a puzzle available before launch and after landing. We load supplies
and contract cargo, and then unload contract cargo, as well as anything we're offloading to sell."
And: "robots can get it all done, but star hands working the duty make it go much faster."
Then: "Maybe it's not speed that increases like a multiplier, maybe it's actually a concrete
completion of some of the stuff to be moved." So: a turnaround has a real manifest of crates;
the robots work through it at a steady pace and she casts off when it's done; a hand's shift
moves actual crates off that manifest (the ones the puzzle cleared), so she leaves sooner.
Claude and Codex both ranked Logjam -> Cargo second last time. Cargo is only workable while the
ship is docked (her dwell between voyages), unlike the in-flight stations, which feed speed.

Standing rules: every duty puzzle has a time / working-pace element; a long gentle grade curve
(StationSkill: fractional grade per shift; introduce ideas early, raise real difficulty slowly);
a shift is one puzzle of ~1-3 min with partial credit, replayed deterministically from an action
log; the unified brass help book with unlock pages; the chit with NEXT SHIFT / LEAVE POST; aboard,
picking a station drops you straight into it; a declarative motion layer for the room painting
above. Portrait 180x320 logical px. Tim liked Logjam: "not too easy early, gets hard enough",
chains feel satisfying though not on purpose; he asked for a hold-to-pass button.

Give your own independent take (500-800 words), concrete and opinionated:
1. The fiction mapping of Logjam (rising rows, sliding, full rows clearing, key logs, kegs, snags)
   onto loading and unloading a hold. What is a row, what clears it, what rises, what are keys.
   Should loading and unloading be different shifts, phases, or the same puzzle reworded?
2. The manifest: how many crates per hull, how puzzle results become crates moved, how fast
   robots go vs a hand, what happens to the timetable and berths when she leaves early.
   How the SHIP view's stores tie in.
3. One shift: what ends it, partial credit, spare, the clock.
4. Grade curve sketch 1..40.
5. Biggest risk.
