# Fleet management: design for review

Tim, 19 Dec 2026: a second ship, to run mining expeditions; "let's make sure
we think through the UX". Claude and Codex answered docs/fleet/brief.md
independently (claude-take.md, codex-take.md); this merges them. Revised
the same day after Tim's review (his decisions are in project memory,
`fleet.md`). Nothing is built yet.

## The idea

**Every ship is either captained by you or on standing orders.** The ship
you're aboard is the one you play. Every other ship runs on standing orders
(her robot captain trading or mining for you) and only raises her hand
when she's stuck. The fleet is a list you glance at, not a screen you live
in.

Three things stay separate: **where your hand is** (a port, aboard a
ship), **which ship you're looking at**, and **who's running her** (you,
or her robot on standing orders). Looking at a ship never moves you and
never takes her from her robot.

## Standing orders (the new name for idle mode)

"Idle" reads as a ship doing nothing, which is what a *waiting* ship is.
What her robot captain does for you while you're away needs its own word.
Proposal: **standing orders**. Alternatives for Tim: *robot captain*,
*charter*, *on watch*.

Standing orders stay one system, and simpler than today's idle sheet:

```
┌──────────────────────────┐
│ MAGPIE · STANDING ORDERS │
├──────────────────────────┤
│ ● MINE   go mine, sell   │
│          the ore         │
│ ○ TRADE  run cargo       │
│          between ports   │
├──────────────────────────┤
│ Now: cutting at The      │
│ Shingle, will sell at    │
│ Stitch                 › │
├──────────────────────────┤
│ Takes over when you've   │
│ been away   OFF 1H 4H 1D │
│     START NOW            │
└──────────────────────────┘
```

- **MINE** (Cobs): "you're a miner, go mine". Her robot picks the field and
  the market and keeps at it. **TRADE**: he picks lanes, as today.
- The `Now:` line says what he's decided; tapping it shows his reasoning
  (the routes he sees, why he waits), which Tim asked for on 16 Dec.
- They run until you take command. No one-off jobs, no "stop after N
  trips" for now.
- They take over as today: set any time, in force once you've been away
  the time you chose, or at once with START NOW.

## Captaining a Cob

No special mining orders. You set her destination; it happens to be a
field. She cuts ore while she lies there (faster with hands at Mining and
the Helm). When you're ready, set a destination port, sail, and sell the
ore at her dock like any cargo. All of that is built (17 Dec). If you
leave her, her standing orders pick her up as usual and finish the job.

## 1. Where the fleet lives

- **Docks**: MY SHIP becomes `FLEET · 2 ›` once you own two, with
  `1 stuck` added when one is. With one ship it stays as today.
- **Aboard any ship** (yours or someone else's): her name in the status
  strip gets a `▾`; tap it for the fleet. NAV · SHIP · DECK stay as they
  are, no fourth tab.
- **Elsewhere ashore**: FLEET in the gear menu.
- **Notifications**: none for now. No lamp in puzzles, nothing on the
  end-of-shift chit. A single fleet icon is the most this will ever get,
  and only if it's missed.

The FLEET sheet:

```
┌──────────────────────────┐
│ YOUR FLEET               │
│ You aboard KESTREL       │
├──────────────────────────┤
│ KESTREL       DRAY  HERE │
│ Captained · bound        │
│ Brassmoor 38m            │
│ purse 1,840 · 8/10 frt   │
├──────────────────────────┤
│ ! MAGPIE             COB │
│ Too little to sail       │
│ Waiting at Stitch     ›  │
├──────────────────────────┤
│ ROSIE                COB │
│ Standing orders · Mining │
├──────────────────────────┤
│   CHART          DONE    │
└──────────────────────────┘
```

- **Order**: ships here with you first (the one you're aboard, then those
  at your port), then stuck ships, then the rest.
- **Captained ships** show the detail you need to captain her: where and
  when, what she's doing, purse and hold.
- **Ships on standing orders** show the bare minimum: name, hull, what
  kind of orders. No purse. They never ask for attention unless they're
  stuck.

## 2. Looking, commanding, boarding

**Tapping a ship in the fleet opens her, it doesn't move you.** Her NAV ·
SHIP · DECK open "afar", with every owner control live. Boarding is its
own button.

| From afar | |
|---|---|
| Look at NAV, SHIP, DECK, her log | free |
| Course, hold, take command, standing orders | free |
| Trade and supplies at her dock | free |
| Add or take purse money | free for now (Tim has later friction in mind, e.g. for taking money out) |
| Work a station | board her |
| GO ABOARD | free at her dock, else the 5 CR teleport, fare on the button; warns before you give up a paid berth elsewhere |

The afar screen says where you really are (`You aboard KESTREL`) and has
`BACK TO KESTREL`. Every sheet names its ship in the title (`MAGPIE ·
PURSE`, `MAGPIE · SET COURSE`), so there's never a hidden "current ship".
With one ship, the Docks strip keeps boarding her at once.

## 3. When a ship is stuck

A ship raises her hand only when she's stopped and can't go on without
you. The count is of ships, not events.

| She is | Row says | Tap opens |
|---|---|---|
| Too little in her purse to sail (captained or on standing orders) | Too little to sail | her purse |
| Captained, lying full at a field | Full at The Scree | set course |

Everything else is plain status, never a hand: sailing, mining, loading,
waiting in port for you, a robot waiting because no lane pays. Later, a
purse ceiling may also halt a ship (Tim's idea, not now).

## 4. Money

One purse per ship, as now; your pocket is the owner's money between them.
A shared purse would hide whether each ship earns her keep, and would break
when other players look after your ships. Moving money is TAKE from one,
ADD to the other. P/L stays per ship.

## 5. Buying the second ship

- The Exchange keeps a permanent `SHIPYARD · 1 of 2 · Dray or Cob 7,500 CR`
  strip at Brassmoor (today it turns into your ship's purse after you buy).
- Same price for the second ship. The sheet says `She starts with an empty
  purse.` After signing: OPEN MAGPIE, GO ABOARD.
- **Cap: two ships you buy, for now**, any mix, while we learn what many
  owners with two Cobs do to the fields (sim before raising it).
- No paint stripes or identifying marks yet; name and hull silhouette tell
  them apart.

## 6. Dispatch, chart, missions

- **Dispatch**: one line per ship that did something, stuck ships first:
  `MAGPIE +382 · ore sold at Stitch`. It counts mining (filling, selling),
  not only crossings, since a Cob can work 12 hours without one. VIEW
  FLEET opens the list.
- **Chart**: all your ships drawn; the ship the chart is about in gold
  with her route, the others plain. Tapping a port offers `SEND MAGPIE
  HERE`, naming the ship; from the Docks chart, pick the ship first.
- **Missions**: with two of your ships at the dock, `CARRY ON · KESTREL ▾`
  above TAKE IT.

## 7. Later: fleets of a hundred

Tim expects players to run fleets of 100, mostly not ships they bought:
in multiplayer you'll hand your ship to someone else to look after while
you're away. You still own her; they become her **proprietor**, with the
leading interest in running her (not necessarily her captain). So a
per-person cap on ships *bought* can coexist with managing many.

What this design already does for that: the fleet list is built for
glancing (standing-order ships are one short row; stuck ones rise); each
ship keeps her own purse; and ownership (whose asset), proprietorship
(who runs her), authority (who may order her) and presence (who's aboard
to work) are kept apart in the data from the start. Not now: proprietors,
search and filters, bulk orders, fleet P/L, push notifications.

## Build order

1. **Two ships**: every order names its ship, unique ship ids and save
   migration, the yard stays open, cap of two.
2. **FLEET**: the sheet, afar as the way in, `▾` aboard, the Docks strip.
3. **Standing orders**: the rename, MINE / TRADE, rows that show them,
   stuck states.
4. **Per-ship dispatch, chart and missions.**

Then test with the tools and the economy sim, and install on the iPhone.

## Built (19 Dec)

Steps 1-4, then the rest of this design after Tim's go-ahead: the `▾` on
her name on the CONN's route plate opens FLEET (from any ship, once you own
two); stuck rows open on the fix (her purse, or her course); CHART on the
fleet sheet; after buying a second ship, OPEN <her> (her purse, afar) or GO
ABOARD; the dispatch counts money moving and getting stuck as news, stuck
ships first, with a FLEET corner; the chart's port sheet says SEND <her>
HERE, and from the Docks chart offers SEND TESS / SEND ROSIE when both
could go; the mission board picks its carrier (CARRY ON THE TESS · SWAP)
when two of yours are at the dock. Tim named the conn: NAV is CONN on
screen, tabs DECK · SHIP · CONN.

Sim note (economy_sim, 30 days): 10 Cobs on standing orders earn about
217 CR a day each; 20 of them glut Stitch's ore and lose about 137 a day
each. The same before standing orders, so not new, but it bounds the cap.

## Open for Tim

- The name: **standing orders** (recommended), robot captain, charter, or
  on watch.
