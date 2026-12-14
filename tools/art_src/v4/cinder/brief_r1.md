# Cinder Cut, revision 1 (Claude's review)

You painted Cinder Cut (read tools/art_src/v4/cinder/brief.md and your astra_out.md, code in
tools/art_src/v4/cinder.py). Lovely work: the Lamp Room and Assay Office are accepted as they are,
and the Ember Veil through the Mouth is exactly right. Two changes, then re-render everything.

1. **The Mouth: the tug reads as a rail locomotive, not a spaceship.** At 1x and quarter size she
   is a brown box with wheels on her hull, and she disappears into the DEEP rock. She is the
   focal point of the ships venue and she is the player's ship, so she keeps her own livery: look
   at game/art/ships/foundry_tug/nav.png (and how venues.py paints her in brassmoor_docks): the
   pointed nose with the visor, the green side pods, the engine block at the back, the orange
   (COPPER/BRASS/ORANGE) hull. Paint that ship, at about the same size as now, lit by the port's
   red lamps (red spill on her underside and the lit flank, darker than at Brassmoor) so she
   still belongs in the cave. Her wheels go: she rests on the rail cradle (bogies, angled
   saddles, chocks) which sits clearly under her hull, so it reads "ship in a rail cradle". Keep
   the nose clear of the cutter arc so the arc stays its own focal accent. She should be the
   brightest, warmest mass in the lower half, with value separation from the rock in greyscale.

2. **Port exterior bay numbers: use the current code's convention.** In game/ui/ship_view.gd the
   tug's centre ends at bay.x + inside + width/2, i.e. `inside` is how far her left edge goes in.
   Change both grids' header to the value that gives your bottom-left docking pose (you said 12),
   and redo docs/art/cinder/docking.png with that pose only plus the empty bay.

Do not edit venues.py or rooms.py. Re-run tools/art_lint.sh game/art/rooms game/art/space and
metrics. Re-render docs/art/cinder/review.png. Update astra_out.md (Mouth section, bay numbers,
metrics table) and keep the final message short.
