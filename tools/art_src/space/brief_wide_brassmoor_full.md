# Brief for Astra: widen your port to 256 (round 2b)

Your 176x224 station-scale redraw of this port is accepted (well done). One problem found in the
game: on wider screens the station's RIGHT edge comes into view when the ship is docking, and the
station must never end. Widen it to **256 wide x 224 tall**:
- Keep columns 0-175 of `port_brassmoor.txt` and `port_brassmoor_front.txt` EXACTLY as they are (the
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
- Check with `python3 tools/art_src/ships/grid.py tools/art_src/space port_brassmoor port_brassmoor_front`
  (both ok) and LOOK at preview/port_brassmoor.png. Do not touch key.txt or any other file, or git.
  Append a short "widened" note to big_brassmoor_out.md.

Your port: id brassmoor.
## Your port: Brassmoor (id brassmoor)
The hub: a huge ring station, crowded and busy. Dominant NAVY (VOID NIGHT DUSK SLATE) and BRASS
(RUST COPPER BRASS GOLD), accent PLUM. Shape family: big curves (the ring, round windows, gantry
arches). Light: warm lamp pools in the dark. Outside: the great ring curving away, traffic. Its
ships venue is a gantry berth. At this scale: we see a section of the ring's rim/hull face, its
great curve sweeping up and away (top) and down (bottom), berths as round-mouthed bays under brass
gantry arches stacked along the rim, round portholes in long curved rows, spokes or a hub's
curve vanishing to the right.
