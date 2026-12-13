# Codex's takes on ship views (13 Dec 2026)

Design doc for review: https://claude.ai/artifact/HghBf5PvK2pxT5dj3q483b (not yet approved). Mockups: docs/art/ship-views, generator: tools/art_src/mock_ship_views/frames.py.

## Claude's independent take
- Three discrete levels, a band of three buttons like venues: OUTSIDE · SHIP · DECK (local names optional). Discrete, integer-scaled; pinch as a shortcut only.
- OUTSIDE = where she is going. Actions: route/ETA, orders (read-only for hands on robot ships, "Owner's orders: haul to Kettle Reach"; editable only for owner/captain), Chart, hail nearby ships.
- SHIP = the whole ship as a cutaway, rooms as cells, people as specks, engagement objects at the edges (rock being mined, enemy alongside). Counter = the full status console as a roster: each system row is health + who holds it. That merges status and who's working: the system row IS the duty seat.
- DECK = your room at 30 px scale, your station, WORK, the people beside you.
- Above a puzzle: default DECK (the room reacts to the puzzle). Small chip to cycle. Each view declares a focus line and a minimum band; at 64 px: deck crop or the cutaway (wide-short fits well) or outside (ship + streaks). Console "tick" (8 px) always rides on the band.
- MMO: draw at most 3 other ships, priority engaged > fleet/friends > nearest on lane; rest as edge chevrons with counts by kind; deterministic per window from server.
- Console: three sizes from one data model: TICK 8 px (icons + state colour), STRIP 16 px (icon, 4-seg bar, robot/hand mark, big speed), BOARD rows 10 px (name, bar, %, who). Fixed 22-px cells, systems come from the ship's fit list, wrap/scroll when > 7.
- Ship variety (Tim, added): cutaway assembled from a ship's module grid, not painted per ship; outside silhouette per hull; console from fit list.

## Codex round 1 (independent)

I’d give every ship three views called **Lane · Ship · Deck**. They’re three ways of looking at the same voyage, available whether you’re a hired electrician or the captain.

The experience I want is that you can spend a quiet minute watching the stars go by, look inside to see why the ship is slowing down, then find yourself standing beside the machinery you can do something about.

## 1. The three views

### LANE — Where are we going?

Your ship is a recognisable little silhouette, roughly 32–48 px long, travelling to the right. The camera travels with it. Stars drift past at different depths. Brassmoor’s enormous ring recedes behind you after departure. Eventually the lights of Kettle Reach appear ahead.

Most of a crossing should feel wonderfully empty. A passing freighter is an event.

The instruments beneath the painting show the route, distance travelled, estimated arrival, speed and your fare so far. Below that, a short traffic report and **Chart** button. The ship’s log belongs here too.

Anyone can inspect the route. Someone with command privileges gets **Set Course** and, eventually, orders such as patrol or return to port. A hired hand gets a useful travel screen without being offered a wheel they cannot turn.

### SHIP — How are we doing?

A side-on cutaway, approximately 120–144 px long on a small vessel. Keep enough space beyond the bow for whatever the ship is immediately interacting with. A mining arm reaches into an asteroid. A tug trails its tow. An opposing vessel occupies the far edge during combat.

Inside, little figures work at recognisable machines. Use the existing 3×6 speck vocabulary for people, with a gold pip for you. Give station robots a distinctly different silhouette. Movement represents actual changes of assignment or activity.

The main instrument here is a **systems roster**. Every row answers three questions together.

```text
 ELECTRICAL   71%   You       >
 ENGINES      10%   Robot     >
 HELM         10%   Robot     >
```

A row opens the station sheet, including individual seats on larger ships. From there you can take an eligible robot’s place, inspect the shift terms or see who is working.

This is my resolution of the status-versus-people question. **Put the worker beside the output everywhere there’s room to name them.** A robot can be tending a highly charged station because somebody just finished a good shift. That’s interesting information about the crew’s contribution.

### DECK — What can I do?

The current workshop, with full-size 32×40 crew, warm pools of light and your character at the cabinet. This is where I want players to recognise their own hat, their crewmate’s overalls and the little robot waiting beside the bench.

Below it, lead with your station, grade, shift pay, rested description and a large **Start Shift** lever. Follow with other available work and occupied seats. Selecting another station previews its room and terms before committing. Keep **Step Ashore** available while docked.

Deck is the default on signing aboard. A returning player resumes their last view on that voyage.

## 2. Getting around on a phone

Borrow the outpost’s 24 px button band, including its pressed state and painted backing. At 180 px, use three 56×20 buttons with 3 px gaps and 3 px outer margins.

```text
[  LANE  ] [  SHIP  ] [  DECK  ]
```

One tap goes directly to any distance. Paintings remain untappable. No pinch gesture, mandatory walking or swipe navigation competing with Shunt.

Outside a puzzle, give the bottom counter the same 160 px allocation as port. The painting and its band take the remainder. Put the compact ship console immediately below the band on all three screens.

Changing distance should feel instantaneous. A short mechanical click and the new button settling into its frame are sufficient. Preserve the selected station across views.

## 3. Above the puzzle

Electrical owns its 256 px. I would protect that boundary absolutely. The space above it is a live window with a **separate presentation for very short heights**.

| Available height | Composition |
|---|---|
| **64 px** | 44 px picture + 20 px compact view band |
| **~100 px** | 76 px picture + 24 px standard band |
| **~166 px** | 142 px picture + 24 px standard band |

At 64 px, use three full-width 60×20 hit areas. Put a small speed plate in the picture’s upper-left corner. At 100 px and above, add the compact console over a reserved quiet strip at the top of the picture.

Each painting needs a deliberate minimum composition.

- **Lane:** Keep the hull, exhaust, travel direction and approaching landmark on one horizontal axis. Extra height adds distant traffic and the scale of the destination.
- **Ship:** Draw a dedicated small cutaway with one readable working deck, your gold pip and the current external operation. Additional height reveals the upper decks and more of the encounter.
- **Deck:** At minimum height, frame workshop rows 52–95, retaining the tallest hat, working hands, feet at 91 and contact shadow. Taller windows restore the floor lip, ceiling and bunks. The existing bottom-anchored crop needs adjustment here.

Paint with the existing 216 px width, integer coordinates and Spacehands 96 ramps. No fractional camera scaling. Test every minimum composition in greyscale, lit and dark.

Default to Deck for the first shift. Remember subsequent puzzle-view choices separately from the main aboard view. Electrical’s restoration of light should remain visible at all distances, from the cabinet to the cutaway’s electrical bay to a row of windows coming alive on the hull.

View changes never pause the clock or open management sheets. For puzzles with no spare height, omit the window entirely and restore it on the ready screen and report. Don’t steal playing space.

## 4. A busy lane without a traffic jam

Define a neighbourhood as ships on the same lane within 5% of its length in either direction, using a shared lane coordinate regardless of heading.

Every five seconds of server time, select up to three other vessels:

1. The nearest approaching vessel travelling the opposite way.
2. The nearest vessel travelling your way.
3. The nearest remaining vessel.

Break ties by stable ship ID. Reserve the first slot for a ship explicitly interacting with yours, if applicable. Compute membership from the shared voyage snapshot and interpolate movement from authoritative positions. Assign depth tracks deterministically.

The Lane counter summarises everyone remaining, grouped by hull class and direction.

```text
NEARBY       WITH US    ONCOMING
Freighters      12          4
Tugs             3          7
```

On the shortest puzzle window, show at most one passing ship from that same selection. Empty lanes stay empty. No decorative vessels masquerading as traffic.

## 5. The ship console

I’d build one instrument with three sizes.

**Compact — 172×18 px**, centred with 4 px margins. Five fixed cells, widths 36 / 34 / 34 / 34 / 34.

```text
  ×5.6    HULL    ELEC    ENG     WPN
  >>>     ▰▰▰▰    ▰▰▰·    ▰···    –––
```

Use a 7 px label or numeral line, a 4 px segmented gauge beneath, 1 px separators and a dark enamel backing. Speed always gets a number. Hull measures integrity. Electrical and Engines measure output. Weapons eventually measures readiness. Don’t invent values for unimplemented systems.

**Micro — 36×12 px.** Speed alone, with a persistent fault glyph when a genuine fault exists. Docked ships show a mooring symbol instead of implying motion.

**Expanded — 172 px wide, 20 px per row.** The Ship roster adds exact percentages, names, seat counts and station access. Its header explains the speed multiple against robot pace. Docked, it shows projected departure speed because boosts hold at the berth.

Use warm highlights for working systems, cool recessed shapes for systems needing attention, and a broken gauge plus `!` for actual failure. A healthy robot running at 10% is ordinary operation. Never paint it as an emergency.

As systems multiply, keep speed and hull fixed. Reserve two cells for the most relevant systems for the current activity and the fifth for an overflow count with a fault indicator. Change that arrangement only at activity boundaries. The expanded roster always lists everything.

## 6. Where I’d push back

**Three distances needn’t mean three increasingly detailed dashboards.** Lane should have permission to be quiet. Deck should have permission to be personal. Ship carries the analytical weight.

I’d also resist making walking a prerequisite for work. Teleporting aboard and relieving a robot is already a strong fiction. Let the character walk a few steps as a consequence of choosing work.

Finally, I’d prototype the 44 px picture first. If it feels like a cramped status strip, I’d sacrifice the persistent puzzle band before sacrificing the character’s face or the puzzle board.

## 7. Open questions

- Does a hand retain a seat between shifts, and how should a resting hand appear beside a working robot?
- Can ordinary crew suggest a destination or vote on an order?
- When a ship grows beyond a readable cutaway, should Ship show selected decks or a schematic of the whole vessel?
- Which future faults genuinely require interrupting a timed shift?
- How much of another ship’s crew and cargo should passing players be able to discover?

My first playable test would be one tug, one crossing, Electrical, and a single real passing ship. The test is whether a new hand can tell **where we’re going, who’s keeping us moving, and what my last shift changed** without opening a help sheet.
## Codex round 2 (after reading Claude's take)

Tim’s point about ship variety changes my thinking more than anything else. We should design the three views around **what remains meaningful at every ship size**, from a one-person salvage tug to a capital ship carrying hundreds of hands.

I think Claude and I are converging on a good foundation.

## Where I’d change my mind

**OUTSIDE · SHIP · DECK wins.** Claude is right about Lane. Imagine sitting beside an asteroid for twenty minutes, watching the cutters work. Outside is exactly where I’d want to go to see that. The names also form a pleasing progression from the surrounding world into your immediate workplace.

**I’d surrender the permanent button band at 64 px.** My original proposal spent nearly a third of the available height on navigation. Having considered the variety of ships we’ll need to accommodate, those twelve recovered pixels are valuable.

| Height | Picture | Navigation | Console |
|---|---:|---:|---:|
| 64 px | 56 | Overlaid chip | 8 |
| 100 px | 70 | 14 | 16 |
| 166 px | 126 | 24 | 16 |

I’d give the three-pip chip an invisible 24×20 hit area. During a puzzle, cycling is acceptable. Outside puzzles, I still want three directly accessible buttons.

**Claude’s compact console is more promising than mine.** The little worker marks are particularly good. Watching a slate robot give way to a cream hand, followed by the engine gauge climbing, tells a lovely little multiplayer story without opening anything.

I’d adopt the icons, retain text labels in the expanded roster, and introduce each icon beside its name when the player first encounters that station. Give robots and hands different shapes as well as colours.

**Fleet and friends deserve traffic priority.** Seeing somebody you know pass by is worth considerably more than seeing the mathematically nearest freighter.

## Where I’d hold my ground

I’d keep the picture relatively free of traffic furniture. A dozen directional chevrons and counts could turn a beautiful quiet crossing into a radar display. Give me one aggregated indicator per occupied edge when traffic exceeds capacity, and put the detailed accounting in the Outside counter.

I’d also retain **stable console positions**. An electrician should learn where to glance during Shunt. A newly damaged engine shouldn't cause three other gauges to shuffle sideways.

And I want to preserve the distinction between **system performance and system health**. Engines producing 10% under robot supervision may be in immaculate condition. That distinction matters enormously once damage and repairs arrive.

## How I’d accommodate ship variety

I’d give every hull three related visual representations.

### OUTSIDE — The authored silhouette

Every hull deserves its own exterior artwork. This is where the shipbuilders get to express themselves.

A skeletal mining rig, a round passenger liner and a long naval carrier should look fundamentally different. Allow discrete exterior sprite sizes, perhaps 32, 48, 72 and 112 px long, with authored attachment points for exhaust, running lights, tow lines and working equipment.

Compress the differences in physical scale. A capital ship can feel enormous through its density of windows, slow movement and tiny attending craft.

### SHIP — The assembled interior

I agree with Claude’s module grid, with one important qualification. **The hull should dictate the grid’s usable footprint.** Otherwise every spaceship risks becoming a rectangular apartment building wearing a different nose.

Give each hull an authored shell, interior mask and module locations. Populate those locations from its actual fit.

| Vessel | Ship presentation |
|---|---|
| Tug | Entire interior, individual machines and workers |
| Freighter | Multiple decks, recognisable rooms and crew specks |
| Capital ship | Whole-hull schematic with highlighted section and enlarged local deck |

On a capital ship, selecting Engineering in the roster highlights its location in the whole hull and brings its section into the local cutaway. The gold player marker remains visible in the overview.

That gives us a way to explore enormous vessels without introducing a fourth distance.

### DECK — The human scale

This is the invariant. Your character stays 32×40 whether employed aboard a fishing boat or an imperial flagship.

Build reusable workshops with hull-family variations in walls, windows, structural ribs, machinery housings, lighting and clutter. A wealthy liner’s electrical room and a battered tug’s electrical room can share a puzzle while feeling like entirely different places to work.

### Console — Systems first, seats underneath

A capital ship with twenty electricians should still have one Electrical gauge. Its expanded row might read:

```text
ELEC   ▰▰▰▰·   78%   14/20 hands  >
```

Opening it reveals individual stations and workers. The compact mark can indicate you, human staffing, mixed staffing or automation. Keep speed and hull pinned, reserve space for overflow, and derive the remaining cells from the ship’s fit and current activity.

## What I’d prototype next

I’d now draw **three ships before implementing the view system**. A tiny asymmetric tug, a broad industrial miner and an absurdly large passenger liner. Mock up all three distances at both 64 px and full height.

If the tug feels intimate, the miner feels purposeful and the liner feels enormous, while I can find my electrical cabinet equally easily aboard all three, we’ve got the right design.