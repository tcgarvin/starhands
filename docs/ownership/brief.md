# Brief: ship ownership

Spacehands (this repo) is a cozy mobile 16-bit pixel MMO with idling, in the spirit of Puzzle Pirates.
Today you are a star hand working shifts on robot-crewed NPC ships. Tim's ask (15 Dec 2026): design
**all of the changes needed to introduce ship ownership**. Design only; nothing gets built yet.

Read: `docs/economy/README.md`, `docs/robot-crews-speed.md`, `docs/mining/README.md`, `docs/ships.md`,
`game/core/world.gd`, `game/core/economy.gd`, `game/core/ship_info.gd`, `game/core/ship_stats.gd`,
`game/autoload/game_service.gd`, `game/ui/nav_board.gd`, `game/ui/ship_papers.gd`, `game/ui/crew_board.gd`,
`game/ui/sheets/fleet_sheet.gd`.

## Settled (Tim); don't reopen
- The first milestone is earning a first tug (7,500 CR ticket at the Exchange today).
- Taking breaks must never leave you hopelessly behind. Owned ships run standing orders while you're away.
- An owner sets the pay of hands aboard; NPC owners pay flat. The contract fee goes to the owner.
- Trading waits for owned ships, and comes with an Exchange opportunities panel and shortage tags on the chart.
- A hand's teleport to a ship to work her is paid by her owner, like a call collect.
- CHANGE COURSE and HOLD IN PORT are for the owner (or the captain, usually a robot) only. No votes, no mutinies.
- Multiplayer isn't urgent, but everything must be shaped for it: ships are world entities, all via the game service.
- No fake players. Nothing mocked on the SHIP tab. No flags, no damage for now. Ships are crewed by robots; hands speed them up.

## Measured today (headless sims on a copy of the game, 30 days, robots only)
- All ten freighters together earn about 950 CR a day in contract fees. Drays earn 22 to 47 a day each, Coursers 65 to 263.
  Holds leave about 5 to 20% full; mail and stores pad the rest, unpaid.
- Adding a player Dray to a lane earns her 17 to 64 CR a day in fees. Adding 20 doesn't raise the total: it stays near 950.
  Freight is bounded by what ports consume, so owners split a fixed pool.
- At port prices a Dray would burn about 35 to 65 CR of fuel and 30 to 50 CR of parts a day, so she'd roughly break even or lose money.
- A grade 1 shift that clears pays 39 base plus up to 26 rested (65 CR). It brings a ship in about 230 seconds sooner whatever
  the length of the leg. In extra freight that is worth well under 1 CR to her owner.
- Trading full 30-crate loads at today's prices makes 16 to 186 CR a load, and the margin closes as loads arrive.

## Questions
1. What is the first ship, how do you get her, and what does the moment of buying look like?
2. What does an owned ship earn while you're away, from whom, and what does she cost? How does it hold with 10,000 owners?
3. Who really funds hands' pay on a player's ship, given the numbers above? What exactly does the owner set?
4. How do Change Course and Hold in Port work against a closed-form timetable, freight already loaded, and hands aboard?
5. How does trading fit (manual, standing, hold space), with the opportunities panel and shortage tags?
6. Which screens change? Prefer reusing NAV, SHIP and DECK.
7. What state belongs to the world, to a ship, to a hand? Where does today's single-player code assume one hand?
   What stops griefing, collusion and alt accounts?
8. What do you show in single player, when nobody else can come aboard?
9. Build order: the smallest first slice, then the rest. What do you leave out?

Write a concise take, under 1,100 words, concrete numbers where you can, and end with the two or three decisions only Tim can make.
