# Your first ship

**Buying a ship should change what you do, as much as what you earn.** You still work shifts, including aboard other people's ships. Now there's also a little business out there in the dark, making its rounds without you.

## 1. Taking the keys

The 7,500 CR tug is a **Foundry Dray**, the existing light freighter. Thirty crates of carrying capacity (60 moves per turnaround), four stations, Cargo pay ×1.20. Give the yard model a three-hour trunk crossing and a fifteen-minute turnaround.

The Exchange ticket becomes a purchase sheet. See her hull, name her, choose a neighbouring port for her first run, preview the standing orders and sign the papers. Home is where you bought her.

Your name goes on the brass plate. Her robot captain acknowledges the order. She's outside at the docks, loading her first manifest. **GO ABOARD** or **LET HER SAIL**.

No working capital required. The savings goal becomes a permanent ownership milestone.

## 2. What pays the bills

Freight alone cannot support ownership. At today's demand, 10,000 owners would share less than a tenth of a credit each per day, even if the NPCs retired.

Make the mail already padding the manifest a **public service contract**. Every commissioned first ship gets one.

| Robot Dray, per day | CR |
|---|---:|
| Postal service allowance | 150 |
| Fuel and parts | −65 to −115 |
| Supplied freight fees | +0 to 64 |
| Typical target net | **75–100** |

The postal service buys scheduled coverage. Accrue by time in service, settle on completed crossings, never multiply by speed. Guarantee operating costs plus 40 CR/day if prices spike. Holding suspends both allowance and running costs. No debt, repossession or offline earnings cap.

That's an explicit currency faucet, roughly one or two cleared shifts a day. At 10,000 ships, budget for 1.5 million gross CR/day before guarantees. Track issuance, expenditure and balances. One subsidised hull per account. No second hull initially.

Scale warehouse production, consumption, targets, capacity and mining supply together against commissioned traffic in published weekly steps. Simulate concentrated traffic too. Provide non-resalable emergency stores outside warehouse stock. Freight and trade remain competitive even when everyone has mail.

## 3. Hiring hands

A 65 CR shift buys less than 1 CR of extra freight. Asking an owner to fund ordinary wages would make closing every berth the sensible choice.

The **public service pays standard shift earnings**, including rested and hull bonuses, directly to whoever works, including the owner. NPC terms stay flat.

Player owners set:

- A **0–10 CR supplement per cleared shift**.
- A **0–30 CR fare per crossing**, prorated by distance.
- A prepaid hiring budget and whether remote berths are open.

Charge the owner 2 CR per successful work teleport. Reserve fare and teleport funds at signing, supplements before opening a shift. Honour quoted terms. Stop advertising unfunded offers. No owner-paid supplement or fare to yourself.

Hire for an earlier delivery, a closing trade opportunity or the pleasure of running a generous ship.

## 4. Giving orders

Keep the two-port shuttle as the standing order.

**CHANGE COURSE** chooses a neighbour of the next arrival port. **HOLD IN PORT** finishes the committed voyage, unloads and waits indefinitely. Both show exactly where and when they take effect. Orders can be revised until then.

Commit at the start of turnaround, when `Economy._assign` reserves freight. Even docked, a committed sailing goes ahead. This protects signed hands, Hoist work and cargo. On arrival settle freight and berths first, then apply orders before assigning anything new.

Start a new timetable segment with the actual arrival time, continuing voyage number, explicit endpoints and new leg length. Preserve old segments for receipts and sightings. Held ships have no next departure, reservations or advertised work. RESUME starts a fresh turnaround. Retain today's closed-form robot timetable and worked-leg solver within segments.

## 5. Trading

Default to supplied freight. The destination pays the owner on delivery.

Owners may reserve **0–30 crates** for commerce before assignment. Private cargo gets that space, supplied freight gets the remainder, mail fills gaps. Unsold goods stay aboard and count against capacity.

Buy and sell manually while held, or give the captain a standing instruction such as *Buy up to 12 fuel at Kettle for ≤12 each. Sell at Brassmoor for ≥16. Spend at most 150.* Use a separate funded purse. No borrowing. Execute against actual stock, walking the price curve, with partial fills and receipts.

Exchange **OPPORTUNITIES** ranks reachable runs by estimated load profit, showing both quotes, quantity, crossing time and next departure. Chart tags show actual shortages. Show inbound shipments too. Today's 16–186 CR margins are estimates that rivals can close.

## 6. Where it lives

- **NAV** shows current commitment, pending orders, timetable and live owner/captain controls.
- **SHIP** adds private cargo, accounts, hiring terms and standing trade orders to the real papers.
- **DECK** stays the working ship. Tap a specific seat to relieve its robot.
- **Fleet** replaces the mock list with remote access to these views. Viewing never moves your hand.
- **Dispatch** reports crossings, receipts, costs, net earnings and unsold cargo since last seen.

Solo shows you and actual robots. Hide recruitment controls until other hands exist. Your shifts still bring her in sooner.

## 7. Authority and build order

World owns the ship registry, markets, contracts, clock and journal. Ships own orders, timetable segments, manifests, purses, seats and work events. Hands own wallets, location, skills, fatigue and open shifts.

Replace `World.SHIPS` as the live registry, global `World.fleet` binding, singleton profile and wallet, one berth per ship/voyage, first-matching seat lookup and settlement driven by the local hand. Route reads and commands through `GameService`.

Use authority time, exclusive seat leases, replayed shifts, atomic purchases and unique settlement IDs. Limit repeat joins, enforce spending caps, prohibit direct transfers and audit reciprocal hiring. Never import local wealth into multiplayer.

1. Buy one Dray, run one lane, settle real freight, mail and costs, return after a month. Replace the seven-day economy skip with checkpointed settlement.
2. Add orders, then trading and its discovery screens.
3. Add shared hiring. Load-test 10,000 owners with indexed departure events, duplicate requests and crowded lanes.

Leave out fleets, resale, owned miners, upgrades, flags and damage.

## Tim's calls

1. Is a guaranteed postal allowance worth introducing to make ownership dependable?
2. Should owners set supplements over publicly funded wages, or control the whole wage from a subsidised payroll?
3. Is one commissioned ship per account enough for the first release?