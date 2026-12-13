# Home view — a place to come back to

**Keep Claude's port. Give the player a desk at it.**

I'd spend roughly half the screen on a beautiful, inhabited concourse. Below it, I'd build one substantial piece of equipment that looks like it belongs to the port authority. A departures board with a brass work lever, a place to clip your personal ticket, and a little communications receiver.

The distinction I'd make is between **visiting a place** and **doing something you already know you want to do**. The former is a good reason to explore the painting. The latter deserves a reliable control under your thumb.

I want someone opening Spacehands for the first time to think *I wonder what's going on over there*. I want someone opening it for the fiftieth time to be halfway to their Electrical shift before they've finished thinking.

Both experiences should fit on the same screen.

---

## 1. What the current screen gets right and wrong

I looked at `build/snapshots/home/frame00000005.png` at its native 180 × 320 resolution.

There's considerably more of the eventual game in this screenshot than I expected. The illuminated counter on the left, the clock suspended against the teal structure, and especially the little ship underneath the platform are good ideas. I'd retain all three in the redraw.

The problem is what the composition says about their importance.

### The port looks like a model on a shelf

The painting in the snapshot occupies about the first 88 pixels. The substantial architecture is inset from both sides. A horizontal deck runs through the middle, with several people distributed along it at roughly equal intervals.

My eye reads the whole thing as an illustration of a station. I don't immediately feel that I'm standing in it.

The new character study is encouraging. In `docs/art/characters/compare.png`, the 12 × 20 worker has enough personality to be somebody I might recognize when I come back. The 16 × 28 worker starts to make the surroundings feel like a dollhouse built slightly too small.

**I'd commit to B, 12 × 20, for this screen.** Give that person a good place to stand, something to stand beside and a reason for another person to come over.

One production detail worth flagging is that the supplied snapshot and the current source are already out of step. `RoomView.SCENE_H` is now 128. I'm critiquing the visible snapshot, and treating the 160–192 px redraw as the next composition. I wouldn't extrapolate dimensions from the screenshot alone.

### The station strip advertises how much game is missing

Three of the four prominently illustrated stations say *Soon*. The one thing I can actually play gets a quarter of the strip.

That's a particularly expensive use of space because Electrical is also competing with the berth immediately beneath it, which has a price, destination and countdown. A new player has to work out the relationship between those two things before understanding what to press.

I'd remove the station strip from the ashore home screen. Keep the excellent little station illustrations for the work selector, duty roster and individual station sheets.

### The most interesting part of the board is the least emphatic

In the snapshot, *Bucket of Bolts* is offering 38 CR, going to Kettle Reach and sailing shortly. Two other named vessels are inbound.

That's a world! There's a clock running, somebody has a ship, somebody wants labour, and I can decide whether to leave town.

Yet the board gives those events three thin rows above a very large dark vacancy. Visually, the empty space wins.

I'd promote one real offer, retain one piece of live maritime traffic and let the painting reclaim the dead area.

### The tug is a good ambition presented as an account balance

`120 / 7,500 CR` is useful information. At the beginning of the game it's also about 1.6% of a progress bar.

Give me a little picture of the tug. Let me see the peculiar cabin, the oversized tow hook and the patch on its hull. Eventually I should recognize that silhouette in the dockyard.

The player ought to become fond of the thing before they can afford it.

---

## 2. Claude's proposal, point by point

| Proposal | Verdict | What I'd change |
|---|---|---|
| Navigable concourse | **Keep, with limits** | Two or three conspicuous destinations and generous touch regions. Allow the artist to compose the rest of the scene freely. |
| Hanging enamel signs | **Keep** | Reserve a consistent construction for interactive signs. Decorative signage needs a visibly different treatment. |
| DOCKS | **Keep** | Open the local harbour, arrivals, departures and ship inspection. A player can own a ship that's somewhere else. |
| MARKET | **Keep** | An excellent spatial destination. A stall with prices makes immediate sense. |
| CANTINA for all communication | **Split** | A wonderful place to meet people. A poor place to hide an urgent message from your crew. |
| Clock/window for the galaxy chart | **Change** | A departure clock suggests a timetable. Give the chart an explicit labelled control. |
| YOU on the player's figure | **Change** | Let me tap myself, certainly. A permanent floating `YOU` sign would spoil one of the nicest parts of the illustration. |
| Pinned ticket | **Absolutely keep** | Make it personal, persistent and swappable. Include a recognizable picture of the goal. |
| GET TO WORK with a live offer | **Keep, clarify the action** | The prominent offer should be actionable directly. Give browsing all work a separate target. |
| Empty dashed ship berth | **Cut** | The player already has a tug goal. Two reminders that they're poor is one too many. |
| Fleet carousel | **Cut** | Show the ship that needs attention and an explicit fleet count. Open a proper list. |
| Port ticker | **Keep the information** | Use a stationary line or two with a communications lamp. No scrolling text. |
| Sheets over the port | **Keep selectively** | Excellent for short decisions. A galaxy map and a fleet manifest deserve room to breathe. |
| Believable stubs | **Mostly cut** | Draw the places before they open. Only give a place an active sign when there's something worth doing there. |

My biggest disagreement with Claude is the idea that the port should literally contain the complete navigation hierarchy of the game.

A beautiful port can accommodate all those signs once. The cost becomes apparent when we draw the second port, the tenth port, a mining colony, a lonely refuelling platform and the interior of a ship. Suddenly every artist has to solve the same tiny usability puzzle in every painting.

Worse, a lot of the charm of arriving somewhere new comes from discovering what's different about it.

Kettle Reach should be allowed to have a spectacular window, one very good cantina and almost nothing else.

---

## 3. The alternative — the harbour office

Imagine standing on the public side of a port authority counter. Behind it you can see the whole business of the port. In front of you is the equipment you use to make a living.

The lower edge of the painting becomes the top of that counter. There is a dark enamel departures board set into it. Someone has installed a newer green-painted switch assembly on one side. A brass clip holds your current personal ticket. A little grille and an amber lamp belong to the radio.

This gives us three kinds of interaction.

### The port — where can I go?

The player explores the illustration.

- Visit the market.
- Visit the cantina.
- Inspect the docks.
- Tap their character to open their locker.

These should feel pleasurable even when the player has no particular errand.

### The board — what can I do right now?

The port presents its business.

- Start a shift.
- Browse other work or sign aboard.
- See an imminent arrival or departure.
- Access a ship or fleet they own.

This is the part of the screen that changes most with the player's circumstances.

### The player's belongings — what follows me everywhere?

The personal ticket, radio, chart and locker belong to the player. Their interaction conventions survive a change of location.

The radio might sit on a counter ashore and hang beside the duty roster aboard. It has the same grille, amber lamp and `COMMS` lettering in both places.

This is the metaphor I'd choose over a wristcomp, ledger or ticket wallet. A wristcomp introduces a second visual world inside the existing one. A ledger encourages everything to become rows of bookkeeping. A ticket wallet is charming for goals and contracts, but starts to strain when asked to manage six ships.

**The harbour office gives us one physical object with room for several different kinds of business.** It also follows the strongest part of art direction v2 — one substantial machine per screen.

---

## 4. Recommended v1 layout

I'd design the short screen first. It's very easy to produce a lovely 195 × 422 mockup which quietly assumes the existence of a hundred pixels we don't always have.

### 180 × 320

```text
┌──────────────────────────────┐   0
│ BRASSMOOR             120 CR │
│                              │  18
│    ring disappearing into    │
│       the distant blue       │
│                   ◯          │
│  CANTINA         clock       │
│  ╭──────╮           MARKET   │
│  │warm  │    you    ╭─────╮  │
│  │light │   crew    │goods│  │
│══╧══════╧═══════════╧═════╧══│ 112
│       crane      DOCKS       │
│   ────╢ little ship ╟────    │
│▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄│ 160
│ ⌖ YOUR TUG     120/7,500 CR ›│
│   ━────────────────────────  │ 188
╞══════════════════════╤═══════╡
│ START SHIFT          │ ALL   │
│ Electrical     ~34 CR│ WORK  │
│ Bucket of Bolts      │   ›   │ 232
├──────────────────────┴───────┤
│ BERTH                  38 CR │
│ Kettle Reach · sails in 2m  ›│
│ Bucket of Bolts              │ 272
├─────────────────┬────────────┤
│ COMMS           │ CHART      │
│ Magpie due 3m   │     ✧      │ 304
└─────────────────┴────────────┘
       deck / safe area          320
```

Illustrative content and prices. The drawing shows hierarchy, not exact glyph placement.

### Pixel budget

Coordinates below use half-open intervals. `160–188` means 28 logical pixels.

| Y | Height | Element | Implementation intent |
|---|---:|---|---|
| 0–18 | 18 | Location and credits | Overlaid on a quiet part of the painting. No separate big header frame. |
| 18–62 | 44 | Exterior and upper architecture | Ring, cold window, beams, hanging clock, crane suspension. |
| 62–112 | 50 | Inhabited concourse | Counter, stalls, crew, player, warm light, interactive signs. |
| 112–160 | 48 | Docking cutaway | Foreground deck thickness, a ship, docking arm, harbour sign. |
| 160–188 | 28 | Pinned ticket | Small silhouette, goal, value and progress. Whole ticket tappable. |
| 188–232 | 44 | Primary work control | One directly playable shift and a separate `ALL WORK` control. |
| 232–272 | 40 | Contextual row | Featured berth for a hand. Ship or fleet for an owner. |
| 272–304 | 32 | Radio and chart | Two persistent controls with room for a short live line. |
| 304–320 | 16 | Lower lip and safe area | No essential interaction. |

The scene gets exactly half the screen, including its header. That's more generous than the original art direction v2 specification, and I think the new character scale warrants it.

I'd resist going to 192 on the short screen. The last 32 pixels of scenery would cost us nearly an entire useful interaction.

### Horizontal geometry

For the 180-wide version:

- Let the painting run edge to edge.
- Give the counter a 3 px outer margin, with a single constructed edge around the main board.
- Begin ordinary text around x=10.
- Give the primary action approximately x=4–132 and `ALL WORK` x=132–176.
- Give the contextual row the full x=4–176.
- Give the radio x=4–116 and chart x=116–176.
- Hold to a minimum target around 24 × 24 logical pixels for incidental controls, preferably 28–32. Important actions get substantially more.

With the proposed 5 × 7 working font and 6 px advance, the left side of the work control can accommodate about 19 characters per line after padding. `Bucket of Bolts` fits. `Electrical` and a compact price fit on a line together.

That is a useful constraint. Don't shrink the type whenever an ambitious bit of copy turns up.

### Approximately 195 × 422

```text
┌────────────────────────────────┐   0
│ BRASSMOOR               120 CR │
│                                │
│       distant ring port        │
│    tug crossing the window     │
│                                │
│  CANTINA       ◯       MARKET  │
│     counter   clock    stalls  │
│   people     you     porter    │
│════════════════════════════════│
│        working dock            │
│     ship and loading crew      │
│▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄│ 192
│ ⌖ YOUR TUG       120/7,500 CR ›│
│   ━────────────────────        │ 224
╞════════════════════════╤═══════╡
│ START SHIFT            │ ALL   │
│ Electrical       ~34 CR│ WORK  │
│ Bucket of Bolts        │   ›   │ 268
├────────────────────────┴───────┤
│ BERTH                    38 CR │
│ Bucket of Bolts                │
│ Kettle Reach · sails in 2m   › │ 308
├────────────────────────────────┤
│ PORT TRAFFIC                   │
│ Magpie                 due 3m  │
│ Molly's Folly          due 9m  │
│                                │
│ Grey Tern · 1 berth open     › │ 374
├───────────────────┬────────────┤
│ COMMS             │ CHART      │
│ Port channel      │       ✧    │ 406
└───────────────────┴────────────┘
         deck / safe area          422
```

| Y | Height | Element |
|---|---:|---|
| 0–192 | 192 | Port, including header |
| 192–224 | 32 | Pinned ticket |
| 224–268 | 44 | Work |
| 268–308 | 40 | Featured berth or owned ship |
| 308–374 | 66 | Additional local traffic and notices |
| 374–406 | 32 | Comms and chart |
| 406–422 | 16 | Lower lip and safe area |

The additional 102 pixels buy 32 more pixels of world, four more for the ticket and 66 for the actual life of the port.

The primary controls retain their dimensions. The painting gains a proper view through the windows. The board gains content worth reading.

On the wider canvas, extend the architecture, exterior and counter by the extra 15 pixels. Keep the character art, clock, signs and mechanical hardware at native pixel scale. Let the additional width become negative space between objects and room for longer ship names.

### Between the two sizes

I would implement this as a few simple allocation rules.

1. Measure the safe viewport first. Let scenery and the machine base bleed behind unsafe areas, keeping text and controls clear.
2. Reserve the work row, contextual row, personal ticket and lower controls.
3. Establish a 160 px scene wherever the available space permits.
4. Grow the scene towards 192 px and spend remaining height on whole traffic rows.
5. At awkward intermediate heights, give spare pixels to the window, foreground deck or counter lip. Never show half a ship listing.
6. If safe insets leave less usable space than the short design assumes, sacrifice exterior scenery before reducing touch targets.

I'd make port scene height a property of this screen. `RoomView.SCENE_H` currently serves other rooms too, and the aboard composition has its own obligations. Changing one global constant is unlikely to produce two good screens.

---

## 5. How the painting should work

### Composition

I'd give Brassmoor three identifiable spatial layers and one foreground interruption.

**Far away:** a huge curved section of the ring passes diagonally behind the windows. A few windows are lit. A tug crosses slowly enough that you might miss it altogether.

**At the player's feet:** a warm noodle counter on the left, an open view through the middle, a produce or parts stall on the right. The player stands slightly off centre beside a baggage trolley or public terminal. One person sits. Another carries something. A clerk is half concealed by a counter.

**Below:** a docking clamp, a battered ship, a bit of light leaking from an open hatch. Enough of the ship should be visible to recognize what kind of vessel it is.

**In front:** a heavy beam or crane chain overlaps one edge of the scene. A pipe descends into the departures board. The top edge of the machine hides a few pixels of the dock.

The current painting has a lot of things politely contained inside its architectural outline. Let a few objects leave the frame. It will suggest that the port continues in both directions.

### Rough scene anchors at 180 × 160

| Feature | Approximate position |
|---|---|
| Port caption | x=6, y=5 |
| Credits | Right aligned to x=174, y=5 |
| Ring arc | Across x=36–180, y=14–65 |
| Cantina front | x=0–62, y=50–109 |
| Clock | Centred around x=104, y=49 |
| Market | x=128–180, y=66–110 |
| Player's feet | Around x=80, y=107 |
| Main deck | y=108–119 |
| Lower berth | x=18–159, y=120–155 |
| Counter overlap | y=156–160 |

These are staging suggestions, not a template that every port must obey.

The player's 12 × 20 figure now occupies enough space to support their actual custom appearance. Make their coat and hair recognizable against the background. Give them a small pool of light and a couple of pixels of clear breathing room.

The art in `custom.png` is already pointing in the right direction. I want to recognize the flight jacket or the bearded coat from the previous session.

### Touch regions

A sign that looks good might be 34 × 10 pixels. Nobody should have to hit precisely those ten pixels.

Example regions for the short Brassmoor painting:

| Destination | Approximate hit rectangle |
|---|---|
| Cantina | x=5–57, y=53–105 |
| Character / locker | x=65–95, y=78–109 |
| Market | x=125–176, y=63–107 |
| Docks | x=33–150, y=121–155 |

These regions include the place underneath the sign. They don't overlap each other.

The painting should carry the spatial information in its room metadata, alongside the existing `feet` anchors. Store a destination, hit rectangle, sign anchor and optional interaction point. Transform them with the same positioning that `RoomView` applies to the painting.

Don't place transparent buttons using unrelated viewport fractions. The first time we add 32 pixels of ceiling, we'll have a market button floating over deep space.

### How players discover what's tappable

Give interactive destinations one common visual vocabulary:

- Dark green enamel face.
- Bone lettering.
- One brass hanging bracket or projecting tab.
- A small cream directional notch.
- A one-pixel depression and mechanical click on press.

A decorative shop name can be painted directly on the wall. It doesn't get the bracket and notch.

On first arrival, I would allow the signs to settle into place in a brief sequence. After that, leave them alone. Constant bobbing and pulsing will make the scene feel like an advertisement.

For the player character, use a small temporary chevron on first arrival and a locker or portrait control within the personal sheet. I would also make the little portrait on that sheet reusable aboard.

No permanent name bubble over the player's head.

---

## 6. Work needs a stronger promise

This is the most important behavioural difference from Claude's proposal.

If I see:

> GET TO WORK  
> Electrical · Grey Tern · ~52 CR

…and tapping it opens another board where I have to find Grey Tern again, the button has made a misleading promise.

I'd separate **doing the recommended work** from **choosing some work**.

### The common case

```text
┌─────────────────────┬────────┐
│ START SHIFT         │  ALL   │
│ Electrical   ~34 CR │  WORK  │
│ Bucket of Bolts     │    ›   │
└─────────────────────┴────────┘
```

Tap the large left side and begin that dockside Electrical shift.

Tap the right side and open the work board, with station selection, dockside options, open berths and underway opportunities.

The featured berth immediately below retains the current fast path to signing aboard.

The player gets the two existing forms of work without having to learn a menu hierarchy.

### The offer selector

The current code already exposes an important distinction in `Game.station_offers()`.

A dockside shift can be taken at the port. Joining a ship underway involves taking a berth, changing location and remaining aboard until docking, subject to the game's other travel rules.

Those are different decisions. A larger estimated payout doesn't automatically make the latter a better default.

I'd initially rank offers this way:

1. A playable dockside shift at the player's most recently used station.
2. Another playable dockside shift.
3. An eligible underway opening, explicitly labelled `JOIN SHIP`.
4. The work board with the next useful arrival or requirement.

Within dockside options, prefer an offer with enough time remaining to make the decision comfortably. Use pay and then a stable ship identifier as tie-breakers.

Don't change the recommended ship every time two offers swap position in a sort. Keep the current recommendation until it expires or becomes invalid.

For an underway offer, show the destination and remaining journey. Tapping should reveal the terms before committing to travel. One tap to reach work is important. Accidentally sending somebody to another planet is a poor way to achieve it.

### When nothing is available

The actual world has ten vessels, two ports, staggered dwell times and grade requirements. Quiet periods are entirely plausible.

A useful empty state might be:

```text
┌─────────────────────┬────────┐
│ FIND WORK           │  ALL   │
│ No dockside shifts  │  WORK  │
│ Magpie due in 3m    │    ›   │
└─────────────────────┴────────┘
```

If both controls lead to exactly the same place, merge them into one full-width control for that state.

Don't say `No jobs` when there are open berths. Don't offer an underway job the player can't take at their current grade. Don't fabricate an offer to keep the screen busy.

### Leave room for the service to disagree

An NPC can sign on while the player is looking at a berth. A ship can leave during a tap.

Capture the offer identity on press, then revalidate the ship, voyage and eligibility. If it's gone, say *Grey Tern just sailed* and offer the next sensible choice.

The current `port.gd` rebuilds its board children every second. I'd change that before making the live rows central to home. Update countdown labels in place and only replace rows when the underlying offer changes. A control under somebody's finger needs a stable identity.

---

## 7. What changes as the player grows

Ashore, aboard and owning a ship describe different things. The first two describe location. The third describes responsibility.

I'd keep those dimensions separate in the design.

### Ashore, working hand

The default screen above.

- Work is the principal action.
- The second row is a real berth.
- The default pin is the tug.
- The docks show ships currently visiting the port.

The ship ownership fantasy is present in the painting and the personal goal. No dashed placeholder.

### Ashore, owner of one ship

Replace the featured berth row with the player's ship.

```text
┌──────────────────────────────┐
│ MY SHIP           Blue Finch │
│ Brassmoor · 2 crew           │
│ Supplies low               › │
└──────────────────────────────┘
```

Tap anywhere to open the ship's manifest, with supplies, crew and orders. Keep other berths accessible through `ALL WORK`.

If the ship is at another port, say where. If it's underway, show the destination and ETA. Don't paint it conveniently waiting underneath whichever concourse the player happens to be visiting.

When it really is at this port, put its actual hull in the lower berth if possible. The first time I return to Brassmoor and see *my* tug occupying that space should be a memorable moment.

That is a much better ownership reveal than unlocking a dashboard tab.

### Ashore, fleet owner

The same 40-pixel row becomes a fleet summary.

```text
┌──────────────────────────────┐
│ FLEET                4 ships │
│ Blue Finch · supplies low    │
│ 2 docked · 2 underway      › │
└──────────────────────────────┘
```

Tap for a vertically scrolling manifest. Put problems first, then stable ship order. Let the player pin a favourite vessel for the summary when there's nothing urgent.

A carousel is particularly weak here. A fleet of six ships is six things I may need to compare. Hiding five of them behind unlabelled swipes makes the job unnecessarily difficult.

I would eventually allow an owner to choose whether `MY SHIP` or `START SHIFT` gets the larger brass control. Don't automatically demote work on the day someone buys their first tug. They may still need to earn money.

### Aboard, signed on as crew

Open aboard. Always.

`aboard.gd` already makes the right basic decision. It shows the workshop, route, crew, ship's log and the option to step ashore before departure. It returns the player home when the voyage ends.

I'd keep that structure, adapting the visual language.

| Ashore | Aboard |
|---|---|
| Concourse and local traffic | Workshop, adjacent deck and signed crew |
| Departure board | Route plate and duty roster |
| Start shift | Start shift here |
| Featured berth | Ship's log or current duty |
| Port radio | Ship and crew radio |
| Galaxy chart | Same chart with current voyage highlighted |
| Personal ticket | Same pin, compacted if necessary |

The station strip makes more sense aboard. There, `Helm — Pip` and `Cargo — Open` describe the people and responsibilities on this particular ship. That's meaningful even before every station has a playable puzzle.

Keep `STEP ASHORE` explicit while docked. Once underway, replace its space with useful voyage information.

### Aboard, captain or fleet owner

The ship I'm physically standing on gets the route and duty instruments. My owned vessels remain reachable through a manifest control.

If I'm aboard my own vessel, make the manifest the obvious management action. If I'm taking an Electrical job on somebody else's freighter, don't silently substitute my own ship's information into their route plate.

A player should always be able to answer two questions immediately.

- Where am I?
- Which ship am I giving orders to?

Those answers won't always be the same.

---

## 8. The pinned ticket

I think Tim is right to insist on this. It may be the most important personal detail on the whole screen.

The departure board belongs to everyone at Brassmoor. The ticket belongs to me.

It should look slightly out of place on the port's machinery. A worn cream corner, a little brass clip, perhaps a grease-pencil mark. Enough to feel personal without making a bright white rectangle across the centre of the screen.

### Default

```text
  [tug]  YOUR TUG      120/7,500 CR
         ━───────────────────────
```

Use `World.TUG_PRICE`, currently 7,500 CR. The older art-direction mockup's 2,500 is illustrative and shouldn't make its way back into the artwork.

At low progress, retain a readable 1 px fill where appropriate and let the numeric value do the precise work. I'd keep the silhouette legible from day one.

### Other possible pins

- Reach Electrical grade 3.
- Save for the next hull.
- Finish a contract at Kettle Reach.
- Supply Blue Finch.
- Follow the next arrival of Molly's Folly.
- Meet the crew at Brassmoor.

These are examples for the eventual systems. V1 only needs to offer goals for which it has real data.

Tap the whole strip to open a short personal sheet. Show the pinned item, its details and a `CHANGE PIN` action. When goals become numerous, support pinning directly from the relevant quest, ship or market screen.

**One pin on home.** A second pin starts turning this into a task list.

Don't silently replace my goal with whatever the game considers important today. On completion, stamp it `DONE` or `READY` and let me decide what takes its place.

I'd move the current rested sentence out of the tug strip. Rested status affects work, so put a small rested indicator on the work control and explain the benefit in the work sheet.

---

## 9. Making it feel like an MMO before it's one

The strongest asset for this is already in `world.gd`.

The ships have names, owners, timetables, routes, dwell periods, individual crew slots and deterministic NPC signing times. Everybody looking at the same galaxy clock can agree where a ship is.

Use that relentlessly.

### Make the scene and the board tell the same story

Imagine the following sequence.

1. The board says *Magpie due in 3m*.
2. A distant salvage vessel approaches the ring.
3. A docking lamp comes on.
4. Magpie appears in the lower berth.
5. A job becomes available on Magpie.
6. A worker crosses the concourse and disappears down the access stairs.
7. One of Magpie's open positions fills.
8. Later, its clamp opens and it leaves.

The player hasn't touched anything. Something has happened anyway.

That is worth considerably more to the MMO feeling than a dozen invented chat messages.

We don't need to implement the whole sequence at once. The first good version can be a hull change, a lamp, one walking character and a board update driven from the same event.

### Give the other people continuity

`port.gd` currently seeds appearances from the port and adds a figure at each predefined foot position. That's a reasonable first pass at populating a room. It also means the inhabitants are essentially part of the furniture.

I'd separate them into:

- **Residents** — the same counter attendant, mechanic or stallholder each time.
- **Travellers** — drawn from the manifests and actual traffic.
- **The player** — with their persistent appearance and a strong staging position.

A named NPC such as Pip should look like Pip at the counter, walking to the dock and later standing in the workshop aboard.

Eventually these identities need stable crew IDs. The current NPC name pool is small enough that an appearance keyed solely by display name will create accidental twins across the fleet.

Keep the little human behaviours. Someone sits with a cup. A porter pauses under a light. A mechanic steps away from a cabinet. Avoid synchronized idle movement.

### Give the radio a quiet voice

I prefer a stationary dispatch line to a scrolling ticker.

Good:

- `Magpie due in 3m`
- `Grey Tern docked`
- `2 berths on Lantern`
- `Pip joined Slow Wick`

Use actual events and crew data. A message about a grade increase should wait until that event exists in the simulation.

Hold a notice long enough to read it. Replace it on a meaningful event or a slow rotation. Keep a small accessible history in Comms.

When there is a real unread crew message, the radio lamp lights and that message takes precedence over ambient traffic.

Don't simulate real players chatting. Let the NPCs be NPCs and the port be alive on its own terms.

---

## 10. What a returning player should see

**The place they are now, the most consequential thing that happened, and something they can do immediately.**

I wouldn't open a modal headed *While you were away*.

A modal makes opening the game into a small administrative chore. It also covers the illustration we've spent all this effort making.

### Returning after a completed voyage

Suppose I signed on to Bucket of Bolts in Brassmoor and closed the app.

I reopen it to the quieter, warmer light of Kettle Reach. My character is on the platform. The credit counter has changed. There's a freshly stamped dispatch on the board.

```text
ARRIVED · KETTLE REACH
Bucket of Bolts       +38 CR
```

The pinned tug total reflects the payment. The work control is immediately available.

The notice temporarily occupies the contextual row or the additional traffic area. Tapping it opens the voyage receipt. Once seen, it goes into the log and the normal row returns.

That makes the passage of time visible in the world itself.

### Returning during a voyage

Show the actual workshop with the current route progress and time remaining.

```text
Grey Tern → Brassmoor
Underway · 4m left
```

Offer work aboard. If another crew member signed on while I was away, let me see them at their station.

### Returning to the same port

Show the current traffic and available work. If I'm fully rested, the work control tells me. If my pinned goal completed, the ticket tells me.

If nothing personally significant happened, don't manufacture a recap.

### Priority of personal notices

1. A completed journey, payment or forced change of location.
2. An owned vessel requiring intervention.
3. A direct crew message.
4. A completed pinned goal.
5. Ordinary port traffic.

Keep the home presentation to one important item. Preserve the rest in a readable log.

The current world clock can reconstruct ship positions after a long absence. It can't, by itself, establish which payments or messages the player has already seen. For this feature I'd persist a small personal event history with stable identifiers and a last-seen marker. Show receipts for settled transactions. Don't infer earnings from elapsed time and a ship's nominal wage.

---

## 11. Sheets, navigation and future destinations

I'd use the existing `StationSheet` as the starting interaction pattern for small, reversible decisions. The screened painting behind it is exactly the right instinct.

| Destination | Interaction |
|---|---|
| Work | Bottom sheet with shifts, berths and underway jobs |
| Featured shift | Direct play when safe to do so |
| Featured berth | Sign aboard with destination and commitment visible |
| Docks | Harbour sheet with ships here, due in and departing |
| Cantina | Local people, notices and social activity |
| Comms | Full-height conversation or channel view |
| Market | Price list sheet, expanding to a full screen for trading |
| Chart | Full-screen map |
| Player | Locker and appearance view |
| Pinned ticket | Small goal sheet |
| Owned ship | Manifest with supplies, crew and orders |
| Fleet | Full-height ship list |

For the work sheet, I'd put the useful choices at the top and make the rest scroll. The existing station sheet limits how many offers it displays according to viewport height. That's reasonable for a quick recommendation. A control labelled `ALL WORK` needs somewhere to reach the remainder.

The chart and conversations should remember where the player came from. Closing them should return to the same physical location, unless the world has genuinely moved on during the visit.

### What to do about unfinished features

Paint a market. Put crates and a clerk there. If prices exist, let the clerk show them.

If the market doesn't do anything yet, leave it as scenery until it does. The same goes for the cantina and the shipyard.

A partially implemented MMO can still look like a complete little world. An interface full of disabled destinations makes the player assess its development status every time they log in.

---

## 12. Visual treatment

The art-direction documents already contain a strong answer. I'd apply v2's palette and hierarchy, the useful pixel discipline from v1, and the newer character proportions.

### The port

- `NIGHT`, `DUSK`, `SLATE` and `STEEL` for the cold structure.
- `PLUM`, `MAUVE`, `COPPER` and `APRICOT` for the warm counter.
- Stronger colour contrast on people than on distant architecture.
- Large unbroken areas of exterior darkness.
- Thin, deliberate highlights on load-bearing beams.
- One or two bright lamp cores.

Brassmoor gets its ring, clock and busy working dock. Kettle Reach gets a vast exterior, one warm room and enough quiet to hear the ventilation.

### The machine

- A dark green enamel surround, around 4 px deep at its thickest.
- Recessed navy working surface.
- Cream text and tabular brass numbers.
- One substantial raised brass primary control with a 2 px underside.
- A thinner, darker secondary control beside it.
- Flat contextual rows divided by a single rule.
- Wear concentrated around the work lever and ticket clip.
- A speaker grille and an amber lamp for Comms.

I wouldn't make the entire primary button a bright yellow slab. It will overpower the port. A dark enamel face with a substantial brass handle and a high-contrast label is plenty.

Use the 7 × 9 station capitals for permanent mechanical lettering and the 5 × 7 working alphabet for names, prices and ordinary information. Keep important values readable against a quiet surface.

The screenshot currently gives a great many edges similar weight. Squint at the new screen and I want three things to survive — a warm place, a person and a control worth pressing.

---

## 13. What I'd actually build first

I wouldn't start by implementing seven destination sheets.

### Pass 1 — prove the front page

- Draw one 180 × 160 Brassmoor with the 12 × 20 characters.
- Give it an additional 32 pixels of authored exterior for taller phones.
- Build the pinned tug ticket.
- Build the work control with one real dockside offer.
- Preserve a directly accessible berth and the complete work list.
- Add the radio and chart controls where supported.
- Use actual upcoming arrivals in the available space.

At this point we can put the thing on a phone and judge whether the game is inviting.

### Pass 2 — prove the world

- Drive the lower berth hull from `World.ship_at()`.
- Connect one scheduled NPC sign-on to visible movement.
- Add a proper arrival receipt.
- Give Kettle Reach a dramatically different composition.
- Make the docks and character tappable.

If we get these right, we have a convincing home even before a human multiplayer connection exists.

### Pass 3 — prove the layout survives ownership

Mock actual player states with one ship, four ships, a ship elsewhere and an urgent supply problem.

Use the contextual row and a manifest. Test whether the screen still feels like home to a working hand who happens to own something.

Only then would I consider a user-selectable primary control, expanded fleet dashboard or additional permanent navigation.

---

## 14. Acceptance tests

I'd put the following in front of the next playable build.

- **The stranger test.** Hand someone the phone and ask them to start earning money. They should find the direct shift without an explanation.
- **The second job test.** Ask them to find a ship to Kettle Reach. They should understand that signing aboard and working a dockside shift are different commitments.
- **The place test.** Cover the port name. Brassmoor and Kettle Reach should be unmistakable.
- **The character test.** Ask which person is theirs. Then change their jacket and see whether they can recognize themselves aboard.
- **The quiet port test.** Remove every dockside offer and every available berth. The screen should still feel intentional and provide accurate information.
- **The moving world test.** Leave the screen open through a departure. The painting, offers, countdowns and radio should agree.
- **The thumb test.** Hit Cantina, Docks, Market and the player on an actual phone. No precision tapping or accidental neighbours.
- **The owner test.** Find out which of four ships needs supplies without swiping through four individual cards.
- **The return test.** Close the app aboard and reopen after arrival. Within a glance, identify the new port, what was earned and what to do next.
- **The size test.** Run at both 180 × 320 and approximately 195 × 422 with safe insets. No clipped rows, stretched people or miniature controls.
- **The greyscale test.** Find the primary action with colour removed. Find the player with the lettering hidden.

---

## Final recommendation

Claude's strongest idea is that opening Spacehands should feel like arriving somewhere. I'd protect that idea quite fiercely. Give the port its space, its warm rooms, its ridiculous industrial clock and its little people with places to be.

I'd be equally protective of the player's time.

Let them visit the cantina because they're curious about who's there. Let them inspect a ship because they saw it come in. Let them go straight to work because they've got three minutes before their train arrives.

The best version of this screen will have a particularly satisfying moment a few hours into the game. A ship comes into view below the platform. The player recognizes its patched hull, sees its name appear on the board and knows what sort of job it usually offers.

Eventually, one of those ships will be theirs.

That's the home screen I'd build.