# Round 2 for your berth close-up: open the mouth to space

You drew `dock_<id>.txt` (your port is named at the end). It's in the game now and it looks great
moored. One thing breaks: casting off, she backs straight out of the berth to the LEFT until her
nose is just clear of the `# mouth`, and then the berth dissolves away (arriving, the reverse).
While she's backing out, the painting's left edge (x = 0) slides across the picture, and because
your painting is solid there, it shows as a hard straight vertical cut with stars beside it.
(My brief told some of you to fill every pixel; that was my mistake.)

Fix: everything left of the mouth is the outside of your port, i.e. space ('.'; the game draws stars
there). Keep the structure that frames the mouth (its lips, lights, piers, the walls running on
above and below the slot), but end it in a ragged, in-character edge well before x = 0, and leave
at least x 0-12 entirely '.'. The berth's own walls above and below her may run off the top and
bottom edges as now. Keep `# back` and `# mouth` unless you must move the mouth; if you do, say so.
Apply the same to `dock_<id>_front.txt` if anything there reaches x < 12, and re-run your motion
crops/builds if any prop sits where you changed pixels (`motion.py build` must stay clean).
Then re-export both PNGs to game/art/space (as before), re-check with grid.py, and LOOK: make a
strip of her (dray top.png) backing out in 5 steps to the mouth and check nothing reads as a cut.
Write ONLY your own port's files. Append a short "Round 2" section to `<id>_out.md`.


Your port: bellweather (id `bellweather`).
