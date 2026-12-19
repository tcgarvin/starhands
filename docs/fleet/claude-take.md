# Fleet management UX: Claude's take

Written before reading Codex's take, from docs/fleet/brief.md.

## The idea in one line

**You captain one ship at a time; the rest are on orders.** A fleet is not
an RTS. The ship you're aboard is the one you play; every other ship runs
on a standing order (her robot captain, or an expedition you sent her on)
and only asks for you when she's stuck. Managing the fleet is a list you
glance at, not a screen you live in.

## 1. Where the fleet lives

One list, the **FLEET** sheet, reachable from everywhere except inside a
puzzle:

- **A fleet chip** in the top bar beside the gear (only once you own a
  ship): a tiny hull icon and a count, `⛴2`, with a red pip when a ship
  needs you. Port, aboard, chart: always the same place.
- The Docks' "MY SHIP" strip stays for one ship (tap = board her, as
  today). With two or more it reads `MY SHIPS · 2 · 1 needs you` and opens
  FLEET.
- Inside a puzzle: nothing (no interruptions). The end-of-shift chit gets
  one line if a ship needs you: `ROSIE is full at The Scree`.

FLEET at 180x320 (a sheet, like ALL WORK):

```
 FLEET                       3,420 CR in purses
 ┌──────────────────────────────────────────────┐
 │[dray] TESS           aboard  ·  Bound Kettle │
 │       captained by you      purse 1,980      │
 ├──────────────────────────────────────────────┤
 │[cob]  ROSIE        ● FULL AT THE SCREE        │
 │       10 crates ore, waiting   purse 1,440   │
 ├──────────────────────────────────────────────┤
 │[cob]  MOTHLET        Mining The Scree 6/10   │
 │       expedition: sell at Cinder  2h 10m     │
 └──────────────────────────────────────────────┘
  BUY A SHIP (at Brassmoor's yard)       2 of 3
                                        CLOSE
```

Rows sort: needs you first, then the one you're aboard, then the rest.
Tap a row: her ship screen (below). Each row is two lines: name and what
she's doing; what she carries/earns and her purse.

## 2. Which ship you command, and switching

- **Orders work from anywhere, for free.** Tapping a fleet row opens her
  NAV · SHIP · DECK "afar" (you're not in the picture), with every
  owner control live: course, hold, idle/expedition, purse, trade. Radioing
  orders costs nothing; that's what makes two ships manageable while you
  work shifts on a third.
- **Boarding is for working her** (shifts, the walk, her room). GO ABOARD
  on the afar screen: free at her dock, teleport fare otherwise, as today.
  Boarding B takes you off A, whose idle clock starts.
- Today "tap your ship = board at once" (Tim, 17 Dec). Keep that for the
  Docks strip with one ship; with a fleet, rows open afar first because
  you usually want to give B an order without leaving A. *Decision for Tim.*
- Each screen and sheet is about one named ship, always shown in its
  title (`ROSIE · NAV`), so there's never a hidden "current ship". (In
  code: sheets take a ship id instead of `my_ship()`.)
- Trading cargo from afar: allowed (her purser does it, in port only).
  *Decision for Tim*: the alternative, trade only aboard, makes being
  aboard matter more but makes a fleet a chore.

## 3. What a ship needs from you

A ship "needs you" only when she's stopped and her robot isn't about to
act. Four states, one wording each, shown on the row, the chip pip and
the dispatch:

| State | Row says | What you'd do |
|---|---|---|
| Held, lying full at a field | ● FULL AT THE SCREE | send her to sell |
| Held in port, no orders, cargo aboard | ● WAITING AT KETTLE | course or idle |
| Purse can't cover the next crossing | ● PURSE EMPTY | add funds |
| Expedition finished | ● BACK AT CINDER, +1,120 | new orders |

Not "needs you": sailing, mining, on an idle run, robot about to take over.
The idle hour still applies, so a stuck ship stays stuck at most an hour
before her robot captain picks her up; the pip is a nudge, not a nag.
Phone notifications later use exactly these four.

## 4. A mining expedition, end to end

An **expedition** is a one-off standing order: *mine this field, sell at
this port, then wait for me*. It lives in IDLE MODE beside the robot's
runs, because it's the same machinery (the idle sheet already lists
mining runs per field with the port he'd sell at):

```
 ROSIE · ORDERS
  ROBOT CAPTAIN   picks the best run, keeps at it
  EXPEDITION      one trip, then she waits for you
   The Scree → sell at Cinder Cut   ~+640 · 15h
   The Shingle → sell at Stitch     ~+560 · 17h
  TAKE COMMAND (captain her yourself)
```

Taps, starting aboard your Dray TESS at Brassmoor, Cob ROSIE in port at
Brassmoor:

1. Fleet chip → ROSIE → NAV → ORDERS → EXPEDITION, The Scree → sell at
   Cinder Cut → GO. (4 taps, ROSIE casts off; you never left TESS.)
2. Back to TESS's trading; work shifts. Hours pass.
3. ROSIE mines 12 h at robot pace (faster if a hand works Mining or the
   Helm aboard her; that hand could be you, boarding her for a few shifts,
   or later a friend), sails to Cinder Cut, sells, waits. Row: ● BACK AT
   CINDER, +640.
4. Dispatch on your next open: `ROSIE: expedition, 10 crates sold, +640`.
   Fleet → ROSIE → AGAIN (same expedition) or new orders.

Idle mode vs expedition: idle repeats forever and picks his own run;
an expedition is yours, once, and reports back. Both use the robot
captain. An "AGAIN ×N" repeat is the obvious next ask; I'd leave it out
until Tim asks, since "robot captain" already repeats.

## 5. Money

- **One purse per ship, no fleet treasury.** Ships are world entities;
  later a friend may co-own or captain one, so money has to stay with
  her. The FLEET header shows the total.
- Moving money between ships goes through your pocket (TAKE from A, ADD
  to B), two taps each in the purse sheet. If that annoys, add a
  `MOVE TO ▸ ship` row later.
- Register/P&L stay per ship. A fleet P&L (sum of the registers) as a
  last row of FLEET later, not now.

## 6. Buying more

- Still at Brassmoor's yard (Stitch is marked YARD on the map too: a
  second yard is cheap to open later). Same 7,500 for a Dray or a Cob.
- **Cap of 3 ships a hand for now** ("berth licences"), shown as `2 of 3`
  on FLEET. Upkeep and thin idle margins already stop a fleet printing
  money, but an MMO world needs a hard ceiling while we learn. Raise it
  later through something earned (a licence, reputation), never a flat
  price ramp that punishes the second ship. *Decision for Tim: 2, 3 or 5.*
- Telling ships apart: name (unique, already enforced), hull icon on every
  row. Paint colours are art work; later.

## 7. Dispatch and chart

- Dispatch: one line per ship that did something, newest/needs-you first,
  at most two lines then `+1 more ▸ FLEET`.
- Chart: all your ships drawn, the one the chart is about in gold, the
  others in bone; tap one to open her afar. The PRICES chip stays about
  the focused ship's hold.

## 8. Scale

- 2-3 ships: exactly the above.
- 5: the list scrolls; sorting by "needs you" carries it.
- 20: needs grouping and fleet-wide orders (all Cobs: expedition). Don't
  build: fleet-wide orders, convoys, moving cargo between ships, hired
  captains, colours, fleet P&L, notifications.

## 9. Multiplayer, not blocked

Per-ship purse, per-ship orders and "orders from afar are the owner's"
map straight onto roles later: owner, captain (may give orders), crew
(may work shifts). A friend's ship would appear in your FLEET greyed as
`crewing for Dana` when you're signed to her. Nothing here assumes one
player in the world.

## Decisions for Tim

1. Fleet rows open her afar (orders without leaving where you are), or
   board her at once like today's MY SHIP? (I recommend afar.)
2. Trading cargo from afar: yes or aboard only? (I recommend yes.)
3. Expedition = one trip then wait, beside the robot captain in ORDERS.
   OK, or should expeditions repeat?
4. Fleet cap: 3? (or 2, 5)
