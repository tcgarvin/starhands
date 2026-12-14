# Brief for Astra: Sunstead from outside (port exterior and its front layer)

You hand-drew `tools/art_src/space/port_brassmoor.txt` / `_front.txt` (a ring station) and
`port_kettle.txt` / `_front.txt` (a refinery of pressure tanks). Same format, same tool, a new
port. Read `docs/art/locations.md` (the register: Sunstead's column) and
`docs/economy/README.md` ("The map and the sky") first, and look at
`tools/art_src/space/preview/port_*.png`.

Sunstead: a glasshouse farm ring turning slowly under an artificial summer, sunward of
Brassmoor. Shape family: long parallel arches (glass barrel vaults, ribs, trellis, terraces).
Outside: mirror petals that throw sunlight into the glass. Dominant ramps GREEN (PINE LEAF GREEN
MINT) and YELLOW (OCHRE MUSTARD LEMON YELLOW), accent SAND (DUNE SAND PARCHMENT BONE). Glass may
use ICE/FROST/SKY tints with green inside. Structure frames can use light neutrals (MIST, PALE,
CHALK) so it reads lit by the sun; NAVY darks only for the shadow side and outlines. It must be
the brightest, warmest-lit port seen from space: the Lamp is behind/above it, so the sunward
side (top) is lit hard white-gold and the far side falls into green-olive shadow.

Silhouette must be unmistakable next to Brassmoor (a flat ellipse ring with a hub and spires)
and Kettle (clustered fat tanks). Suggestion, your call: a long horizontal spine of parallel
glass vaults (several barrel greenhouses side by side, ribs visible, rows of green inside),
with a fan of mirror petals opening above it like a flower or a solar sail toward the Lamp,
and a docking bay mouth on the LEFT end, as at the other ports.

Files to write:
- `tools/art_src/space/port_sunstead.txt` and `tools/art_src/space/port_sunstead_front.txt`.
  Same "w h" header and `# bay x y` / `# inside x` notes as the others (bay: where a docking
  ship's nose centreline enters, inside: the x past which her tail is out of sight). Size about
  110-130 wide, 90-110 tall. The front layer holds only what is drawn over a ship docking in the
  bay (the near lip of the bay mouth, a pad arm), the rest '.'.
- If you need colours not in `tools/art_src/space/key.txt`, ADD letters for them at the end of
  key.txt (do not change existing letters; other ports use them). Unused letters are fine.
- Check: `python3 tools/art_src/ships/grid.py tools/art_src/space port_sunstead port_sunstead_front`
  must report no problems; look at `tools/art_src/space/preview/port_sunstead.png` and the
  silhouette it shows, next to the Brassmoor and Kettle previews.

Then write `tools/art_src/space/sunstead_out.md`: what you drew, bay numbers, anything left.
Do not touch the motion layer (that comes later), and do not commit.
