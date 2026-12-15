# Astra: Undertow, round 2 (Claude's review)

Your first run painted all three venues and the port from space before it was cut off, and they
are accepted and in the game (commit 74be1e7): read `tools/art_src/v4/undertow/brief.md` again for
the rules, and look at `docs/art/undertow/review.png` and `docking.png`. They read instantly as
Undertow at a quarter size, and the Lock draining round the Dray is lovely. Three things are left.
Touch only Undertow's files (`tools/art_src/v4/undertow.py`, `tools/art_src/v4/undertow/`,
`tools/art_src/motion/port_undertow/`, and the PNGs and jsons they write), never key.txt or git.

1. **The Tubes' price slate shows numbers (FUEL 18, RATIONS 08 ...).** Real prices change all day
   and are shown under the picture, so painted figures will be wrong most of the time. Keep the
   slate and the five names, but replace the figures with something that doesn't read as a price
   (chalk tally ticks, arrows, a capsule count, smudges), as Bellweather's market does with marks.
   Keep RATIONS picked out as the thing Undertow makes. Re-run `python3 tools/art_src/v4/undertow.py`.
   Check that the Lock and the Listening Room come out byte-identical (or explain why not).
2. **Guide lights for the port from space** (`tools/art_src/motion/port_undertow/`): as in the
   common brief and Bellweather's `tools/art_src/motion/port_bellweather/props.json` (loops on a
   shared clock "undertow_bay", staggered per berth): each lock mouth's LIME guide lamps pulse, plus
   one or two rare, slow signs of life in Undertow's character (a capsule rising in a tube, a lobe's
   window run dimming, the big shadow's eye, a shoal flicker). Subtle, small, long holds. Build with
   `python3 tools/art_src/motion/motion.py build port_undertow` and fix everything it prints.
3. **Notes**: write `tools/art_src/v4/undertow/astra_out.md` (per painting: props with sizes, light
   sources, metrics; the bay/inside/berth numbers; what moves; anything you'd like Tim to look at).

Then `tools/art_lint.sh game/art/rooms game/art/space game/art/motion` must pass. Keep your final
message short.
