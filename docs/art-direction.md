# Spacehands art direction v1

Drafted by Codex (13 Dec 2026) from Tim's pick of microsprites and the brass-and-navy console look; adopted by Claude. The palette lives in `game/core/palette.gd`; `tools/art_lint.sh` enforces it.


## 1. Art direction

Spacehands should feel like a miniature, inhabited universe viewed through the beautifully maintained console of a slightly battered spaceship. Tiny, expressive crew members work among oversized machinery, golden instrument surrounds, glowing conduits and windows onto impossibly deep blue space. Ships have history, ports have personality, and even the most remote refuelling station has a light on somewhere. The visual language is classic 16-bit RPG pixel art, with the economy of early adventure-game sprites and the richness of a late-generation RPG interface. **The world is small, the machinery is substantial, and the people give it warmth.** Every screen should feel like a place the player could happily spend another ten minutes.

### Reusable style sentence

> Classic 16-bit pixel art for Spacehands, a cosy lived-in space adventure, with tiny 8–12 px RPG microsprites, midnight navy panels, ornate bevelled brass hardware, orange-hot machinery and deep blue starfields, drawn in clean deliberate pixel clusters with a fixed 32-colour hue-shifted palette, top-left lighting, selective outlines, hard pixel edges and warm, readable silhouettes.

Use that sentence verbatim in every asset brief, followed by the asset's dimensions, function and construction constraints.

### Visual priorities

In descending order of importance:

1. **Readability** — the player can understand the puzzle immediately.
2. **Personality** — the ship feels inhabited and cared for.
3. **Material** — brass, painted steel, glass and hot metal look different.
4. **Decoration** — ornament rewards closer inspection without competing with play.

The reference sheet's **Microsprite / Classic** establishes the scale of the world. **A. Ornate JRPG Console** establishes the materials, colour relationships and interface treatment. We should borrow the richness of A without trying to reproduce its illustrated character portraits at microsprite scale.

---

## 2. Replacement palette — Spacehands 32

I would redistribute the existing palette budget. The placeholder spends considerable space on separate teal and green ramps, while the chosen direction needs stronger brass, more convincing skin and leather colours, and a much deeper blue environment.

The proposed palette has exactly **32 unique, fully opaque colours**. The seven electrical colours are part of those 32.

### Ramp A — Midnight & steel · 9 colours

The structural backbone of the game. These colours should account for most pixels on most screens.

| # | Name | Hex | Primary roles |
|---:|---|---|---|
| 01 | `VOID` | `#090C21` | Deep space, recesses, contact shadows, darkest outlines |
| 02 | `NIGHT` | `#111735` | Console wells, unlit interiors, puzzle sockets |
| 03 | `DUSK` | `#1C274B` | Main navy panels, distant hulls, inactive buttons |
| 04 | `SLATE` | `#30416A` | Raised navy surfaces, workwear, background machinery |
| 05 | `STEEL` | `#4D6086` | Painted steel, panel edges, secondary equipment |
| 06 | `HAZE` | `#7788A8` | Unpowered pipes, hull faces, muted fittings |
| 07 | `MIST` | `#ABB9CC` | Steel highlights, pale clothing, secondary text |
| 08 | `PALE` | `#D9DFDC` | Bright chrome, white uniforms, small instrument markings |
| 09 | `BONE` | `#FFF3D6` | Primary text, brightest reflections, eye glints |

Notice that the lightest neutral is warm ivory. A screen full of cool-white text would undermine the atmosphere.

### Ramp B — Foundry brass · 6 colours

The signature Spacehands material. This ramp also supplies the hot end of machinery and pipe effects.

| # | Name | Hex | Primary roles |
|---:|---|---|---|
| 10 | `UMBER` | `#402039` | Purple-brown metal shadows, dark leather, hair |
| 11 | `RUST` | `#773329` | Brass underside, dark copper, worn fittings |
| 12 | `COPPER` | `#B85627` | Oxidised hardware, bevel shadows, heated pipe edges |
| 13 | `BRASS` | `#DC842D` | Main gold frame surface, rivets, credits |
| 14 | `GOLD` | `#F5BD4D` | Lit brass edges, active controls, decorative highlights |
| 15 | `CREAM` | `#FFE39A` | Specular glints, polished corners, hot pipe cores |

The brass ramp intentionally travels from plum through reddish brown into amber and warm yellow. That hue movement is what gives the metal depth.

### Ramp C — Crew & leather · 5 colours

Dedicated to small characters, organic materials and the lived-in parts of the world.

| # | Name | Hex | Primary roles |
|---:|---|---|---|
| 16 | `ESPRESSO` | `#4B2935` | Deep skin shadows, dark hair, boots |
| 17 | `CHESTNUT` | `#854333` | Deep skin base, brown hair, leather |
| 18 | `SIENNA` | `#BD6C48` | Medium skin base, deep skin light, wood |
| 19 | `PEACH` | `#EFA477` | Light skin base, medium skin light, warm upholstery |
| 20 | `APRICOT` | `#FFCE96` | Light skin highlights, sunlit faces, light hair |

Skin tones should use overlapping pairs from this ramp. Hair, hats and clothing provide additional character differentiation without spending more colours.

### Ramp D — Deep space & utility · 5 colours

These extend the environmental blues and provide shadows for coloured equipment and status indicators.

| # | Name | Hex | Primary roles |
|---:|---|---|---|
| 21 | `ABYSS` | `#10245C` | Planet shadow, distant blue nebulae, blue cloth |
| 22 | `ORBIT` | `#19469A` | Planet surface, glass reflections, shield shadows |
| 23 | `PETROL` | `#12505F` | Dark teal equipment, coolant, cyan shadows |
| 24 | `PINE` | `#246044` | Green cloth, successful-state shadow, vegetation |
| 25 | `WINE` | `#7E2748` | Warning shadows, red cloth, hazard housings |

### Ramp E — Shunt electrical components · 7 colours

The most saturated colours in the palette. Reserve large, uninterrupted areas of these colours for gameplay.

| # | Name | Hex | Component | Other roles |
|---:|---|---|---|---|
| 26 | `VIOLET` | `#6333A2` | Inductor | Rare equipment, violet cloth |
| 27 | `BLUE` | `#2864D9` | Capacitor | Shields, planet rim, navigation |
| 28 | `RED` | `#E95669` | Diode | Danger, damage, critical alerts |
| 29 | `GREEN` | `#50B56B` | Transistor | Good, connected, confirmed |
| 30 | `ORANGE` | `#FFA336` | Resistor | Powered pipes, engines, heat |
| 31 | `CYAN` | `#6BE4F2` | Oscillator | Electricity, scanners, energy |
| 32 | `YELLOW` | `#FFF188` | Battery | Charge, sparks, maximum power |

These seven colours form a **value ladder** as well as a hue family. They should never all appear together in ordinary background decoration.

### Shunt value verification

I checked the seven proposed component colours using linearised sRGB relative luminance, converted back into an 8-bit neutral greyscale equivalent. I also checked a conventional weighted RGB greyscale conversion, since different tools produce different desaturation previews.

| Component | Colour | Perceptual grey / 255 | Gap | Weighted grey / 255 |
|---|---|---:|---:|---:|
| Inductor | Violet | 78 | — | 69 |
| Capacitor | Blue | 107 | +29 | 96 |
| Diode | Red | 137 | +30 | 119 |
| Transistor | Green | 161 | +24 | 154 |
| Resistor | Orange | 184 | +23 | 175 |
| Oscillator | Cyan | 211 | +27 | 203 |
| Battery | Yellow | 239 | +28 | 236 |

```text
Perceptual greyscale, 0–255

VIOLET   ████████                  78
BLUE     ███████████              107
RED      ██████████████           137
GREEN    ████████████████         161
ORANGE   ██████████████████       184
CYAN     █████████████████████    211
YELLOW   ████████████████████████ 239
```

- **Total greyscale spread** — 161 levels.
- **Smallest perceptual gap** — 23 levels.
- **Smallest weighted greyscale gap** — 21 levels.
- **Ordering** — identical under both conversions.

This is a good starting distribution for seven colours in a limited palette. In particular, red and green have deliberately different values, as do blue and violet.

The numerical check verifies the base swatches. It does not establish colour-blind accessibility on its own. The finished tiles should also be tested in greyscale and under protanopia, deuteranopia and tritanopia simulation. Their component silhouettes must remain independently identifiable.

### Shared material recipes

The named ramps describe where colours live in the palette. Actual materials can borrow across ramps.

| Material | Shadow → base → light → glint |
|---|---|
| Polished brass | `RUST` → `BRASS` → `GOLD` → `CREAM` |
| Old brass | `UMBER` → `RUST` → `COPPER` → `GOLD` |
| Navy enamel | `NIGHT` → `DUSK` → `SLATE` → `STEEL` |
| Brushed steel | `DUSK` → `STEEL` → `HAZE` → `PALE` |
| Molten pipe | `RUST` → `COPPER` → `ORANGE` → `YELLOW` |
| Blue planet | `ABYSS` → `ORBIT` → `BLUE` → `CYAN` |
| Instrument glass | `NIGHT` → `PETROL` → `CYAN` → `BONE` |
| Red warning lamp | `UMBER` → `WINE` → `RED` → `APRICOT` |
| Green status lamp | `PETROL` → `PINE` → `GREEN` → `YELLOW` |

**Palette discipline:** a colour being available does not mean every material needs to use it. A tiny fitting usually needs three colours. A major ornamental frame earns five or six.

---

## 3. Production specifications

All dimensions below are **logical pixels at 1×**, on the 180×320 canvas.

### 3.1 UI frame — the brass instrument cabinet

The interface should feel like a piece of shipboard equipment that was expensive when it was built and has been maintained for fifty years.

There should be a recognizable family resemblance between a cargo manifest, a puzzle board, a shop and a navigation console.

#### Frame dimensions

| Element | Specification |
|---|---|
| Outer screen margin | 2 px |
| Main console frame | 4 px typical, 5 px selectively |
| Interior panel frame | 2 px |
| Small inset separator | 1 px |
| Main corner block | 7×7 or 9×9 px |
| Secondary corner | 3×3 or 5×5 px |
| Chamfer | 2–3 px stair-step |
| Rivet | 3×3 px |
| Button bevel | 2 px |
| Text clearance from frame | Minimum 3 px |
| Decorative centrepiece | 9×5 or 11×7 px |

A 4 px frame is already substantial on a 180 px screen. Avoid putting a complete ornamental frame around every individual field.

#### Brass bevel construction

Build the metal as a directional surface. The top and left catch the light. The bottom and right carry its weight.

**Top rail, outside to inside**

```text
VOID      1 px   outer separation
GOLD      1 px   light-facing edge
BRASS     1 px   principal metal surface
RUST      1 px   inner lip shadow
DUSK             panel interior
```

**Bottom rail, inside to outside**

```text
DUSK             panel interior
COPPER    1 px   reflected inner edge
BRASS     1 px   metal surface
RUST      1 px   underside
VOID      1 px   outer separation
```

Use `CREAM` for short, broken glints on upper-left corners, usually 1–3 px long. A continuous cream line makes the frame appear luminous.

The inner edge of a recessed panel reverses the lighting logic. Its top-left is dark and its bottom-right catches reflected light.

#### Corners and ornament

The ornamental vocabulary should come from the shipbuilding world:

- Stepped brass corner guards.
- Diamond-shaped fasteners.
- Little winged insignia on important panel headers.
- Central keystones containing a single coloured indicator.
- Segmented rails with an occasional dark joint.
- Round screws with a one-pixel diagonal slot.

Allow one significant ornamental feature per major panel. Repeat simpler fittings elsewhere.

A useful rule is **80% functional hardware, 20% ornament**.

#### Wear

Show ownership through a few deliberate imperfections.

- A 2 px scratch exposing `COPPER`.
- A replacement screw made of steel.
- A slightly darker rail segment.
- A tiny patch plate on a frequently used console.

Avoid random noise, scattered single-pixel corrosion and heavy rust. Spacehands ships are loved.

### 3.2 Panels, backgrounds and visual hierarchy

The palette should create a consistent hierarchy even when the screen is desaturated.

| Layer | Principal colours | Approx. perceptual grey |
|---|---|---:|
| Deep space | `VOID` | 14 |
| Puzzle recess | `NIGHT` | 25 |
| Main panel | `DUSK` | 41 |
| Raised panel | `SLATE` | 66 |
| Background machinery | `DUSK`, `SLATE`, sparing `STEEL` | 41–95 |
| Electrical component faces | Seven Shunt colours | 78–239 |
| Primary text and glints | `BONE`, `CREAM` | 227–243 approximately |

The important separation is between the component face and its immediate surroundings. Even the darkest violet component should sit against `NIGHT` or `VOID`.

#### Suggested screen colour distribution

For a typical active puzzle screen, aim approximately for:

- **50%** navy, space and shadow.
- **20%** steel, hull and other structural colours.
- **15%** active puzzle colours.
- **10%** brass hardware.
- **5%** text, hot highlights and small character accents.

Treat this as a composition check, not a pixel-counting requirement.

#### Typography

Use two hand-authored bitmap sizes.

| Use | Specification |
|---|---|
| Counters, numbers, compact labels | 5×7 px glyphs, 1 px spacing |
| Buttons, important labels | 6×8 px glyphs |
| Puzzle title | 8×10 or 9×12 px display lettering |

Use `BONE` on navy for ordinary text. Reserve `CREAM` and `GOLD` for titles, credits and selected values.

Give display lettering a small slab-serif personality reminiscent of the reference's JRPG lettering. Keep the tiny body font open and simple. A single dark offset shadow is enough for headings.

### 3.3 Shunt — 22×22 electrical tiles

#### Core idea

Each tile is a **replaceable electrical module plugged into a dark switchboard**. The socket belongs to the board. The coloured component belongs to the player.

This distinction gives the puzzle a physical identity and keeps the playfield from becoming a grid of generic coloured sweets.

#### Tile anatomy

| Region | Dimensions | Treatment |
|---|---:|---|
| Logical cell | 22×22 | Fixed alignment and interaction area |
| Socket | 20×20 | Dark recessed housing |
| Component envelope | 16×16 | Distinct silhouette, including contacts |
| Main coloured body | Approximately 12–15 px across | Dominant unbroken base colour |
| Recognition mark | 7–10 px | Bold electrical symbol or physical feature |
| Terminals | 2×3 or 3×3 | Steel or brass |
| Highlight | 1 px thick | Short top-left run |

```text
         22 px
   ┌──────────────────────┐
   │  ┌────────────────┐  │
   │  │    contacts    │  │
   │  │  ┌──────────┐  │  │
   │  │  │          │  │  │
   │  │  │ coloured │  │  │
   │  │  │   body   │  │  │
   │  │  │          │  │  │
   │  │  └──────────┘  │  │
   │  │    contacts    │  │
   │  └────────────────┘  │
   └──────────────────────┘
```

The diagram describes the nesting. The actual components should have different outer silhouettes.

#### Seven component identities

| Colour | Component | Silhouette | Recognition feature |
|---|---|---|---|
| **Violet** | Inductor | Three connected rounded lobes | Three thick coil loops |
| **Blue** | Capacitor | Two parallel upright plates | Strong central vertical gap |
| **Red** | Diode | Right-pointing wedge | Separate vertical stop bar |
| **Green** | Transistor | Three-legged triangular housing | Three clearly separated terminals |
| **Orange** | Resistor | Horizontal capsule with square ends | Two dark transverse bands |
| **Cyan** | Oscillator | Chamfered diamond | Dark stepped square wave |
| **Yellow** | Battery | Upright rectangular cell with a top nub | Large dark plus sign |

These are stylised electronic components, with recognisable physical and schematic features. They do not need to reproduce engineering diagrams exactly.

The shape vocabulary can be reduced to a tiny recognition test:

```text
 VIOLET    BLUE     RED    GREEN   ORANGE    CYAN    YELLOW

  ∩∩∩       ║║      ▶┃       ▲      ━▥━       ◇        ▣
                            ┴┴┴                        +
```

Those are conceptual thumbnails. Draw the actual sprites by hand on the pixel grid.

#### Shading recipes

| Component | Shadow | Face | Highlight |
|---|---|---|---|
| Inductor | `DUSK` | `VIOLET` | `MIST` |
| Capacitor | `ABYSS` | `BLUE` | `CYAN` |
| Diode | `WINE` | `RED` | `APRICOT` |
| Transistor | `PINE` | `GREEN` | `YELLOW` |
| Resistor | `COPPER` | `ORANGE` | `CREAM` |
| Oscillator | `PETROL` | `CYAN` | `BONE` |
| Battery | `BRASS` | `YELLOW` | `BONE` |

Keep at least 60% of each visible coloured body in its face colour. Excessive highlights will compress the carefully checked value differences.

For the darkest components, use a light recognition mark where appropriate. For orange, cyan and yellow, use `VOID` or `NIGHT` internal markings.

**Do not give every tile a brass perimeter.** That would create a second, extremely busy grid and weaken the component shapes.

#### Board fit at 180 px

A seven-column board fits particularly well:

```text
  7 px   outer margin
  4 px   brass frame
  2 px   inner gutter
154 px   seven 22 px cells
  2 px   inner gutter
  4 px   brass frame
  7 px   outer margin
──────
180 px
```

Seven columns by eight rows gives a 154×176 px playfield. With its frame and gutter, the board occupies 166×188 px, leaving 132 px of vertical space for the world, status and controls.

That is an illustrative layout assumption. The actual Shunt board dimensions were not specified.

#### Tile states

| State | Treatment |
|---|---|
| Idle | Static component in recessed socket |
| Selected | Four ivory corner brackets, 3×3 px each |
| Valid connection | Bright terminal pair and short connecting trace |
| Energised | A travelling 1–2 px bright band along the conductor |
| Invalid | Brief mechanical shake and a small red cross |
| Locked | Steel clamp overlapping one corner |
| Clearing | 2–3 stepped spark frames followed by an empty socket |

A red component and an error state must remain distinguishable. The same applies to green components and successful moves. **Status always has a second cue.**

Keep component silhouettes stable during ordinary play. Animation should communicate state and electrical behaviour.

### 3.4 Microsprites — the people of Spacehands

I would standardise on **11 px tall** for an ordinary adult crew member.

That gives us room for an identifiable head, workwear and a readable gait while retaining the tiny scale that makes the reference charming.

#### Proportions

| Feature | Logical pixels |
|---|---:|
| Standard standing height | 11 px |
| Small character | 8–9 px |
| Tall character or bulky suit | 12 px |
| Typical width | 6–8 px |
| Head, including hair | 5×5 or 6×5 px |
| Visible face | Approximately 4×3 px |
| Torso | 5×3 or 5×4 px |
| Legs and boots | 2–3 px high |
| Arms | 1–2 px wide |
| Hat or antenna allowance | 1–2 additional px where necessary |

The head occupies roughly 45% of the character's height. That's enough for personality without drifting into the large-headed chibi treatment.

#### Example construction

An illustrative 7×11 front-facing deckhand:

```text
..HHH..
.HHHHH.
.HSSSH.
.SES ES.
..SSS..
.CCCCC.
SCCACCS
.CCCCC.
..DDD..
.DD.DD.
.BB.BB.
```

Here the intended face row is `.SESES.` with two separate dark eyes.

| Key | Meaning |
|---|---|
| `H` | Hair or cap |
| `S` | Skin |
| `E` | Dark eye |
| `C` | Clothing |
| `A` | Accent, badge or scarf |
| `D` | Trousers |
| `B` | Boots |
| `.` | Empty pixel |

The production sprite should introduce some asymmetry, such as a swept fringe, a tool belt or a single shoulder pad.

#### Colour budget

Use **5–8 colours per character**, typically seven.

A possible mechanic:

| Feature | Colour |
|---|---|
| Hair and boots | `ESPRESSO` |
| Face shadow | `SIENNA` |
| Face light | `PEACH` |
| Eyes and deep separation | `VOID` |
| Jacket | `SLATE` |
| Shirt | `BONE` |
| Goggles or scarf | `ORANGE` |

Reuse a character's darker colours across boots, eyes and internal separations.

Suggested skin pairs:

| Complexion | Base | Light |
|---|---|---|
| Deep | `CHESTNUT` | `SIENNA` |
| Medium | `SIENNA` | `PEACH` |
| Light | `PEACH` | `APRICOT` |

A single strategically placed light pixel can do the job of an entire facial shading ramp.

#### Making faces read

At 11 px, personality comes primarily from silhouette and pose.

- Use two 1 px eyes separated by one skin pixel.
- Use one eye for a profile or strongly turned face.
- Leave out the nose and usually the mouth.
- Let a fringe, eyebrow, cap brim or goggles change the expression.
- Use a 1 px head tilt or body lean for emotional emphasis.
- Keep the lightest facial pixel on the upper-left or exposed cheek.
- Separate the face from the torso with hair, a collar or a darker skin pixel.

A character should be recognisable from behind. Their most important identifier should be something structural.

| Character | Primary identifier |
|---|---|
| Engineer | Goggles pushed onto hair |
| Captain | Wide peaked cap |
| Courier | Oversized satchel |
| Dockworker | Orange shoulder guards |
| Navigator | Tall swept hairstyle and cyan earpiece |
| Trader | Broad coat and small case |
| Frontier pilot | Scarf trailing behind a flight jacket |

For an MMO, this gives us a strong basis for modular cosmetics. Hats, hairstyles, jackets and bags will deliver more identity than dozens of tiny facial variations.

#### Animation

| Action | Frames | Timing |
|---|---:|---|
| Idle | 2 | Occasional 1 px movement every 2–4 seconds |
| Walk | 4 | 110–150 ms per frame |
| Working | 3–4 | 160–220 ms per frame |
| Wave | 3 | 150–200 ms per frame |
| Surprise | 2 | Quick 1 px lift and settle |
| Sitting | 1–2 | Mostly static |

Keep feet anchored during idle animations. Avoid making every inhabitant bounce continuously.

---

### 3.5 Port and ship cutaway backdrops

The world should feel like a **tiny working diorama**, with the player looking through the missing wall of a ship or station.

Use an orthographic side-on cutaway with a little visible floor depth. This allows a large amount of narrative detail without the spatial cost of isometric environments.

#### Environment scale

| Object | Approximate size |
|---|---:|
| Crew member | 7×11 px |
| Door | 9×15 px |
| Deck height | 20–24 px |
| Walkable floor depth | 3–5 px |
| Floor slab | 2–3 px |
| Crate | 6×6 or 8×8 px |
| Waist-high console | 8×6 px |
| Standing terminal | 7×13 px |
| Bunk | 14×6 px |
| Porthole | 9–13 px diameter |
| Ceiling conduit | 2–3 px thick |
| Hanging lamp | 3×4 px |
| Small service robot | 5×6 px |

Establish this scale once and reuse it across ships, shops and ports.

#### Four depth layers

| Layer | Content | Colour treatment |
|---|---|---|
| 1. Outer space | Stars, planets, nebulae | `VOID`, `ABYSS`, `ORBIT` |
| 2. Distant structures | Docking arms, other ships, skyline | `NIGHT`, `DUSK`, `SLATE` |
| 3. Interior | Beams, walls, bunks, equipment | `DUSK`, `SLATE`, `STEEL`, occasional brass |
| 4. Living layer | Crew, active machines, lamps | Skin colours, warmer metals, selective bright accents |

Use colour substitution to push objects into the distance. There is no need for transparency or atmospheric blur.

#### A typical puzzle-screen composition

One possible 180×320 layout:

```text
┌──────────────────────────┐  y=0
│       SHUNT              │
│  ship window   mechanic  │  48 px
│  stars   console   pipes │
├──────────────────────────┤  y=48
│ SCORE   POWER    MOVES   │  22 px
├──────────────────────────┤  y=70
│                          │
│      7 × 8 SHUNT         │
│                          │
│       COMPONENT          │ 188 px
│         BOARD            │
│                          │
│                          │
├──────────────────────────┤  y=258
│  charge / objective      │  18 px
├──────────────────────────┤  y=276
│   SWAP       ENGAGE      │  44 px
└──────────────────────────┘  y=320
```

The 48 px header is enough for two compressed decks or one generously composed workshop with a window.

This is where the tiny character pays off. An 11 px mechanic can inhabit the same screen as a large, highly readable puzzle.

#### Backdrop art direction by location

**Busy trading port**

- Stacked decks, little shop awnings and hanging signs.
- Cargo moving on a short conveyor.
- A tug crossing a window in the distance.
- Clusters of warm lamps amid cool structural steel.
- Two or three crew engaged in different tasks.

**Player ship**

- Familiar brass fittings and recognisable personal objects.
- A mug beside the terminal.
- A jacket hanging near the airlock.
- A patched chair or an overwatered plant.
- A steadily turning ventilation fan.

**Lonely frontier**

- Large areas of uninterrupted dark space.
- One huge planetary arc.
- A tiny navigation beacon.
- A single illuminated workstation.
- Fewer objects, with stronger individual silhouettes.

**Industrial foundry**

- Heavy ceiling pipes and pressure gauges.
- Orange-hot channels beneath the deck.
- Darker metal supports.
- An occasional falling spark.
- Strong warm light from machinery, while the general material lighting remains top-left.

The frontier should feel quiet and beautiful. The port should feel crowded and welcoming. Both should unmistakably belong to the same game.

#### Environmental motion

Limit ordinary puzzle-screen background animation to two or three small events.

- A two-frame indicator blink.
- A worker leaning over a terminal.
- A slow passing shuttle.
- A small fan turning.
- An occasional star changing between two existing palette colours.

Avoid simultaneous animation across the whole header. The player's eyes should naturally return to the puzzle.

---

## 4. Three things to watch for in LLM-made pixel art

### 1. Fake pixel art and inconsistent pixel scale

Generated assets frequently look convincing at thumbnail size, then reveal anti-aliased edges, irregular pseudo-pixels, unnecessary gradients and details that cannot exist on the intended canvas.

This is particularly dangerous for Spacehands because the reference sheet is a concept illustration with considerably more detail than a 180×320 game can support.

**Enforce:**

- Draw directly at native logical resolution.
- One grid size throughout the entire asset.
- Integer coordinates and nearest-neighbour scaling.
- Every opaque pixel belongs to the 32-colour palette.
- No partial opacity, fractional transforms or filtered rotations.
- Review at both native size and integer enlargement.

An 11 px character must be designed as an 11 px character. Downsampling a detailed portrait will produce visual debris.

### 2. Ornament everywhere, hierarchy nowhere

A common failure is treating every edge as an opportunity for a gold border, jewel, highlight, rivet or glowing trim. The result resembles a wall of equally important treasure chests.

Spacehands needs ornamental restraint to make the JRPG console direction work at mobile scale.

**Enforce:**

- One dominant decorative frame per screen.
- Secondary panels use simpler, thinner construction.
- Active puzzle pieces have the strongest colour separation.
- Backgrounds use compressed value ranges.
- Glints occur at selected light-facing points.
- Leave deliberate areas of flat navy.

Review each screen in greyscale with the text hidden. The puzzle should still be the first thing the eye finds.

### 3. Too much detail in sprites, too little identity

LLM-generated characters often attempt to include eyebrows, noses, mouths, individual fingers, belts, buckles and elaborate clothing, even when the entire sprite is twelve pixels tall. They also tend to change proportions between frames.

That produces noisy characters that seem to melt as they walk.

**Enforce:**

- A shared 11 px character construction template.
- One recognisable silhouette feature per character.
- A consistent 5–8 colour budget.
- Stable head volume across animation frames.
- Identical equipment placement across directions.
- Recognition tests using solid silhouettes.

At this scale, a mechanic's orange goggles are more valuable than ten pixels of attempted facial anatomy.

---

## 5. Asset acceptance checklist

I would make this the final review gate for every new asset.

- [ ] Drawn at the correct 1× logical dimensions.
- [ ] Every visible pixel uses one of the 32 approved colours.
- [ ] No smoothing, blending or intermediate colours.
- [ ] Top-left lighting is consistent across non-emissive materials.
- [ ] Dark outlines are selective and serve separation.
- [ ] Pixel clusters describe forms without unnecessary noise.
- [ ] The asset remains legible at actual gameplay size.
- [ ] Gameplay information survives greyscale conversion.
- [ ] Important states have a non-colour cue.
- [ ] The background remains quieter than the interactive layer.
- [ ] Ornament follows the established brass hardware vocabulary.
- [ ] The asset contributes to the feeling of a warm, inhabited universe.

**The central art-direction test:** could this object have been built by the same shipyard, repaired by the same mechanic and found aboard the same little ship as everything else on screen?

---

*I reviewed the existing `game/core/palette.gd` and verified the proposed Shunt colour values numerically. The component designs and screen layout are proposed production specifications. Finished-art accessibility testing remains to be done. No files were edited.*