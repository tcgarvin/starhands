# Bramblewick, round 2 (Claude's review): motion and notes

Your first run (brief: tools/art_src/v4/bramblewick/brief.md, which points to
tools/art_src/v4/new_port_common.md) stopped on a usage limit just after writing the port from
space. The three venues and port_bramblewick(_front) are **accepted as they are** (the dapple, the
tendril-held Dray and the fork berths are exactly Bramblewick). Don't repaint them. Note for the
record: in game the Dray docks with her LEFT edge at bay.x + inside (30 + 49 = 79); if that isn't
the pose you meant inside the cleft, fix `# inside` and say so.

Still to do:
1. Copy tools/art_src/space/preview/port_bramblewick_1x.png and port_bramblewick_front_1x.png to
   game/art/space/port_bramblewick.png and port_bramblewick_front.png (run grid.py first), and
   render a docking check (dray docked as above, a courser at one berth, front layer over them)
   to docs/art/bramblewick/docking.png. Look at it.
2. **Motion**: tools/art_src/motion/port_bramblewick/ (glow-pod guide lights on clock
   "bramblewick_bay" staggered across the five forks, a window lighting now and then, a pod lamp
   swaying, a tendril twitch), built with motion.py build port_bramblewick.
3. **Notes**: tools/art_src/v4/bramblewick/astra_out.md (venues' contents and metrics too).
Don't touch other files, game code, game/data or git.
