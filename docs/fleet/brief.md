# Fleet management UX: brief

Tim, 19 Dec 2026: "I think it's time to be able to buy a second ship. I want
to be able to run mining expeditions." Then: "It seems to me that fleet
management is going to require a lot of work, let's make sure we think
through the UX."

This brief is for an independent design take. Read the code and docs it
points to; don't trust this summary where the code says otherwise.

## The game, briefly

Spacehands is a mobile (iPhone first, portrait 180x320 pixel art, Godot)
space puzzle MMO with idling, in the spirit of Puzzle Pirates. You are a
star hand with a face and a location. You work shifts (puzzles) at duty
stations on ships, robot crews keep every ship moving slowly, hands make
them fast. You save up and buy your own ship, then you captain her: set
her course, buy cargo, sell it, fund her purse. When you've been away from
her an hour (configurable), her robot captain takes over and runs an idle
route that earns about the same per day whatever kind of ship it is.
"The gameplay is the captaining" (Tim); idle maths matters but second.

Must stay MMO-shaped: ships are world entities with owners, purses and
timetables; nothing single-player-elegant that breaks with many players.
Tim prefers few screens, phone width, little flavour text, one modal style.

## What's built (read these)

- docs/ownership/README.md: owning and captaining one ship.
- docs/mining/README.md ("Fields are places"): the Cob ore tender sails
  to a field (The Scree, The Shingle), robots cut ore for up to 12 h, she
  lies full waiting for orders, then sails to any port to sell. Idle Cob
  mines on her own. Hand-worked Mining (Hew puzzle) speeds it.
- game/autoload/game_service.gd, section "your ship": `my_ship()` assumes
  ONE ship per hand (`can_buy` refuses a second); every captaining call
  (command, cast_off, fund_purse, take_purse, trade, idle, missions) acts
  on `my_ship()`.
- game/screens/port.gd: the Docks has a WORK lever, a "MY SHIP" strip
  (name · status, tap = board her by teleport), CHART, MISSIONS, berths.
  Freight Exchange has the "Dray for sale" / your ship's purse strip.
- game/screens/aboard.gd + game/ui/nav_board.gd (NAV: route plate,
  CHANGE COURSE, HOLD IN PORT / IDLE MODE), game/ui/ship_papers.gd (SHIP:
  papers, purse, REGISTER, TRADE AND SUPPLIES), crew_board.gd (DECK).
  Aboard "afar" = the same screen for your ship when you can't board her.
- game/ui/sheets/: buy_sheet (yard: Dray or Cob, 7,500 CR each, Brassmoor
  only), bought_sheet, purse_sheet, idle_sheet, course_sheet, trade_sheet,
  chart_sheet (has a `focus` ship), missions_sheet.
- The dispatch slip ("WHILE YOU WERE AWAY") reports your ship's crossings.

## The questions

1. Where does the fleet live? How do you see all your ships at a glance,
   from a port, from aboard one of them, and from a puzzle?
2. Which ship are you commanding at any moment, and how do you switch?
   Can you command ship B while aboard ship A (or while working a shift on
   someone else's ship)? Does commanding from afar cost anything?
3. What does a ship need from you, and how does the game tell you? (A Cob
   lying full at a field; a ship broke in port; a ship arrived and holding;
   idle taking over.) Phone notifications later; in-game first.
4. A mining expedition, end to end, with a Dray you captain and a Cob
   working a field: what are the taps? What standing orders, if any, does
   a Cob need so an expedition doesn't need babysitting (e.g. mine, then
   sell at best, then return)? How does this differ from idle mode?
5. Money: one purse per ship (today) or a fleet treasury? Moving money
   between ships? The register/P&L per ship and for the fleet?
6. Buying more: where, how many, does the price rise, what stops one
   player flooding a world? How does naming/telling ships apart work
   (names, hull, colour)?
7. The dispatch and the chart with several ships.
8. Scale: design for 2 ships now, but what breaks at 5 and at 20? What
   should we deliberately not build yet?
9. Multiplayer later: friends crewing your ships, fleets of several
   players, hired captains. Don't build, but don't block.

Answer with concrete screens (what's on them at 180x320, in words or
ASCII), the taps for the main flows, what you'd cut, and the decisions
Tim must make. Be opinionated; where you'd differ from the obvious
answer, say why.
