# Fleet management: design for review

Tim, 19 Dec 2026: a second ship, to run mining expeditions; "let's make sure
we think through the UX". Claude and Codex answered docs/fleet/brief.md
independently (claude-take.md, codex-take.md) and agreed on most of it.
This is the merged proposal; Codex reviewed it and its five fixes are in
(codex-review.md). Nothing is built yet.

## The idea

**You captain one ship at a time; the rest are on orders.** The ship
you're aboard is the one you play. Every other ship is working an order
you gave her (a course, an expedition) or her robot captain's idle run,
and she only asks for you when she's stuck. The fleet is a list you glance
at, not a screen you live in.

Three things stay separate: **where your hand is** (a port, aboard a
ship), **which ship you're looking at**, and **who's captaining her**.
Looking at a ship never moves you, never takes her from her robot, and
never changes what any other ship is doing.

## 1. Where the fleet lives

- **Docks**: MY SHIP becomes `FLEET · 2 · 1 needs you ›` once you own two.
  With one ship it stays as today.
- **Aboard any ship** (yours or someone else's): her name in the status
  strip gets a `▾` and the attention lamp; tap it for the fleet. NAV ·
  SHIP · DECK stay as they are, no fourth tab.
- **Elsewhere ashore**: FLEET in the gear menu.
- **In a puzzle**: no interruptions. The end-of-shift chit adds one line,
  `MAGPIE is full at The Scree ›`, when a ship needs you. *(Codex also
  wanted a lamp in the shift header opening a read-only fleet; Claude
  thinks the chit is enough. Small call for Tim.)*

The FLEET sheet (one sheet, rows you tap):

```
┌──────────────────────────┐
│ YOUR FLEET     1 waiting │
│ You aboard KESTREL       │
├──────────────────────────┤
│ ! MAGPIE            COB  │
│   Full at The Scree 10/10│
│   Choose a market      › │
│   purse 920              │
├──────────────────────────┤
│ ▰ KESTREL   DRAY  ABOARD │
│   Bound Brassmoor    38m │
│   Your orders · 8/10 frt │
│   purse 1,840            │
├──────────────────────────┤
│ Ship purses     2,760 CR │
│   CHART          DONE    │
└──────────────────────────┘
```

Each row answers: which ship (hull icon, name), where and when, what she's
doing and what next, her purse. Ships that need you sit on top. Four rows
fit before scrolling.

## 2. Looking, commanding, boarding

**Tapping a ship opens her, it doesn't move you.** Her NAV · SHIP · DECK
open "afar", with every owner control live. Boarding is its own button.

| From afar | |
|---|---|
| Look at NAV, SHIP, DECK, her log | free |
| Course, hold, take command, idle mode | free |
| Trade and supplies at her dock | free |
| Add or take purse money | free |
| Work a station | board her |
| GO ABOARD | free at her dock, else the 5 CR teleport (as today), fare shown on the button; warns before you give up a paid berth elsewhere |

The afar screen says where you really are (`You aboard KESTREL`) and has
`BACK TO KESTREL`. Every sheet names its ship in the title (`MAGPIE ·
PURSE`, `MAGPIE · SET COURSE`), so there's never a hidden "current ship".

This reverses today's rule that tapping your ship boards her at once (Tim,
17 Dec). With one ship, the Docks strip can keep boarding at once.

## 3. When a ship needs you

A ship needs you only when she's stopped and won't move without you. The
badge counts ships, not events.

| She is | Row says | Tap opens |
|---|---|---|
| Full at a field, no onward order | Full at The Scree · Choose a market | set course, with ore estimates |
| Too little in her purse to sail | Too little to sail · Add funds | her purse |
| Expedition done | Sold at Stitch +382 · New orders | NAV with the result |
| Arrived, holding for you | Waiting at Kettle | NAV |

Looking at a ship clears an arrival or a finished expedition; a real
problem (full, broke) stays lit until it's fixed, and choosing HOLD
deliberately counts as an answer. Not "needs you": sailing, mining, loading, on an idle run, a robot waiting
because no lane pays. Phone notifications, later, use the same list. A
one-line note shows in ordinary play when one happens (`Magpie full at The
Scree.`); coming back after a weekend, the dispatch does it instead.

## 4. The mining expedition

**An expedition is one complete job: mine this field, sell at that port,
then wait for me.** It's captaining, so it lives in SET COURSE: when a Cob
picks a field, a WHEN FULL choice appears.

```
┌──────────────────────────┐
│ MAGPIE · SET COURSE      │
│ THE SHINGLE              │
│ Out 48m · mining 12h     │
│ Room for 10 crates       │
├──────────────────────────┤
│ WHEN FULL                │
│ ○ Wait for my orders     │
│ ● Sell at                │
│   ✓ Stitch      +382 CR  │
│     Undertow    +316 CR  │
│     Cinder Cut  +208 CR  │
├──────────────────────────┤
│ Then hold at Stitch      │
│ Done in about 13h 25m    │
│     SEND MAGPIE          │
└──────────────────────────┘
```

The best market for this one trip is preselected (net after cutter wear
and the trip, today's prices, only ports she can afford to reach). She sails, mines, sails to Stitch, sells and waits. On NAV:
`SAME TRIP AGAIN` (two taps). No standing loop: repeating forever is what
the robot captain is for.

**Expeditions beat the idle timer.** Today the robot takes over after an
hour away, and a Cob takes 12 hours to fill, so the robot would hijack every
expedition. Under an expedition the away clock starts when she's sold (or
full, for "wait for my orders"). So you send her before bed, she does
exactly that, and her robot only picks her up if you don't come back within
an hour of it finishing (or whatever delay you've set for her, NEVER
included). START IDLE NOW asks before it cancels an expedition.

Helping her: board, work Mining (Hew) or Helm, and she finishes sooner; the
rest of the trip moves up with the real cut. Change of heart: CHANGE ORDERS
on NAV switches the market, or leaves now with the crates cut so far. If
Stitch won't take it all she sells what it takes and keeps the rest. A
ship at a field can always sail home (fields never strand her, as today);
if her purse can't pay the next crossing after selling, she holds and asks
for funds.

The whole loop with a Dray and a Cob:

1. Aboard KESTREL, tap her name ▾ → MAGPIE → NAV → SET COURSE → The Shingle
   → SEND MAGPIE (Stitch preselected). You never left Kestrel.
2. Trade and work Kestrel as usual.
3. Next morning: dispatch says `MAGPIE +382 · 10 ore sold at Stitch ·
   waiting`. Tap → SAME TRIP AGAIN → SEND.

## 5. Money

One purse per ship, as now; your pocket is the owner's money between them.
A shared purse would make it impossible to see whether each ship earns her
keep, and would break later when a friend captains one. Moving money is
TAKE from one, ADD to the other; a direct MOVE TO ▸ ship comes later if
that gets tiresome. TAKE ALL warns if it leaves a working ship unable to
sail. P/L stays per ship; a fleet P/L waits until there's a common period
to report on.

## 6. Buying the second ship

- The Exchange keeps a permanent `SHIPYARD · 1 of 2 · Dray or Cob 7,500 CR`
  strip at Brassmoor (today it turns into your ship's purse after you buy).
- Same price for the second ship. The sheet says `She starts with an empty
  purse.` After signing: OPEN MAGPIE, GO ABOARD.
- **Cap: two ships a hand for now**, any mix. A hard, honest limit while we
  learn what many owners with two Cobs do to The Shingle and Stitch (sim
  before raising it). No rising price: it delays the rich without bounding
  them.
- Each ship gets a paint stripe in a distinct colour at purchase, shown on
  her row, her chart marker and her name plate, plus her hull silhouette.

## 7. Dispatch and chart

- **Dispatch**: one block per ship that did something, ships needing you
  first: `MAGPIE +382 · 10 ore sold at Stitch · Waiting for orders`. It
  counts mining (filling, selling, handing to the robot), not only
  crossings, since a Cob can work 12 hours without one. VIEW FLEET opens
  the list.
- **Chart**: all your ships drawn with their stripe; the ship the chart is
  about in gold with her route, the others without. Tapping a port offers
  `SEND MAGPIE HERE`, naming the ship; from the Docks chart, pick the ship
  first.
- **Missions**: with two ships at the dock, `CARRY ON · KESTREL ▾` above
  TAKE IT.

## 8. Not now

Fleet HQ, a separate expedition screen, fleet treasury, route editor, bulk
orders, shared cargo, purse balancing, fleet P/L, upgrades, push
notifications, friends' permissions, hired captains. At five ships the
same list scrolls with needs-you on top; at twenty, deciding when each ship
leaves becomes clerical, and that's when hired captains become the game.

Multiplayer is not blocked: ownership (whose asset), authority (who may
order her) and presence (who's aboard to work) are kept apart from the start.

## Build order

1. **Two ships, today's features**: every order names its ship, save
   migration, the yard stays open, FLEET sheet, afar as the normal way in,
   per-ship dispatch.
2. **The Cob made legible**: NAV and rows show mining/full/loading
   properly, attention lamps.
3. **Expeditions**: WHEN FULL, precedence over idle, runs with the game
   closed, the result, SAME TRIP AGAIN.

Then test with the tools and the economy sim, and install on the iPhone.

## Decisions for Tim

| | Proposal |
|---|---|
| Tapping a ship opens her without moving you; boarding is a button | yes (both) |
| Orders from afar are free, including trading at her dock | yes (both) |
| Expedition = one trip (mine, sell at a market you pick, wait), set in SET COURSE | yes (Codex's; Claude had put it in IDLE MODE) |
| Idle waits until the expedition is done | yes (Codex caught this) |
| Ship cap | 2 (Codex 2, Claude 3) |
| Paint stripe per ship | yes (Codex; Claude would have waited) |
| A fleet lamp inside puzzles | no, chit only (Claude; Codex wanted a read-only lamp) |
