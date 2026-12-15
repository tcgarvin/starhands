# Brief for Astra: widen your port to 256 (round 2b)

Your 176x224 station-scale redraw of this port is accepted (well done). One problem found in the
game: on wider screens the station's RIGHT edge comes into view when the ship is docking, and the
station must never end. Widen it to **256 wide x 224 tall**:
- Keep columns 0-175 of `port_cinder.txt` and `port_cinder_front.txt` EXACTLY as they are (the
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
- Check with `python3 tools/art_src/ships/grid.py tools/art_src/space port_cinder port_cinder_front`
  (both ok) and LOOK at preview/port_cinder.png. Do not touch key.txt or any other file, or git.
  Append a short "widened" note to big_cinder_out.md.

Your port: id cinder.
## Your port: Cinder Cut (id cinder)
A mining settlement inside the hollowed end of an asteroid. Dominant DEEP (SABLE UMBER MAHOGANY
MOCHA) and ASH (CHAR ASH STONE CHALK), accent RED (WINE CRIMSON RED ROSE), CYAN only for cutter
arcs. Shape family: jagged rock and diagonals (shafts, timber and iron bracing, cages). Light:
the darkest port; red work lamps, headlamps, white arc flashes. No windows: the cut's mouth onto
the belt. Its ships venue is The Mouth: ships cradle on rails just inside the rock. At this scale:
a vast jagged rock face filling the frame, many cut mouths/shafts at different heights, each
braced with timber and iron, with rail cradles just inside lit by red lamps; scaffold, cages and
cable runs climbing the rock between them; the rock carries on past every edge.
