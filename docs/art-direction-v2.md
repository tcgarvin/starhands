# Spacehands art direction v2: the inhabited machine

Written by Codex (13 Dec 2026) after generating five style explorations (switchboard, celestial railway, night shift, cutaway ship, paperback); Claude and Codex picked a blend of A (diegetic enamel machine), D (cutaway rooms) and C (night-shift lighting). Supersedes the look in art-direction.md; its pixel rules still hold. Palette: Spacehands 40 in game/core/palette.gd. Art generators: tools/art_src/.


**My recommendation is A’s physical machinery, D’s inhabited ship, and a little of C’s lighting.** Keep the tiny people. Make the machines big, tactile and beautifully maintained by people who are just barely keeping them running.

I think Tim’s diagnosis is fair. I also think the existing build is closer to something distinctive than the screenshots suggest. The palette is quite good, the character proportions are charming, and the fundamental puzzle is visually understandable. The biggest opportunity is how we compose the screen and describe the world through materials.

All five explorations were generated with the built-in image generation tool and saved as portrait PNGs, verified at 941 × 1672 pixels. The [generation prompts](</private/tmp/claude-501/s/731268004801/scratchpad/styles/prompts.md>) are saved alongside them. No repository files were edited.

These are **concept paintings for pixel-art production**. They contain more colours, finer detail and less consistent pixel grids than the eventual game should. Treat the compositions, shapes and lighting as references for hand-authored assets.

---

# 1. The explorations

## A — The switchboard

[Open style-a.png](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-a.png>)

![Diegetic console](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-a.png>)

This is the one that most immediately makes me want to touch the game.

The electrical components look like objects that can be pulled out, dropped on the floor, and reluctantly purchased from a replacement-parts dealer. The chipped enamel makes me wonder how old this particular ship is. The little pieces of tape imply that somebody has already tried to fix it.

That is exactly the kind of incidental storytelling Spacehands needs.

### What works

- The puzzle has a physical reason to occupy most of the screen.
- The dark recesses give the coloured pieces tremendous clarity.
- The two meters look like instruments.
- The module in hand has a natural home in the machine.
- The surrounding copper wire gives the composition a continuous visual rhythm.

The green enamel is a particularly important discovery. Our existing palette makes almost every large surface navy. A painted machine against a navy ship gives us a much more interesting material hierarchy.

### What I would change

The gloves are delightful in an illustration, but costly in the game. They introduce another scale of character art, raise questions about character customization, and occupy valuable space near the player's actual fingers.

I would keep a physical insertion tray and lose the permanent gloves. Perhaps a glove appears for three frames during the initial tutorial.

The generated surface also has far too much random wear. Five well-placed chips can tell the same story.

### Production at 180 × 320

Very achievable. The primary machine could be assembled from a nine-slice chassis, four corner pieces, a few cable sprites and a handful of bespoke wear marks.

The difficult part is giving each of the seven components convincing volume inside approximately 16 × 16 pixels. That is worth investing in.

### Scaling across the game

**Excellent.** Every station can be a different machine built by the same universe.

| Station | Material identity |
|---|---|
| Electrical | Enamel, copper, ceramic insulators |
| Navigation | Dark glass, brass rings, engraved bearing marks |
| Engineering | Oil-black steel, pistons, pressure gauges |
| Cargo | Yellow paint, stamped numbers, rubber bumpers |
| Communications | Bakelite switches, fabric speaker grilles, amber lamps |
| Galley | Cream enamel, stainless steel, battered cookware |

Ship identity comes from paint, repair history, fittings and personal objects. The puzzle rules and interaction conventions can stay consistent.

**Verdict — strongest foundation for the actual play experience.**

---

## B — The celestial railway

[Open style-b.png](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-b.png>)

![Late SNES JRPG ornate](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-b.png>)

This is the romantic version of Spacehands. It makes space travel feel like something worth saving up for.

The best part is the little observatory above the puzzle. The window, warm sky, coffee, sleeping cat and distant ship collectively communicate a reason to live in this world.

### What works

- Exceptional sense of occasion.
- The purple shadows and warm gold establish a strong colour identity.
- The scene above the interface gives the screen a destination and time of day.
- The decorative hardware suggests a culture with traditions and craftsmanship.

There is a very appealing game here about travelling between beautiful places, collecting curios and getting to know their inhabitants.

### What I would change

The electrical station looks remarkably expensive for the *Bucket of Bolts*.

Every corner, meter, frame and button has been given an ornament. Once everything is special, very little holds the eye. It also risks shifting the premise toward aristocratic fantasy when our character is a casual labourer looking for a berth.

I'd save much of this treatment for an actual luxury liner, a beautiful old passenger terminal, or the first ship the player owns.

### Production at 180 × 320

The general approach is feasible. The illustrated density is extremely expensive.

An astrolabe like the one in the lower corner would consume a considerable proportion of a 180-pixel-wide screen. The landscape would need to be reduced to a few carefully composed cloud banks, a planetary disc, a dark foreground silhouette and a ship.

At 270 × 480 we could reproduce considerably more of the decorative language, but the additional resolution also increases the amount of artwork we have to supply.

### Scaling across the game

Moderate. Reusable ornamental frames are straightforward. Distinctive painterly vistas for dozens of ports represent a large content commitment.

The best scalable idea here is the **window as a landscape painting**. A single interchangeable vista can completely change the emotional character of an otherwise familiar room.

**Verdict — use this as the aspirational end of the world. Make the player want to get there.**

---

## C — The night shift

[Open style-c.png](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-c.png>)

![Neon cantina](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-c.png>)

This is the one that most successfully captures the social promise of the game.

Two people are having noodles. Somebody else is working. A ship is arriving outside. The room looks like it has been open for eighteen hours and will remain open for another eighteen.

I love the idea that you can play a little puzzle while other people's lives continue around you.

### What works

- The warm room and cold instrument are beautifully separated.
- The composition has an immediate foreground and background.
- The component symbols are extremely economical.
- The seating, hanging sign and blinds establish a specific place with very few ideas.
- The interface feels technologically coherent.

The visual contrast between the warm cantina and the green terminal also creates a nice emotional distinction between being at work and being off duty.

### What I would change

The mint-green grid is almost as prominent as the components. I would reduce it to a dark petrol colour, reserving the bright phosphor for active feedback.

There is also a danger that the game becomes a generic cyberpunk terminal simulator. The warmth and ordinary human activity are essential to this direction.

### Production at 180 × 320

Very achievable.

This is probably the easiest component language to implement by hand. Most of these symbols could be drawn within 13 × 13 pixels using two or three colours.

The atmospheric lighting is also achievable with indexed colours. A bright four-pixel window, a row of orange slats and a dark silhouette can carry much of the effect.

Avoid full-screen scanlines and blurred bloom. They will interfere with the smallest text and the carefully placed pixel shapes.

### Scaling across the game

Excellent for communications, navigation, job boards, trading screens and cantinas. Slightly weaker for physical repair puzzles, where I want to feel the weight of an object.

The same room kit can support dozens of locations through lighting and prop substitutions.

**Verdict — strongest mood reference for ports and social spaces. Borrow its lighting everywhere.**

---

## D — A little ship full of lives

[Open style-d.png](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-d.png>)

![Cutaway ship diorama](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-d.png>)

This is the image that makes me most excited about the MMO.

You can see where the crew sleep. You can see what they're eating. You can see the electrical panel you're repairing and its relationship to the rest of the ship.

It gives the tiny characters a reason to be tiny.

### What works

- The cutaway communicates the scale of the world.
- The player has a visible location aboard a particular vessel.
- The puzzle and the fiction are linked directly.
- The ship becomes a collection of little stories.
- The blue industrial panel is restrained and legible.

The opportunity here goes well beyond visual decoration. Imagine another player climbing the ladder, disappearing into the galley, then returning with a mug while you finish your shift.

Even without direct interaction, that makes the game feel inhabited.

### What I would change

The white magnification triangle is a little diagrammatic. I would use it during the transition into the station, then let the machine settle into the bottom of the cutaway.

Showing the entire ship all the time could become repetitive. It also makes large and small ships difficult to reconcile at a fixed character scale.

I'd usually show the room you're in, a neighbouring room, and a glimpse of the deck above. Reserve the full vessel for boarding, departure and ship management.

### Production at 180 × 320

This is unusually well suited to our existing character dimensions.

A 12-pixel person can stand inside a 22–26-pixel deck. Two decks, structural divisions and a little exterior space fit inside a roughly 60-pixel header.

The challenge is content architecture. Rooms need consistent floors, ceilings, doors and connection points so that they can be combined without drawing each ship from scratch.

### Scaling across the game

Potentially exceptional.

An initial kit of bunks, engine rooms, galleries, airlocks, bridges, galleys and cargo holds can produce many recognizably different vessels.

Ports use the same logic at a larger scale. A port is effectively a neighbourhood of interconnected rooms.

**Verdict — strongest long-term identity for Spacehands as a world.**

---

## E — The paperback

[Open style-e.png](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-e.png>)

![Graphic poster](</private/tmp/claude-501/s/731268004801/scratchpad/styles/style-e.png>)

This one is intentionally far away from the existing direction.

It has immediate graphic confidence. You could recognize it in a small App Store thumbnail. The silhouette against the striped planet is particularly effective.

### What works

- The strongest graphic identity of the five.
- Beautiful use of negative space.
- The component silhouettes are immediately understandable.
- A handful of large shapes establishes the entire setting.
- Typography contributes meaningfully to the composition.

The broad shoulders of the lettering and the hard offset shadows are worth studying.

### What I would change

The very bright field would be tiring for long sessions in the evening. The solitary worker silhouette also makes the universe feel lonelier than the premise suggests.

The graphic treatment loses some of the little material details that make me want to explore a lived-in ship.

I would also remove the Spacehands masthead from ordinary gameplay. It is useful here as a statement of graphic identity, but it consumes too much vertical space.

### Production at 180 × 320

The easiest of the five. It could work at an even lower resolution.

The challenge is design discipline. A limited palette makes every shape, proportion and spacing decision visible. In practice the generated image also stretches the requested eight-colour budget, particularly on the components. A true eight-colour implementation would need to share component colours and rely more heavily on silhouettes.

### Scaling across the game

Very economical. Each port could have its own silhouette, horizon and two accent colours.

I'd be concerned that dozens of flat puzzle screens would start to feel interchangeable. This direction shines most when given space for a single strong illustration.

**Verdict — use it for title screens, recruitment posters, route advertisements, travel transitions and achievement art.**

---

# 2. Comparing the five

These scores are art-direction judgments, with five being strongest. Production economy measures how practical I think each direction is for our particular game.

| Direction | Puzzle clarity | Cozy atmosphere | World identity | Production economy | Long-term variety |
|---|---:|---:|---:|---:|---:|
| A · Switchboard | 5 | 4 | 4 | 4 | 5 |
| B · Celestial railway | 4 | 5 | 4 | 2 | 3 |
| C · Night shift | 5 | 5 | 4 | 5 | 4 |
| D · Cutaway ship | 4 | 5 | 5 | 4 | 5 |
| E · Paperback | 5 | 3 | 5 | 5 | 3 |

My production references would be approximately **50% A, 35% D, 15% C**. B and E become distinct visual registers that the game can occasionally visit.

---

# 3. Why the current build feels like shareware

I looked through `docs/art-direction.md` and `game/core/palette.gd`. There is a considerable gap between the ambitions of the art-direction document and what has made it into the screenshots.

I think the document already understands several of the important principles. Here is where I would push further.

## Everything appears to occupy the same plane

The title, port, puzzle, instructions and progress bars are all rectangles sitting on the same repeating wall.

There is very little evidence that one object is in front of another, that a surface has thickness, or that a room extends beyond the screen.

That gives the impression of a graphical toolkit.

Introduce three clearly distinguishable spatial layers.

1. **The world** contains distant space, rooms, crew and moving cargo.
2. **The machine** contains the physical structure, housing and mounting hardware.
3. **The working surface** contains the pieces, instruments and controls.

The first mockup's copper wire running behind the green panel is a small example of how much depth a single overlap can create.

## The background is simultaneously empty and busy

The existing repeating wall has enough seams, small dots and outlines to draw attention, but offers very little information about the location.

The same wall appears behind the title, the port and the electrical puzzle.

A much more valuable use of those pixels would be a few identifiable objects.

A jacket. A window. A dented locker. A stack of cargo containers. An illuminated noodle sign.

Let the remaining areas be genuinely quiet.

## Too much of the game is explained through prose

The existing electrical screen spends considerable space saying:

> In hand. Drag a row or column to push it in.

The port dedicates a large framed area to describing the port as busy, while the illustration shows four people on a nearly empty platform.

Show the busy port. Show the module sitting in its insertion slot. Show the intended movement through a short animation.

Keep the good writing for the places where it creates character.

## The puzzle is visually apologetic

The current puzzle is approximately 150 pixels wide, surrounded by margins and several competing text elements. Its inner pieces are heavily stippled, and the outer ring is dominated by reddish-brown squares.

The inner 16 cells are where the player's attention should be most rewarded. They deserve the clearest rendering.

I would make the board bigger, the sockets quieter, and every component fully visible throughout play.

## The existing typeface is doing every job

Small pixel lettering can be lovely. In the screenshots the same spindly font is being used for identity, headings, storytelling, buttons, instrumentation and status.

That removes a major source of visual hierarchy.

Two fonts and three sizes would go a very long way.

---

# 4. Recommended direction — The inhabited machine

**Art-direction sentence**

> A pocket-sized industrial space opera, where beautifully worn machines sit beneath little rooms full of people going about their lives.

Imagine a used interplanetary ferry designed thirty years ago, kept running through hundreds of repairs, painted by three different owners, and currently staffed by people who know where the good coffee is hidden.

The console should look satisfying to operate. The room should look satisfying to inhabit.

## Base resolution

**Keep 180 × 320 for the first production pass.**

I would resist increasing resolution until we've tried a genuinely authored room and machine at the current size.

| Base | Pixel count | Relative area | 12px character height | Assessment |
|---|---:|---:|---:|---|
| 180 × 320 | 57,600 | 1.00× | 3.75% | Strong microsprite identity |
| 216 × 384 | 82,944 | 1.44× | 3.13% | Good compromise |
| 240 × 427 | 102,480 | 1.78× | 2.81% | More room for typography |
| 270 × 480 | 129,600 | 2.25× | 2.50% | Richer illustration, considerably more art |

The larger resolutions are tempting because generated art looks beautiful at high density. They also make our little people physically smaller unless we redraw them.

At 180 pixels wide we can fit six 26-pixel sockets, each containing a 16–18-pixel part, with 12 pixels on either side for the chassis. That's plenty for a handsome puzzle.

If the prototype proves too tight for readable text and expressive parts, my second choice is **216 × 384**.

### Handling modern phones

Use a 180-pixel-wide logical canvas with a minimum designed height of 320. On taller displays, reveal additional world above the machine and additional chassis or deck below it.

- Preserve square logical pixels.
- Use nearest-neighbour sampling.
- Snap gameplay artwork to logical coordinates.
- Prefer integer scaling where the physical display permits it.
- Account for actual safe-area insets before positioning controls.
- Keep the puzzle itself square and undistorted.

The extra height is a gift for the world illustration. Avoid stretching the controls to fill it.

---

# 5. Palette — Spacehands 40

I would retain the current 32 colours and add eight carefully chosen material and atmosphere colours.

The current set is excellent at navy, brass, skin and saturated components. It is less equipped to describe painted machinery, dusty purple interiors and quiet coloured illumination.

## Existing colours

| Family | Colours, darkest to lightest |
|---|---|
| Midnight and steel | `#090C21` `#111735` `#1C274B` `#30416A` `#4D6086` `#7788A8` `#ABB9CC` `#D9DFDC` `#FFF3D6` |
| Foundry brass | `#402039` `#773329` `#B85627` `#DC842D` `#F5BD4D` `#FFE39A` |
| Crew and leather | `#4B2935` `#854333` `#BD6C48` `#EFA477` `#FFCE96` |
| Space and utility | `#10245C` `#19469A` `#12505F` `#246044` `#7E2748` |
| Components | `#6333A2` `#2864D9` `#E95669` `#50B56B` `#FFA336` `#6BE4F2` `#FFF188` |

## Proposed additions

| Name | Hex | Purpose |
|---|---|---|
| `SOOT` | `#171B29` | Rubber, machine recesses, dark neutral metal |
| `GUNMETAL` | `#343945` | Worn iron, mounting plates, instrument cases |
| `OXIDE` | `#224348` | Shadow edge of painted machinery |
| `ENAMEL` | `#367069` | Main green machine surface |
| `SEAFOAM` | `#65A28A` | Upward-facing painted surfaces |
| `CELADON` | `#A5C6A2` | Worn enamel edges and enamel lettering |
| `PLUM` | `#35243F` | Warm interior shadows |
| `MAUVE` | `#67405A` | Furniture, dusk light and warm reflected light |

### How to actually use it

The important distinction is between a **global palette** and the colours present in a particular scene.

A normal Electrical screen should probably use 22–28 of these colours.

| Surface | Suggested ramp |
|---|---|
| Electrical chassis | `OXIDE → ENAMEL → SEAFOAM → CELADON` |
| Recessed sockets | `VOID → SOOT → GUNMETAL → STEEL` |
| Copper wiring | `UMBER → RUST → COPPER → BRASS` |
| Warm interior | `PLUM → MAUVE → SIENNA → APRICOT` |
| Cool interior | `NIGHT → DUSK → SLATE → STEEL` |
| Task lamp | `COPPER → GOLD → CREAM → BONE` |

Reserve the seven pure component colours primarily for interactive pieces. An orange pipe should generally be `COPPER` or `BRASS`, leaving `ORANGE` for the resistor.

This creates separation without requiring outlines around everything.

The palette addition would require a corresponding update to `Pal.ALL`, the name lookup and any fixed-count art lint assumptions when implemented.

---

# 6. Electrical screen specification

At 180 × 320 I would build the following.

```text
                  180 px
┌────────────────────────────────┐ y=0
│        ROOM / CUTAWAY          │
│ window   crew     machinery    │ 60
│ ═══════ deck and pipes ═══════ │
├────────────────────────────────┤ y=60
│ ◉ ELECTRICAL           GRADE 1 │ 18
├────────────────────────────────┤ y=78
│ CHARGE ▰▰▰▰    CLOCK ▰▰▰▰▰▰   │ 20
├────────────────────────────────┤ y=98
│ ╔════════════════════════════╗ │
│ ║  □   □   □   □   □   □     ║ │
│ ║  □   ▣   ▣   ▣   ▣   □     ║ │
│ ║  □   ▣   ▣   ▣   ▣   □     ║ │ 168
│ ║  □   ▣   ▣   ▣   ▣   □     ║ │
│ ║  □   ▣   ▣   ▣   ▣   □     ║ │
│ ║  □   □   □   □   □   □     ║ │
│ ╚════════════════════════════╝ │
├────────────────────────────────┤ y=266
│ IN HAND      [ ◇ ]    6/16 LIT │ 38
├────────────────────────────────┤ y=304
│ cable / machine lip / safe area│ 16
└────────────────────────────────┘ y=320
```

### Exact board geometry

| Element | Geometry |
|---|---|
| Chassis surrounding board | `(6, 98)`, size `168 × 168` |
| Playable grid | `(12, 104)`, size `156 × 156` |
| Cell pitch | `26 × 26` |
| Socket face | `24 × 24` |
| Component art | Approximately `16 × 16` to `18 × 18` |
| Inner target area | `(38, 130)`, size `104 × 104` |
| Module tray | Approximately `34 × 34`, centred at x=90 |
| Ordinary text | 5 × 7 glyphs, 6-pixel advance |
| Station heading | 7 × 9 glyphs, 8-pixel advance |

This makes the puzzle occupy 86.7% of the screen width before the chassis, while preserving a full 60 pixels for the world.

The room can contain the ship name on a physical sign. A short contextual status such as `DOCKSIDE` can appear beside it. The long introductory sentence can appear when entering the station and then retract.

## The room

For the *Bucket of Bolts*, I'd author something like this:

- A shadowed storage area on the left with a box, a dangling jacket and a little round window.
- A central machinery space with two large copper pipes and a warm hanging lamp.
- The player's 9 × 12 figure at an open electrical cabinet on the right.
- A foreground deck beam connecting the bottom of the room to the top of the machine.

The player's cap or hair silhouette should be recognizable from the port and title screens.

A coworker can pass behind them.

There should be a visible cable running from the cabinet down into the Electrical chassis. That single connection makes the interface part of the room.

---

# 7. Make the puzzle pieces objects

This is where I would spend the first serious pixel-art hours.

The current components have good fundamental shapes, but they read like diagram symbols. Give each one a distinctive construction and weight.

| Component | Proposed silhouette | Main colour | Signature detail |
|---|---|---|---|
| Resistor | Horizontal barrel, 18 × 8 | Orange | Two dark identification bands and silver leads |
| Oscillator | Diamond, 16 × 16 | Cyan | Dark, stepped waveform |
| Diode | Triangle and vertical stop, 18 × 14 | Red | Bright leading edge and separate stop bar |
| Transistor | Flat-bottomed dome, 14 × 16 | Green | Three unmistakable silver legs |
| Inductor | Three upright loops, 18 × 12 | Violet | Open dark spaces through the coil |
| Battery | Tall block, 12 × 18 | Yellow | Raised terminals and a chunky plus |
| Capacitor | Twin short cans, 16 × 14 | Blue | Two light metal caps with a gap |

### Construction rules

- Use a one-pixel dark contact shadow underneath the component.
- Place the principal highlight on its upper-left surface.
- Give every component a broad area of uninterrupted local colour.
- Use silver leads to make the seven objects feel part of the same technology.
- Keep internal details to the minimum required for identification.
- Use the exact same part sprite in the tray and on the board wherever possible.

The inductor will require special attention. The current violet is quite dark on navy. Give the coil more light-facing metal and sufficient negative space between its turns. Test it at native size beside the capacitor.

## Socket states

The generated images are useful style references, but none is a reliable specification for the actual lit-socket state. Some show `6/16 LIT` without six individually distinguishable lit cells.

This needs to be designed explicitly.

| State | Treatment |
|---|---|
| Outer transport cell | Dark iron well, simple shallow edge |
| Inner unlit socket | Dark well, two small exposed brass contacts |
| Inner lit socket | Contacts connected by a bright gold trace, small cream indicator |
| Dragged row or column | Raised edge along the selected track, directional insertion marker |
| Incoming part | Full-colour part sliding out of the tray |
| Successful match | Brief cream contact flash, followed by a travelling electrical pulse |

**Never dither the component to indicate socket state.** The part and the socket represent different information. The part's identity must remain readable while the socket changes beneath it.

The existing screenshot's stippled inner pieces are one of the first things I would replace.

## Dragging should feel mechanical

The attached Electrical screenshot appears to show a column partway through a move. During that preview, the column should feel like a continuous sliding mechanism.

- Clip moving parts to the grid rectangle.
- Keep the sockets stationary beneath the moving parts.
- Show the incoming module at the leading edge.
- Let the outgoing module disappear into a physical exit channel.
- Snap the final motion through the last two or three pixels.
- Give the tray a tiny mechanical response when it receives a part.

A satisfying insertion animation will do more for this puzzle than a large particle effect.

---

# 8. Port screen specification

The port is where I would be most aggressive about changing the current composition.

Right now the port feels like a list of jobs with a small scenic divider. I want opening Brassmoor to feel like arriving somewhere.

```text
┌────────────────────────────────┐ y=0
│ BRASSMOOR               120 CR │ 18
├────────────────────────────────┤ y=18
│   distant ring and cargo tug   │
│    ╭──────────╮    ╱╲          │
│    │ CANTINA  │   crane        │
│ ───┴──────────┴─────────────── │ 102
│ passengers   luggage   clerk   │
│ ══════════════════════════════ │
│   lower deck / docking berth   │
├────────────────────────────────┤ y=120
│ YOUR TUG        120 / 2,500 CR │
│ ▰────────────────────────────  │ 32
│ Rested                         │
├────────────────────────────────┤ y=152
│ ◉ DEPARTURES         2 OFFERS  │ 18
├────────────────────────────────┤ y=170
│ Bucket of Bolts          34 CR │
│ Electrical · Dockside          │ 52
│ Sails in 11m                ▸  │
├────────────────────────────────┤ y=222
│ Bucket of Bolts          38 CR │
│ Kettle Reach · 30m             │ 52
│ Electrical · 2 berths       ▸  │
├────────────────────────────────┤ y=274
│  physical lower controls       │ 30
├────────────────────────────────┤ y=304
│  deck edge / safe area         │ 16
└────────────────────────────────┘ y=320
```

The bottom control area should contain whatever persistent actions the current game actually supports. We don't need to invent navigation to fill it.

### Make Brassmoor specific

Brassmoor is a busy ring port. Give it a visual identity that could be recognized with the name covered.

- A huge curved industrial structure visible through the windows.
- A warm noodle counter.
- A suspended circular departure clock.
- Teal-painted pillars.
- A cargo conveyor carrying mismatched crates.
- A battered tug occupying the lower berth.
- Several tiny people doing different things.

Use two or three distinct planes of activity. The distant tug travels slowly. The conveyor moves occasionally. People walk across the platform.

This replaces the need for the large introductory paragraph. That line about everyone passing through Brassmoor is pleasant writing. I'd give it to a character at the counter.

### Make the job board belong to the port

Think of an old railway departure board.

Dark enamel backing. Cream lettering. Brass price digits. A little amber indicator beside each available departure. Thin dividing rules.

The rows can still be ordinary Godot controls with generous hit areas. Their visual construction should imply a particular manufactured object.

The savings goal becomes a slim permanent strip with the silhouette of the tug you're working towards. As you save credits, fill in little sections of the silhouette or its surrounding progress gauge.

Give the player a picture of the dream.

---

# 9. Frame and UI rules

## One hero machine per screen

The Electrical screen has one substantial enamel chassis. The port has one substantial departure board.

Everything else uses simpler treatment.

| Element | Maximum visual treatment |
|---|---|
| Primary machine | 4–6px constructed edge, chamfered corners, selected fasteners |
| Secondary instrument | 2px inset and one highlight |
| Ordinary list row | Flat fill and 1px division |
| Label | Directly printed on its parent surface |
| Active button | Raised face with a 2px underside |
| Inactive control | Recessed face with reduced contrast |

Large borders are expensive at 180 pixels wide. A four-pixel frame is already substantial.

### Wear belongs somewhere

Choose locations where wear would actually happen.

- Paint chipped around a frequently opened latch.
- Bare metal on the lower lip where tools are rested.
- Discoloured wire near a hot pipe.
- Tape wrapped around a damaged cable.
- One mismatched replacement screw.

Make these authored sprites with intentional silhouettes. Avoid distributing noise across the entire surface.

### Typography

I'd commission or draw two related bitmap alphabets.

**Station lettering**

- 7 × 9 capitals.
- Thick vertical strokes.
- Slightly condensed.
- Squared curves and occasional stencil cuts.
- Used for station names, major headings and the title's supporting identity.

**Working text**

- 5 × 7 uppercase and lowercase glyphs.
- Six-pixel standard advance.
- Tabular digits.
- Distinct `0/O`, `1/I` and `5/S`.
- Nine- or ten-pixel line spacing.

Keep prose in mixed case. Use capitals for things that would physically be printed on a machine.

The title deserves a bespoke wordmark drawn as an illustration. I'd explore something closer to E's lettering, with the visual weight and industrial geometry of A.

---

# 10. Lighting and depth

The most important lighting decision is the relationship between the room and the puzzle.

| Layer | Value range | Colour behaviour |
|---|---|---|
| Distant exterior | Very dark to middle | Cool, occasional points of light |
| Interior architecture | Dark to middle | Compressed navy, plum and steel |
| People and props | Dark to moderately light | Small identifiable colour accents |
| Machine housing | Middle | Desaturated local paint colour |
| Socket wells | Very dark | Near-neutral |
| Puzzle components | Dark to bright | Highest colour separation |
| Feedback and important text | Bright | Cream, gold, cyan |

The room should be a beautiful place to look when you're waiting. The board should effortlessly take over when you begin to play.

## Warm pools of light

For a hanging lamp, author an indexed lighting shape.

```text
             ●
            ▓▓▓
          ▒▒▒▒▒▒▒
        ░░░░░░░░░░░
       ░░░░░░░░░░░░░
      ━━━━━━━━━━━━━━━
```

- A two- or three-pixel cream lamp core.
- A gold housing.
- A small area where the wall changes from plum to mauve.
- A larger patch of warm colour on the floor.
- A bright rim on the person standing beneath it.

Use solid colour clusters and occasional deliberate dithering at the boundary. The shape of the illuminated surfaces does most of the work.

I'd start with baked lighting on room sprites and a small selection of alternate lit tiles. This is predictable, palette-safe and cheap.

For Electrical, a cool overhead fill and a single amber task lamp are enough.

---

# 11. Animation and ambient life

Pixel art benefits enormously from movement when the still image has been designed around it.

I would establish a strict distinction between puzzle feedback and environmental animation.

### Puzzle feedback

| Event | Suggested duration | Treatment |
|---|---:|---|
| Pick up track | 50–80ms | One-pixel lift, contacts brighten |
| Release | 80–120ms | Mechanical snap into position |
| Match | 120–180ms | Small pulse across connected parts |
| Socket lights | 180–250ms | Contact closes, trace illuminates |
| Charge gained | 160–240ms | Meter steps forward |
| Shift complete | 500–800ms | Machine settles and room responds |

### Ambient life

| Event | Suggested cadence |
|---|---|
| Terminal indicator | Two-frame change every 1–2 seconds |
| Mechanic leans toward panel | Occasionally, every 8–15 seconds |
| Steam valve releases | Three or four frames every 12–25 seconds |
| Coworker crosses room | Every 20–45 seconds |
| Ship passes a window | Every 30–90 seconds |
| Cantina patron lifts mug | Every 6–14 seconds |
| Cargo conveyor advances | Short burst every few seconds |

Limit ordinary puzzle screens to two or three concurrent ambient events. Let port screens be busier.

### Let the room react to the player's work

This is the most valuable animation idea in the whole direction.

Start an Electrical shift with a flickering strip light, an intermittently turning fan or an unpowered sign somewhere in the room.

As the player lights sockets, the room gradually comes back to life.

At completion, the light steadies. The fan starts. A coworker looks up from their cup.

The puzzle has visibly repaired something in the world.

That is a very small amount of animation with a considerable emotional payoff.

---

# 12. A practical Godot art architecture

I'd keep the rendering relatively straightforward. A small collection of well-designed atlases and code-drawn primitives should take us a long way.

```text
StationScreen
├── WorldView
│   ├── Exterior
│   ├── RoomArchitecture
│   ├── Props
│   ├── Crew
│   ├── AmbientEffects
│   └── ForegroundDeck
├── Machine
│   ├── Chassis
│   ├── WiringAndRepairs
│   ├── Nameplate
│   ├── Instruments
│   ├── Board
│   │   ├── SocketLayer
│   │   ├── ComponentLayer
│   │   ├── DragPreview
│   │   └── ContactEffects
│   └── InsertionTray
└── InteractionAndTutorial
```

## What to hand-author

| Asset | Initial budget |
|---|---:|
| Electrical component sprites | 7 |
| Socket states | 3–4 |
| Enamel chassis nine-slice | 1 |
| Cable and repair details | 8–12 |
| Lamps and instrument hardware | 6–8 |
| Room architecture tiles | 20–30 |
| Room props | 12–18 |
| Microsprite body and pose set | 1 shared set |
| Headwear and hair silhouettes | 6–10 |
| Ambient animation strips | 4–6 |
| Brassmoor establishing illustration | 1 |
| Electrical workshop illustration | 1 |

## What to draw with code

- Meter fills and ticks.
- Socket positioning.
- Simple contact traces.
- Button faces and selected states.
- Progress indicators.
- Flat backing colours.
- Clipping rectangles.
- Text, numbers and alignment.
- Simple mechanical motion.

I would hand-author the decorative corners and material transitions that give an object its identity. Repetition and layout are natural jobs for code.

## How to scale ship variety

Build rooms around a common 8-pixel architectural grid, with 24-pixel deck spacing and a shared crew foot baseline.

A ship definition can then select its appearance from a small set of parameters.

```text
Bucket of Bolts
  Hull       patched blue steel
  Machinery  green enamel
  Lighting   warm, uneven
  Prop       taped coolant pipe
  Crew       mismatched workwear
  Window     small round porthole

Passenger liner
  Hull       cream and brass
  Machinery  polished dark lacquer
  Lighting   soft amber
  Prop       hanging plant
  Crew       matching uniforms
  Window     panoramic arch

Frontier hauler
  Hull       oxidised red
  Machinery  bare iron
  Lighting   sparse cyan
  Prop       emergency blanket
  Crew       heavy coats
  Window     reinforced slit
```

Reuse the fundamental component art and interaction language. Even on a luxurious ship, a resistor needs to remain immediately recognizable.

---

# 13. The five most important changes to the current build

In implementation order:

## 1. Redraw the seven components and their sockets

Start with a single static 6 × 6 board.

Give the components substantial silhouettes, a little volume, bright metal leads and a strong contact shadow. Remove the stippling from the inner pieces. Replace the brown outer tiles with quieter mechanical wells.

**Acceptance test:** At native resolution, I can identify every piece and distinguish lit from unlit sockets without reading any text.

## 2. Build one physical Electrical machine

Implement the enamel housing from A. Add one exposed copper cable, two instruments, a few intentional chips, a nameplate and a real insertion tray.

Remove the generic wall from behind the working surface.

**Acceptance test:** With all lettering hidden, this still looks like a piece of equipment aboard a spacecraft.

## 3. Give the top 60 pixels to an inhabited room

Draw one outstanding *Bucket of Bolts* workshop using D's cutaway logic and C's lighting.

Include the player, one other crew member, a window, an identifiable piece of machinery and one personal object.

**Acceptance test:** A still screenshot tells a small story about who is working here and what sort of ship they are on.

## 4. Recompose the port around place

Make Brassmoor a proper illustrated location occupying approximately the upper third of the screen.

Move the job list into a physical departures board, compress the savings summary and introduce the two-level bitmap typography.

**Acceptance test:** Cover the word *Brassmoor* and the player can still recognize the port.

## 5. Connect puzzle feedback to the world

Implement the satisfying mechanical drag, the closing contacts, electrical pulses, meter movement and the restoration of power in the workshop.

Add a restrained layer of ambient movement.

**Acceptance test:** Completing a shift visibly changes something outside the puzzle board.

---

# 14. What I would prototype first

I would make exactly one beautiful, playable Electrical shift aboard the *Bucket of Bolts* before expanding the visual system.

The prototype needs:

- One 180 × 60 workshop.
- One green enamel machine.
- Seven beautifully drawn components.
- A complete socket-state vocabulary.
- One mechanic and one coworker.
- One broken ceiling light that the player restores.
- A short transition back to an illustrated Brassmoor.

Run that on an actual phone. Look at it in motion, at rest, in greyscale and with the text hidden. Then compare it against these five concepts.

If we can make that one little workshop feel like somewhere a person might spend their afternoon, we will have found the art direction.

**The most distinctive thing Spacehands can offer is the feeling that a tiny, ordinary job matters aboard a ship full of other people.** The art should make that visible every time you play.