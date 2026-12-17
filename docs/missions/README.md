# Missions (17 Dec 2026)

Tim, 17 Dec: missions taken off a board, starting with courier missions
(freight later). A courier mission is money the game injects. It doesn't
pay much: strictly less than a profitable trader makes, so there's a reason
to learn the trade, but a captain who'd rather not trade still earns.

## The board

- Every port has a mission board, at the Docks (MISSIONS, next to CHART).
- Each port posts one mission every 4 galaxy hours, and each stays up for a
  day or until someone takes it, so a board shows about six.
- A posting depends only on the port and the hour (`Missions.posted`), so
  every player sees the same board. Taken missions are kept in `gone`, as a
  shard server would keep them. That makes it MMO-shaped now: two players
  can't both take one.
- Numbers live in `game/data/missions.json`.

## Courier missions

- A sealed packet for another port, one to three lanes away (nearer ones
  come up more often).
- Only your own ship carries one, and only one at a time. It takes no room
  in her hold. You take it with her lying at that port under your orders.
- She has to dock there (passing through on a longer course doesn't count)
  within 1.5 times what robots alone would take, plus 2 hours. If she's
  late the packet goes back and nothing's paid.
- **Pay**: a fee (3.5 CR per map unit, at least 15; about 25 to 100 CR). If
  she sailed light (no cargo of her own aboard at any port on the way), the
  sender also pays her fuel and parts there, the shortest way, and parts
  only for the hours she really flew. So the fee is all she ever earns on
  it, whether robots fly her or you work her hard.
- A trader who takes a packet along gets the fee alone, since her cargo paid
  for her crossing.
- The pay goes into her purse, and shows in her REGISTER as "Packet
  delivered" and in her P/L under OTHER INCOME, Missions.
- SET COURSE shows her packet and marks its port.

## Why it pays less than trading

Ship upkeep is mostly parts by the hour, so a fixed price for a packet can't
work: high enough to cover a slow robot crossing, it beats trading as soon as
a player works the ship and saves those parts. Paying her actual fuel and
parts plus a fee means a courier nets the fee at any speed, and a trader
nets the trade margin at the same speed. The fee is set well under the
margin.

`tools/captain_sim.gd` (30 days, one ship, a fresh world):

| | robots alone | worked 10x |
|---|---|---|
| Trading only | 501 CR/day | 9,168 CR/day |
| Packets only (`courier=1`) | 167 (a third) | 1,430 (a sixth) |
| Trading, plus a packet when one goes her way (`courier=2`) | 662 | 9,677 |

No packet was late.

## Open questions

- **A crowded world.** The trading figures above are for a lone ship.
  trade-math.md has idle trading in a world that grows 3% a day at about
  130 CR a day, which is under a robot courier's 167. If that matters, the
  fee could follow the trading margin on the packet's route (for example, a
  third of what the best load there clears today), which would keep the
  rule however many traders there are.
- Hands without a ship can't carry packets. Teleporting makes delivery
  trivial for a hand, so a packet has to ride in a ship.
- Freight missions (cargo in her hold, paid on delivery) come next.
