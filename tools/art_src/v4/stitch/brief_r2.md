# Stitch, round 2 (Claude's review): the port from space and its motion

Your first run (brief: tools/art_src/v4/stitch/brief.md, which points to
tools/art_src/v4/new_port_common.md) stopped on a usage limit after the three venues. The venues
in game/art/rooms/stitch_{quilt,loom,drawers}.png are **accepted as they are** (lovely: the strip
light, the patchwork, the crate-sized drawers read as nobody else's). Don't repaint them.

Still to do, exactly as the briefs say:
1. **The port from space**: tools/art_src/space/port_stitch.txt and port_stitch_front.txt, 256x224,
   berth face on the left with five berths (ours `# bay x y` near y 112 + `# inside x`, four
   `# berth x y`), the woven cable web running off every edge, unfinished hulls hung deeper in.
   You may write them from a `write_space()` in tools/art_src/v4/stitch.py, as you did for
   Bramblewick in tools/art_src/v4/bramblewick.py (look at it: same header format). Use only
   tools/art_src/space/key.txt (it has every colour; don't edit it). Check with grid.py, copy the
   two _1x previews to game/art/space/port_stitch.png and port_stitch_front.png, and render a
   docking check (dray docked in our bay with her LEFT edge at bay.x + inside, courser at one
   berth, front layer over them) to docs/art/stitch/docking.png. Look at it.
2. **Motion**: tools/art_src/motion/port_stitch/ (guide lights on clock "stitch_bay", rare weld
   sparks, a shuttle on a cable), built with motion.py build port_stitch.
3. **Notes**: tools/art_src/v4/stitch/astra_out.md (venues' contents and metrics too).
Don't touch other files, game code, game/data or git.
