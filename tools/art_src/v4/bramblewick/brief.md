# Brief for Astra: Bramblewick (id bramblewick), all its art

Read `tools/art_src/v4/new_port_common.md` first and follow it; this page is only what is
particular to Bramblewick. Your code file is `tools/art_src/v4/bramblewick.py`; notes and any
scratch in `tools/art_src/v4/bramblewick/`.

## Who Bramblewick is
In the Orchard, old settled space. **A living tree grown in vacuum; people live between its
roots.** A colossal sealed tree: its bark is the hull, its roots the streets. Homes, galleries and
lofts are tucked into the hollows and forks between roots and up into the knuckles of the limbs;
resin-sealed membranes and old grafted glazing keep the air in. It makes **crops** from fruiting
chambers (see docs/map10/README.md). Pickers, climbers, children in the roots.

- **Primary MOSS (BOG MOSS OLIVE LICHEN)**, secondary **COCOA (ESPRESSO COCOA BRONZE TAWNY)**:
  bark, root wood, polished handholds, leather. **Accent PLUM**: fruit, the deep shade, a few cloths.
  Not GREEN/YELLOW as dominant (Sunstead, the other farm port, owns them: Bramblewick must never look
  like Sunstead's bright glass vaults). Not DEEP/ASH (Cinder's rock). A little LIME or FERN for new
  leaf tips, SAND or BONE for baskets and rope, is fine in support.
- **Shape family: forks, knuckles, branching fingers.** Nothing is straight or arched: everything
  splits, Y and fork shapes, burls and knuckled joints, roots that branch into finger roots, limbs
  that fork into twigs. Furniture is grown or lashed from forked branches. Not Sunstead's parallel
  arches, not Brassmoor's curves, not Cinder's angular bracing.
- **Key light: broken light through leaves, deep shade.** Dappled: small irregular patches and
  shafts of warm-green light falling through the canopy/membrane overhead onto bark and floor; most
  of the room in deep MOSS/BOG shade. Darker than Sunstead by a lot, lighter than Cinder. Small warm
  hanging lamps (seed-pod lanterns?) as secondary emissives.
- **Outside**: roots running off into space, drifting seed pods (the port's own sky marker).
- **Band skin: MOSS and BRONZE** (e.g. a MOSS face with a BRONZE trim line). Its button skin is in
  game/data/locations/bramblewick.json (normal MOSS/OLIVE/BOG, pressed BRONZE/TAWNY/COCOA).

## The three venues
1. **The Swing** (social, `bramblewick_swing`, full): hammocks strung between roots. A hollow among
   great forked roots, hammocks and rope swings slung from the forks at different heights (one
   occupied by a blanket and a dangling boot, one swaying), a root-knuckle bar or a cider cask in a
   fork, cups hung on finger-roots, a ladder of lashed branches, a child's toy, fruit bowls (PLUM
   fruit), dapple light spots on the floor. Not Kettle's round low cantina, not a bar counter hall.
2. **The Tendrils** (ships, `bramblewick_tendrils`, mixed): grappling tendrils close round each hull.
   The player's ship (Foundry livery, readable) held in mid-air by living tendrils that have curled
   round her hull from the forked root mouth, like fingers holding a seed; a root gangway (a broad
   flattened root with a handrail of lashed twigs) leading to her hatch; open space beyond through
   the root mouth with drifting seed pods and more roots running off into the dark: give that
   opening a `windows` entry (pure VOID sky). Not a gantry (Brassmoor), not hose booms (Kettle), not
   pads (Sunstead), not a rail cradle (Cinder). Sap lines, a tendril tender's hook pole, crate of
   pods waiting to load.
3. **Hanging Baskets** (trade, `bramblewick_baskets`, mixed): pick-your-own. Baskets and nets hang on
   ropes and pulleys from a fruiting limb heavy with fruit pods; a picker's ladder against a fork; a
   tally board/price slate for crops and what it buys (fuel, parts; rations); a hanging spring
   scale; loose fruit and a dropped glove; a basket halfway up on its rope. Not Sunstead's sacks,
   scales and seed library wall; not a counter hatch. The fruit is the colour accent here.

## The port from space
A gargantuan tree seen at its root end: a vast knuckled mass of bark (COCOA/ESPRESSO with MOSS
growth and LICHEN highlights) whose roots fork and fork again off every edge. The berth face is
the left edge of the root mass: **each berth is a fork where tendrils curl out to hold a ship**
(the front layer is the near tendrils wrapping over a moored hull). Scale cues: rows of tiny lit
windows (warm dapple light) in the bark, galleries between roots, little hanging pods, a few
seed pods drifting off. Motion: berth guide lights (glow-pods at each fork) on "bramblewick_bay";
rare signs of life: a window lighting, a seed pod lamp swaying, a tendril twitch.
