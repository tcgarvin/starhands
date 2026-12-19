# Fleet management — design take

**I'd build a fleet of two, with one new screen and one new kind of order.** The new screen is a list of ships. The new order is a mining expedition with a destination for the ore. Everything else happens on the ship screens you already have.

The experience I'd aim for is this:

> I'm aboard my Dray, carrying freight to Brassmoor. I check on my Cob. She's six hours into a cut at The Shingle, and she's going to take the ore to Stitch. I decide that's still a good idea. I go back to working the engine on my Dray.

That should take three taps, cost nothing, and leave my hand exactly where he was.

The important design decision is that **where I am, which ship I'm looking at, and who is captaining that ship are three independent things.**

## 1. Where the fleet lives

Replace MY SHIP on the Docks with **FLEET**. Keep WORK the biggest thing there.

```text
┌──────────────────────────┐
│ BRASSMOOR       8,425 CR │
│                          │
│       [port scene]       │
│                          │
├──────────────────────────┤
│          WORK            │
├──────────────────────────┤
│ FLEET  2    1 needs you ›│
├────────────┬─────────────┤
│   CHART    │  MISSIONS   │
├────────────┴─────────────┤
│ BERTHS & ARRIVALS        │
│                          │
│                          │
└──────────────────────────┘
```

On every aboard screen, make the ship's name in the status strip a fleet control, with a little down arrow and an attention lamp. This works aboard someone else's ship too. Keep NAV, SHIP and DECK intact. Fleet doesn't need a fourth tab.

From other port venues, put FLEET in the existing menu.

### The fleet sheet

Use the existing `Sheet` style, with a scrolling board of large, tappable rows. No new full-screen location, painted office or management dashboard.

```text
┌──────────────────────────┐
│ YOUR FLEET             × │
├──────────────────────────┤
│ You aboard Kestrel       │
│ Your pocket     8,425 CR │
├──────────────────────────┤
│ ▰ KESTREL          DRAY  │
│   → Brassmoor       38m  │
│   Your orders   1,840 CR │
│   8/10 freight    ABOARD │
├──────────────────────────┤
│ ◈ MAGPIE            COB  │
│   The Shingle    6h 12m  │
│   Mining 5/10     920 CR │
│   Then sell at Stitch    │
├──────────────────────────┤
│                          │
│                          │
│                          │
├──────────────────────────┤
│         CHART            │
│         DONE             │
└──────────────────────────┘
```

Illustrative numbers throughout. At 180×320, I'd budget approximately 18 pixels for the title, 25 for the hand, 52–58 per ship, and 38 for the footer. That gets four ships reasonably comfortably before scrolling, depending on safe insets.

Each row answers four questions:

- Which ship?
- Where is she, and when will something happen?
- What is she doing, and what will she do next?
- How much money has she got?

Use the actual Dray and Cob silhouettes. Give each ship a small identifying paint stripe. ABOARD is a location marker, never the selection highlight.

**One ship:** retain the useful name and status on the Docks strip. Tap straight through to her controls, skipping the list. The label can remain MY SHIP until the second purchase.

**No ships:** leave the Docks alone. Discovery and saving for the first ship belong at the Exchange.

### From a puzzle

I'd be quite strict here. An active shift is a commitment.

- A small fleet lamp in the shift header shows that something needs attention.
- Tapping it opens the fleet sheet **read-only**, with a clear `SHIFT IN PROGRESS` header. The shift clock continues.
- The report chit offers FLEET when there's something to deal with. From there, full controls are available before taking another shift.

No interrupting a good Hew shift with a modal telling you your other ship arrived. No free puzzle pause by opening the fleet. No way to accidentally surrender your berth by looking at another ship.

## 2. Looking, commanding and boarding

Today, `_my_ship()` in [port.gd](game/screens/port.gd) tries to board immediately, even if that means spending money on a teleport. The afar view is the fallback when boarding fails.

**I'd reverse that default.** Tapping a ship opens her NAV wherever you are. Boarding is an explicit action.

The existing [aboard.gd](game/screens/aboard.gd) afar view already does much of what we need.

```text
┌──────────────────────────┐
│ MAGPIE ▾           AFAR  │
│ You aboard Kestrel       │
│                          │
│      [Cob at field]      │
├────────┬────────┬────────┤
│  NAV   │  SHIP  │  DECK  │
├────────┴────────┴────────┤
│ THE SHINGLE              │
│ Mining     ▰▰▰▰▰□□□□□    │
│ 5 crates        6h 12m   │
├──────────────────────────┤
│ ORDERS                   │
│ Fill her hold            │
│ Sell at Stitch           │
│ Then hold there          │
│                          │
│      CHANGE ORDERS       │
│        IDLE MODE         │
├──────────────────────────┤
│     GO ABOARD · 5 CR     │
│     BACK TO KESTREL      │
└──────────────────────────┘
```

The second line and bottom action are important. They remind you that your hand hasn't moved.

| Action | From afar |
|---|---|
| Inspect NAV, SHIP, DECK and log | Free |
| Set course, hold, take command, configure idle | Free |
| Trade at the ship's dock | Free |
| Add or take money | Free |
| Work a station | Must board |
| Go aboard | Existing boarding rules and fare |
| Accept a port mission | Your hand and the chosen ship must be there |

Keep the existing 5 CR teleport, free boarding at the same dock, and existing purse-first payment with pocket fallback. Show the actual fare before committing. If boarding would abandon a paid berth, explain the consequence before moving the hand.

Remote DECK lets you see who's working. Tapping a station offers to board if appropriate.

I'd allow captaining your ships while signed on with someone else, between shifts. You can earn your living on a friend's ship and still manage your business.

### Switching ships

`Kestrel ▾ → Magpie` changes the ship on view. `BACK TO KESTREL` returns to the physical ship and previous tab. `GO ABOARD` changes your location.

Switching never:

- Takes command from a robot.
- Resets the other ship's idle timer.
- Moves money.
- Signs you on or off.
- Changes the target of an already open order sheet.

There should be no persistent concept of *the active ship* in the economy. Every order names its recipient.

## 3. What needs my attention?

I'd make the fleet a very small inbox, with no separate notifications screen.

```text
┌──────────────────────────┐
│ YOUR FLEET     2 waiting │
├──────────────────────────┤
│ ! MAGPIE            COB  │
│   The Scree      10/10   │
│   Hold full       920 CR │
│   Choose a market      › │
├──────────────────────────┤
│ ! KESTREL          DRAY  │
│   Brassmoor        12 CR │
│   Too little to sail     │
│   Add funds            › │
└──────────────────────────┘
```

The final line is a useful verb. Tap the row to open the appropriate existing screen.

| Situation | Treatment | Tap opens |
|---|---|---|
| Full at field, no onward order | Gold lamp, persistent | Course picker with ore sale estimates |
| Cannot afford to sail | Red lamp, persistent | Purse with ADD prominent |
| Insufficient supplies for an order | Red lamp, persistent | Trade and supplies |
| Arrived under manual orders | Gold lamp, once | NAV |
| Expedition sold and finished | Gold lamp, once | NAV with result |
| Mission approaching deadline | Red lamp | Ship's packet and course |
| Robot captain took over | Quiet event | Idle sheet |
| Robot waiting for a profitable lane | Ordinary status | Idle sheet |
| Mining, loading, underway | Ordinary status | NAV |

Distinguish **needs action** from **something happened**. Reading an arrival clears its lamp. Reading that a Cob is stranded doesn't fix her. Deliberately selecting HOLD acknowledges that you've chosen to leave her there.

Count ships needing attention, not events. A ship with three problems contributes one to the badge.

An especially important distinction in this codebase is that a ship waiting because no trade pays is different from a ship that cannot afford upkeep. The idle logic already knows the difference.

I'd show one short, non-blocking line when something happens during ordinary play:

```text
Magpie full at The Scree.
```

No queue of toasts on returning after a weekend. That's the dispatch's job.

### Fix the field state first

There's a discrepancy between the mining documentation and [nav_board.gd](game/ui/nav_board.gd). The current owner's NAV drawing handles a held `port` state as “Stay in port”, even though [Game.command()](game/autoload/game_service.gd) separately exposes `field`, `mining` and `ore`.

Make both NAV and the fleet rows use the same interpretation of ship state. A Cob cutting ore, a Cob full awaiting orders, and a Cob loading freight are three very different things.

## 4. The expedition

This is where I'd spend most of the design effort.

The current game has two useful extremes:

- Captain the Cob yourself, send her to a field, and come back to choose where to sell.
- Hand her to the robot captain, who chooses fields, markets and even whether to trade instead.

The missing middle is **give her one complete job**.

### The order I'd add

When a Cob selects a field in SET COURSE, extend the existing course sheet with a choice for what happens when she's full.

```text
┌──────────────────────────┐
│ MAGPIE · SET COURSE    × │
├──────────────────────────┤
│ THE SHINGLE              │
│ Outward           48m    │
│ Room for       10 crates │
│ Mining            12h    │
├──────────────────────────┤
│ WHEN FULL                │
│ ○ Wait for my orders     │
│ ● Sell at a port         │
├──────────────────────────┤
│ ✓ Stitch        +382 CR  │
│   Undertow      +316 CR  │
│   Cinder Cut    +208 CR  │
├──────────────────────────┤
│ Then hold at Stitch      │
│ Est. finish       13h 25m│
│ Idle waits until done    │
├──────────────────────────┤
│    SEND MAGPIE           │
└──────────────────────────┘
```

The port list scrolls. Show estimated expedition proceeds after outward travel, cutter wear and onward travel, with a detail line for the selected market. Use today's prices and make it clear they're estimates.

**My recommendation is a named market, chosen by the player.** Preselect the most attractive affordable one and let the player change it.

I wouldn't ship `SELL AT BEST` initially. Choosing whether a longer trip is worthwhile is good captaining. The current `Economy.digs()` also ranks markets by profit per hour on a repeating mining circuit. That's a different question from where to sell this particular hold from here.

One useful tap to accept the recommendation is plenty.

### The actual taps

Assume Kestrel is the Dray you already own.

**Buy the Cob**

1. At Brassmoor, Exchange → SHIPYARD → COB.
2. Name her Magpie → BUY 7,500 CR.
3. On the receipt, OPEN MAGPIE.
4. SHIP → REGISTER → ADD 1,000, for example.
5. TRADE AND SUPPLIES if the planned trip needs more stock.

The receipt should identify the new ship directly and offer OPEN and GO ABOARD. You shouldn't have to find her again.

**Send her mining**

1. NAV → SET COURSE.
2. Pick The Shingle.
3. Pick SELL AT A PORT → Stitch.
4. SEND MAGPIE.

The order summary stays on NAV. She sails, mines the free room in her hold, sails to Stitch, sells the ore and waits.

**Captain the Dray meanwhile**

1. FLEET → Kestrel.
2. SHIP → TRADE AND SUPPLIES → buy freight.
3. NAV → SET COURSE → Brassmoor → CAST OFF.
4. Work aboard as usual.

**Help the Cob**

1. Tap the fleet strip → Magpie.
2. GO ABOARD · 5 CR.
3. DECK → Mining → work Hew, or work Helm to improve the cut.
4. Check NAV for the revised finish time.

Finishing early should bring the return sailing forward automatically. The expedition is driven by the actual cut, never a twelve-hour alarm.

**Change your mind**

`Magpie → NAV → CHANGE ORDERS` lets you change the intended market, wait when full, or leave now with the whole crates already cut. Show the partial load before confirming early departure. Preserve the existing rule that a ship already at sea finishes her current crossing.

**When she sells**

```text
MAGPIE · STITCH
Sold 10 ore        612 CR
Trip costs         230 CR
Cleared           +382 CR

[ SAME TRIP AGAIN ]
[   SET COURSE    ]
```

I'd put SAME TRIP AGAIN on NAV as a shortcut to the previous field and market, with freshly calculated estimates and a final send button.

That is the repeat control I'd want. It gives a returning player a pleasant, worthwhile decision in two taps.

### The idle timer is the real problem

The ownership code defaults to one hour away. A fresh Cob takes twelve hours to fill. With the current rules, your robot captain can take over long before the expedition you've thoughtfully planned finishes.

I'd give an explicit expedition precedence over idle:

| Order | What the robots do | When idle may take over |
|---|---|---|
| Ordinary manual course | Sail and hold | Existing timer |
| Mine and wait | Fill and hold | Timer starts when full |
| Mine and sell at Stitch | Fill, sail, sell, hold | Timer starts after sale |
| Idle mode | Choose profitable work repeatedly | Already in charge |

Show `Idle in 1h after sale` on the expedition summary. Respect an idle setting of NEVER. START IDLE NOW explicitly cancels the expedition after confirmation.

This gives a player a full hour to respond to the result, even after an overnight cut. If they never return, the robot eventually gets to work.

Failed orders require a little more care. If the chosen market can't take all the ore, sell what it accepts, retain the remainder and report it. If she cannot make the return crossing, hold and request funds. Don't quietly discard cargo, borrow from another ship or substitute a completely different mission. Tell the player exactly what will happen when idle takes over.

For the first version I'd disallow combining an expedition with optional intermediate trading stops or an outstanding packet. The existing multi-stop `plan` is a reminder for the captain to continue after docking. An expedition needs actual automatic execution.

### Why no continuous mining circuit?

A standing `mine → sell → return → repeat` order is almost an alternate idle mode. Given two ships, I'd expect players to configure two highly tuned circuits and stop making decisions.

One complete job solves the overnight problem. Repeating autonomous work is already the robot captain's specialty. I'd see how often people use SAME TRIP AGAIN before inventing another system.

## 5. Money

**Keep one purse per ship. Keep the hand's pocket as the owner's treasury.**

The purse is one of the best existing teaching devices in Spacehands. A new ship has an understandable operating budget. You can see whether she's earning her keep, what cutters cost, and whether hiring a hand was worth it.

A shared purse would make it quite hard to understand why your profitable Dray stopped sailing after your Cob spent the money.

### Moving money

Initially, use the existing controls:

`Kestrel → REGISTER → TAKE 1,000 → FLEET → Magpie → REGISTER → ADD 1,000`

That's a little laborious. I'd accept it for two ships. It gives the pocket a clear purpose, and transfers should be less frequent than courses.

Two improvements I'd make immediately:

- Put the name on every money sheet. `MAGPIE · PURSE`, never just `HER PURSE`.
- Warn before TAKE ALL leaves an active ship without operating money. Show the remaining balance and the estimated requirement.

If moving money becomes common, add a destination to TAKE, with `My pocket` selected by default and the other ships below. Implement the move as a single transaction with matching entries in both registers.

### Profit and loss

Keep the existing statement on each ship, including its reset when the robot captain takes over. Give the expedition its own small result in the ship's log.

On the fleet sheet, show each purse and optionally their sum in the footer. Label it `Ship purses`, separate from spendable pocket money.

I'd defer fleet P&L until there's a common reporting period. Today's ship statements start at different times, reset independently and account for cargo at cost. Adding two of those together is misleading.

When needed, the fleet statement should have a shared period, such as the last seven game days, with one line per ship. Funding, withdrawals and inter-ship transfers are internal money movements. Purchasing a ship is an investment. Neither belongs in operating profit.

## 6. Buying the second ship

### Keep the yard open

Today the Exchange's ship strip becomes a purse strip after purchase. That's exactly where I'd expect to go to buy another ship.

At Brassmoor, keep a permanent yard entry.

```text
┌──────────────────────────┐
│ SHIPYARD          1 of 2 │
│ Dray or Cob     7,500 CR │
├──────────────────────────┤
│ FREIGHT EXCHANGE         │
│ ...                      │
```

At other ports, it can say `Shipyard at Brassmoor` and show savings progress. At the cap, show `2 of 2 ships owned`. Let the player inspect the hulls even if they cannot buy.

Keep the same buying sheet. Add one line after the price:

```text
You'll have 425 CR left.
She starts with no purse.
```

This matters. The two crates each of fuel and parts supplied by the yard don't make a new ship a viable ongoing business.

### Price and limit

My initial rules:

- Two ships per hand.
- Either combination of Dray and Cob.
- 7,500 CR per hull, including the second.
- No increasing purchase price.
- No fleet maintenance fee.

The second ship is already a substantial savings goal plus working capital. An increasing price delays wealthier players without bounding their eventual impact on the world.

A hard cap is an honest experimental limit. Enforce it in the authoritative purchase operation. Before lifting it, simulate a world with many owners running two Cobs each, particularly around The Shingle and Stitch. Check ore saturation, idle returns, competition for work, and the number of untended world entities. The existing mining simulations provide a useful starting point.

Two ships per hand doesn't solve alternate accounts. That's a later account and world policy problem.

### Names and identity

Keep the current 16-character naming limit. For two ships, I'd keep today's case-insensitive world uniqueness check.

Give each ship:

- Her existing hull artwork.
- A small paint stripe, assigned a distinct colour on purchase.
- Her name everywhere an action can spend money or issue orders.
- A durable internal ID, independent of owner, hull and name.

At MMO scale, allow duplicate display names between owners and use a registry number or owner's name to disambiguate. Reserve unique names within a player's fleet.

Don't require a paint editor to buy a ship. Don't make colour the only way to distinguish two Drays.

## 7. Dispatch and chart

### Dispatch

Keep one WHILE YOU WERE AWAY slip. Give it a compact fleet section.

```text
┌──────────────────────────┐
│ WHILE YOU WERE AWAY      │
│ Away 14h 23m             │
├──────────────────────────┤
│ MAGPIE             +382  │
│ 10 ore sold at Stitch    │
│ Waiting for orders       │
│                          │
│ KESTREL            +146  │
│ 3 crossings · Idle       │
│ Bound for Brassmoor      │
├──────────────────────────┤
│       VIEW FLEET         │
│          DONE            │
└──────────────────────────┘
```

Attention first, earnings second. Tap a ship to open her.

The current `_ship_news()` returns nothing when there were no crossings. A Cob can do twelve hours of valuable work without completing one. Include significant changes such as filling the hold, becoming stranded or handing over to idle, even with zero crossings.

Keep a per-ship, per-hand last-seen record. The current single `seen_books` snapshot won't work. Opening the dispatch acknowledges news, while unresolved needs remain on the fleet.

Also, the current dispatch derives net from sold less spent. Use a consistent accounting basis for any displayed profit figure, or label it as cash flow.

### Chart

The chart already has a `focus` ship. Extend that.

- From Docks, centre on YOU.
- From a ship's route plate, centre on that ship.
- From FLEET → CHART, frame your ships together.
- Draw owned ships even when docked. Use the same hull glyph and paint stripe as the fleet.
- Draw only the focused ship's route in gold. Other ships can be inspected without drawing everyone's timetables.
- When several ships occupy one port, show a stack count. Tap to select.

```text
│ FOCUS   ◈ MAGPIE ▾       │
│                          │
│       [world chart]      │
│                          │
│ THE SHINGLE              │
│ Magpie · 5/10 ore        │
│      OPEN MAGPIE         │
```

The significant change is that the chart's course action must name the ship. `SEND MAGPIE HERE` is unambiguous. When browsing a chart without a command target, choose a ship before plotting a course.

At present [port_sheet.gd](game/ui/sheets/port_sheet.gd) obtains course eligibility from `Game.command()` independently of the chart's focus. With two ships that becomes a particularly nasty wrong-ship bug.

## 8. What breaks at five and twenty?

| | Two ships | Five ships | Twenty ships |
|---|---|---|---|
| Finding one | Visible rows | Scroll, stable order | Search, filters, favourites |
| Attention | Lamp and count | Needs-you section | Dedicated work queue |
| Money | Pocket transfers | Direct transfers | Funding rules, common-period accounts |
| Dispatch | One entry each | Summarise quiet ships | Exceptions and totals |
| Chart | Both visible | Cluster at ports | Filter and cluster |
| Captaining | Individual orders | Repeat last job | Delegated captains |

At five, I'd still use the same sheet. Let the player pin a ship. Group attention above the rest when the sheet opens, but don't reorder rows underneath a moving thumb.

At twenty, the big problem isn't fitting the rows. It's that personally deciding when twenty ships leave port becomes clerical work. That's when hired captains and delegation become actual gameplay.

**I would deliberately leave out of the two-ship release:**

- A fleet headquarters or fifth port venue.
- A separate expedition screen.
- A fleet treasury.
- A programmable route editor.
- Multi-select and bulk orders.
- A shared cargo inventory.
- Automatic purse balancing.
- Hull upgrades, fleet bonuses and fleet levels.
- Push notifications.
- Friends' permissions and hired captains.

The two-ship release should establish whether switching between two real businesses is fun.

## 9. What the code needs to preserve

This is a more substantial change than removing the purchase restriction. The underlying world and economy are encouragingly close to supporting it. Most of the troublesome assumptions live at the boundary between the hand and the ship.

I'd tackle these before polishing the list.

| Current assumption | Change |
|---|---|
| `my_ship()` returns the first owned ship | Enumerate owned IDs and pass an explicit ID to every ship operation |
| `buy_ship()` creates `"own1"` | Allocate durable, unique IDs and preserve existing saves |
| `owned_ships()` wraps one record in an array | Build genuine summaries for all ships from one settled world snapshot |
| `_with_her()` touches `my_ship()` | Record presence for the physical ship and orders for the addressed ship |
| `board_mine()` guesses its target | Board an explicit ship, validating the berth before leaving the current one |
| Bought sheet looks up `my_ship()` | Use the ID returned by the purchase |
| Course, trade, purse and idle sheets infer the ship | Bind the ID when opening the sheet |
| `seen_books` describes one ship | Store snapshots keyed by ship |
| Missions use the implicit ship | Choose an eligible ship at the mission's port |
| `orders` and `plan` describe today's manual/idle model | Add a persisted expedition and its current stage |

The [game service](game/autoload/game_service.gd) already has useful ID-based methods such as `is_mine(ship)`, `books(ship)`, `register(ship)` and `statement(ship)`. Follow that pattern through the rest.

For missions, automatically choose the only eligible ship when there's one. With two at the dock, add a simple `CARRY ON · KESTREL ▾` selector above TAKE IT. Preserve one packet per ship.

### Multiplayer later

Separate three concepts now:

- **Ownership** determines who owns the asset and its proceeds.
- **Authority** determines who can issue a particular order.
- **Presence** determines who can work a physical station.

Initially the owner has full authority. Later a friend might have course and trade authority without TAKE, a hired captain might have a spending allowance, and a company could provide a second fleet list.

The server must validate authority, ship state and money when an action is committed. A market sheet opened before another captain sailed the ship should fail cleanly and refresh. A stale selection should never fall back to another owned ship.

Expeditions also belong to the world's timetable. Their completion must happen with the game closed, including when other hands accelerate the cut. Replaying time must produce one sale, one set of costs and one outcome. The client's screen is just a view of that work.

## 10. How I'd build it

**First, two ships with today's capabilities.** Make every operation target an ID, migrate the save, keep the yard accessible, add the fleet sheet, and make afar normal. Test two independent purses, simultaneous voyages, boarding, missions, dispatch, and idle takeover while physically aboard the other ship.

**Second, make the Cob legible.** Correct the field state on NAV, add attention lamps and accurate mining progress, and make fleet and dispatch summaries useful for stationary ships.

**Third, one-shot expeditions.** Introduce fill-and-sell orders, their precedence over idle, offline execution, the result slip and SAME TRIP AGAIN.

I'd regard all three as the first proper fleet release. The first alone would be an excellent development milestone.

## Decisions for Tim

These are the decisions I think genuinely change the character of the game.

| Decision | My vote |
|---|---|
| Is commanding from afar free? | **Yes.** Physical work still requires travel. |
| Does tapping an owned ship teleport you? | **No.** Always make boarding deliberate. |
| How many ships can I own initially? | **Two**, any combination, same hull prices. |
| Can I finish an expedition unattended? | **Yes.** Choose the market when setting out. |
| Can an expedition repeat forever? | **No.** Offer repeat on completion. Leave autonomous repetition to idle. |
| Can idle interrupt my expedition? | **No.** Start the away timer on completion. |
| Can I issue orders in the middle of a puzzle? | **No.** Inspect during the shift, command between shifts. |
| Who owns the working capital? | **Each ship.** The hand moves money between them. |

Of these, I'd settle the expedition and idle interaction first. It's the one that determines whether owning a Cob alongside your Dray actually delivers what you want.

I'd like to send Magpie out before bed, come back to find that she's done exactly what I asked, see what I earned, and decide whether to send her again. That feels like captaining a fleet.