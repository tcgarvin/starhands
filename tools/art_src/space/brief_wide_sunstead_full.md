# Brief for Astra: widen your port to 256 (round 2b)

Your 176x224 station-scale redraw of this port is accepted (well done). One problem found in the
game: on wider screens the station's RIGHT edge comes into view when the ship is docking, and the
station must never end. Widen it to **256 wide x 224 tall**:
- Keep columns 0-175 of `port_sunstead.txt` and `port_sunstead_front.txt` EXACTLY as they are (the
  bay, berth notes and a motion layer being drawn right now depend on those pixels). Change only
  the header to `256 224` and append 80 new columns to every row.
- The new columns continue the station deeper inward, in the same hand, same ramps, same light,
  same shape family: more of the structure, not a repeat strip. Something worth seeing deeper in
  (Brassmoor: the ring's inner curve and a spoke; Kettle: the spar and the next tank rank;
  Sunstead: vault interiors and a terrace stair; Cinder: deeper shafts and a hoist frame). It
  must still be cut off at the right, top and bottom edges ("carries on"). Keep it quieter than
  the berth face so the eye stays on the berths.
- Front layer: the new 80 columns are all '.' unless something there should pass in front of a
  ship (it shouldn't).
- Check with `python3 tools/art_src/ships/grid.py tools/art_src/space port_sunstead port_sunstead_front`
  (both ok) and LOOK at preview/port_sunstead.png. Do not touch key.txt or any other file, or git.
  Append a short "widened" note to big_sunstead_out.md.

Your port: id sunstead.
## Your port: Sunstead (id sunstead)
A glasshouse farm ring under an artificial summer, sunward. Dominant GREEN (PINE LEAF GREEN MINT)
and YELLOW (OCHRE MUSTARD LEMON YELLOW), accent SAND (DUNE SAND PARCHMENT BONE); glass may use
ICE/FROST/SKY tints with green inside; frames light neutrals (MIST PALE CHALK) lit by the sun;
NAVY darks only for shadow and outlines. Brightest port in the game, lit hard white-gold from the
top (the Lamp), far side green-olive shadow. Shape family: long parallel arches (glass barrel
vaults, ribs, trellis, terraces). Its ships venue is the Landing Terrace: pads among planters,
open to the vault. At this scale: tiers of enormous glass vaults (rows of crops inside) stepping
up and down off frame, the berths as landing terraces/pads cut into the vault ends with planters
and pad lights, mirror petal edges catching light at the top edge.
