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
## Codex round 3 (top-down NAV and SHIP, after Tim's answers)

**I’d commit to top-down NAV and SHIP, side-on DECK.** This gives Spacehands two distinct pleasures: owning a beautiful, recognisable spaceship and working inside a wonderfully inhabited machine. Trying to reconcile those two geometrically was constraining both.

The biggest opportunity is that **the exterior and interior can now share an exact silhouette.** Watching the roof come off your own ship could become a signature moment.

## 1. What gets harder

**Light.** Keep the v3 ten-o’clock key in all three views. Top-down hulls need substantial bevels, raised armour plates, recessed machinery, overlapping structures and cast shadows down-right. Give exposed room walls a visible 2–3 px thickness. Otherwise SHIP will look like a coloured floor plan. Keep the Spacehands 96 material ramps and warm working pools.

**The room reacts.** Every puzzle should have three authored consequences driven by the same state. Electrical restores cabinet lamps and workshop lighting on DECK, illuminates successive sections of the electrical bay on SHIP, and brings banks of running lights alive on NAV. Engines could restore piston motion, turbine rotation and exhaust length respectively. These changes should read without consulting an instrument.

**Crew.** I’d introduce a dedicated overhead crew vocabulary.

| | Hand | Robot |
|---|---|---|
| Footprint | 5×6 px | 5×5 px |
| Silhouette | Round head, shoulders, separate arms | Square housing, projecting clamps |
| Identity | Hair/hat and actual workwear colours | Steel casing, bright horizontal lens |
| Motion | Reaches, turns, shifts weight | Mechanical rotation, reciprocating tool |

Give yourself a GOLD locator. Test everything in greyscale at 1×. At this size, recognising a worker’s role and whether they’re human matters more than recognising their face.

Between shifts, show the hand still at the machine and the robot waiting alongside. After ten seconds idle, exchange their positions. That little simulation explains the employment model beautifully.

**Engagements.** Reserve lateral space. A rock occupies the right edge, with a physical connection to the appropriate fitted equipment. An opposing ship appears alongside during combat. Slow or stop the background drift when appropriate. NAV shows the whole encounter; SHIP shows its relationship to the working rooms.

**Finding your room.** Give every room a persistent identity, e.g. `Electrical 02`, a distinctive machine and a material accent shared with its DECK painting. Selecting its roster row highlights the room and opens its side-on workshop. Preserve that selection across distances. No invented correspondence between doors or furniture positions.

**Transitions.** NAV → SHIP gets a four-to-six-frame mechanical roof withdrawal. SHIP → DECK briefly frames the selected room, then cuts to the painting. Avoid interpolating between projections or fractional pixel scales.

## 2. Hull families

I’d target **six families × four sizes = 24 authored hulls**, initially producing three families at two sizes.

| Family | Defining silhouette |
|---|---|
| Foundry | Broad shoulders, blunt bow, enormous paired engine bells |
| Prospector | Open forked bow, exposed spine, asymmetric industrial arms |
| Merchant | Narrow central keel with detachable rectangular cargo pods |
| Packet | Swept fins, needle nose, long uninterrupted fuselage |
| Grandliner | Rounded bow, terraced oval decks, observation blisters |
| Yardbuilt | Offset bridge, mismatched engines, exposed trusses and outriggers |

At 180 px portrait width:

| Size | NAV length | SHIP length |
|---|---:|---:|
| Skiff | 32 | 72 |
| Cutter | 48 | 104 |
| Frigate | 72 | 144 |
| Capital | 104 | 192 |

Cap normal SHIP beam around 116 px, leaving 32 px either side. Author a smaller exterior rendition from the same design. Preserve the family’s signature negative space at every size.

Each hull supplies an interior mask with 16×16 px fitting cells, fixed structural elements and exterior attachment points. Electrical might occupy 1×1, engines 2×2, cargo 2×1. Larger installations combine cells into distinctive rooms. Empty fittings reveal plating, conduits and storage. Exterior pods and machinery should reflect actual fittings wherever visible.

The Starbound-quality test is whether you’d want a particular ship **before learning its statistics**.

## 3. Encounter sampling

Have the server detect genuine crossings of voyage positions on a shared lane coordinate. For a rolling ten-minute crossing rate of *r* ships per minute, accept each crossing with probability `min(0.25, 0.12 / sqrt(r))`, using a stable hash of the two voyage IDs and crossing event. At 1, 10 and 100 crossings/minute that yields roughly 0.12, 0.38 and 1.2 candidates/minute. Enforce a further 180-second cooldown per observing ship, discard suppressed candidates, and display accepted encounters for 6–12 seconds. Everyone aboard sees the same actual fitted hull and livery. Overtakers move upward, slower ships slip downward, oncoming ships pass quickly downward using separately authored south-facing artwork. No synthetic encounters, backlog, counters or scanning.

## 4. Where I’d push back

- **NAV access.** Keep course and orders strictly captain/owner. I’d still let hands watch the exterior voyage. Otherwise most players aboard robot-captained ships rarely enjoy the most expensive ship artwork.
- **Short puzzle windows.** Vertical ships fundamentally conflict with a 56 px-high window. Show a deliberate crop centred on the working bay, with the smaller one-line band. Never squash the whole plan into it.
- **Capital ships.** Eventually SHIP needs a whole-hull locator and a readable selected section. Hundreds of individually drawn workers cannot survive the resolution.

I’d prototype the forked Prospector first. If it looks desirable closed, understandable open, and unmistakably the same workplace when you enter Electrical, the architecture works.

# Round 4: the Foundry tug from its blueprint

## Art direction verdict

**The blueprint recipe works.** The geometry is coherent, the scale changes are convincing, and the helm already feels like somewhere aboard that particular ship. The remaining gap to Starbound is chiefly in construction, material richness and evidence of occupation. The ship looks designed, but it doesn't yet look like somebody built it, maintained it and lived in it for twenty years.

All measurements below are native pixels, using the Spacehands 96 palette.

## Six fixes, ranked by impact

**1. DECK helm — build a proper captain’s workstation.**  
The long console is a flat fascia with five nearly identical cyan rectangles. This should be the hero prop of the entire painting. Build a 42×28 px pilot station with a raised 14×10 navigation display, a recessed radar dial, paired throttle handles, a 4 px sloping keyboard plane, a bolted pedestal and a cable disappearing into the floor. Give the casing a bright upper bevel, 1 px recessed seams and a 3 px underside shadow. Leave the captain’s silhouette clear.

**2. SHIP exterior and Docks — make the hull recognisably a tug.**  
The taper is attractive but generic. Enlarge the tiny bow pusher into a 5×18 px transverse industrial bumper, with two exposed 6×3 hydraulic arms, dark rubber contact pads and alternating MUSTARD/SOOT markings. Add a substantial towing bitt between the engines. Encode these in the blueprint and preserve the bumper as a distinct 2×9 shape at NAV size.

**3. SHIP exterior — give the plating a construction history.**  
The broad orange fields and evenly spaced vertical divisions read like painted stripes. Break them into unequal overlapping plates, approximately 12–24 px across. Pair selected 1 px dark seams with short BRASS highlights. Add recessed fasteners at load-bearing corners, a mismatched 9×6 repair patch, two chipped edges around the collar and soot trailing forward from the engine mounts. Concentrate wear where hands and machinery touch.

**4. SHIP roof-off — make every room identifiable without its number.**  
The engine room is conspicuously empty, and the central rooms dissolve into similarly dark squares. Give engineering two 12×7 ribbed drive housings connected to the bells by 3 px pipes. Give cargo a strapped crate, bunks a pale pillow and folded blanket, galley a bright-rimmed sink, workshop a copper coil. Reserve the centre aisle for movement. Quiet the floor grid by one value step.

**5. DECK helm — replace repetition with evidence of a working crew.**  
The left doorway is a black rectangle and the surrounding wall feels unclaimed. Add a 2 px recessed door track, segmented pressure seal, inset latch and striped sill. Hang a 7×10 headset from the adjacent rib, tuck a folded chart under a console clip and put a 4×5 enamel mug beside the throttles. One crooked attachment will do more for character than another row of rivets.

**6. DECK helm — make light interact with materials.**  
The amber pools currently sit on the painting like coloured discs. Let the warm bands follow the rib faces and porthole rim. Pick out the captain’s upper-left helmet edge in CREAM, add a 1–2 px cyan reflection beneath the active console screen and deepen the shadow beneath the desk. Preserve the cool recesses between lamps.

## Do the views agree?

**Yes on architecture, partially on identity.** The twin drives, falling roofline, forward glass and helm porthole establish continuity. Carry the exterior’s orange industrial trim and hazard language into the helm.

**The Foundry silhouette isn't distinctive enough yet.** In solid black it could be a courier. The oversized pusher and towing hardware should make its occupation legible even at NAV scale.

**Keep the sweeping helm ceiling and triangular starfield window.** That is the strongest payoff of the entire blueprint approach. You can feel the hull closing around the crew.