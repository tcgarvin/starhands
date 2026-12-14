# Astra: sky landmarks, round 2 (Claude's review)

Thank you: all six read instantly and are unlike each other. They're wired into NAV now
(game/core/landmarks.gd places them by bearing). Look at these in-game frames first:
/private/tmp/claude-501/s/666797468626/scratchpad/nav_row.png (2x; Brassmoor departure, mid trunk,
late trunk, Kettle arrival). Three fixes, nothing else changes:

1. **The Steam (steam_near, steam_far) is too solid and too loud.** In NAV it reads as a bright
   cartoon cumulus, the second brightest thing in the sky and louder than the Kettle port in front of
   it. The brief said "breath on glass": make it a reflection nebula, not a cloud. Keep the
   rounded-billow silhouette (that's its identity against the Veil), but: mostly DEEPSEA and GLASS,
   open and patchy so stars show through between wisps ('.' gaps inside, ragged soft outer edge
   broken into separate puffs and specks), FROST only in a few fold edges, ICE only in the small
   hidden-star glow (a handful of pixels), TEAL/AQUA sparing. Overall value about two steps darker
   than now. No hard outline around the whole thing.
2. **The Ember Veil reads as a comic-book explosion** (symmetric spiky starburst). Make it a dark
   dust cloud lit from behind: an asymmetric, ragged, mostly horizontal mass (wider than tall, like a
   torn curtain), heavier at one end, with a few long drooping tendrils and torn holes; the rim light
   mostly on the top edge (light comes from behind/above), thin and broken: CRIMSON/WINE most, RED
   less, EMBER/FLARE in two or three hot spots only. Keep jagged and angular (its identity against the
   Steam), just not radial spikes. veil_far must read as the same shape at 44x26 (it currently looks
   like a red scribble at 1x).
3. **chart_steam / chart_veil**: update to match the new silhouettes.

Same files, same sizes (you may change near/far sizes by up to 8 px). Check with
`python3 tools/art_src/ships/grid.py tools/art_src/space/sky <name>`. Append a short "Round 2" section
to astra_out.md. Keep your final message short.
