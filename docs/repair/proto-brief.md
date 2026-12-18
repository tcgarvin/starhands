# Stitch prototype: spec brief

Tim (18 Dec): "I'm interested in seeing the repair game too." Build a rough playable Stitch page, like the Balance prototype (docs/maintenance/proto/balance.html, spec docs/maintenance/proto-spec.md): single self-contained HTML, canvas, phone-first portrait, Help sheet, grade + plate counter + score, end banner, six plates a shift.

Read docs/repair/repair.md (incl. Codex's sign-off), codex-take.md, codex-review.md.

Agreed shape: close-up of a cracked hull plate, stars sliding behind the cracks. Brass weld studs at crack ends and junctions. Thumb down on a stud and draw a continuous weld along the cracks (generous snapping to the crack graph). The game is closing every crack in the fewest strikes; each plate has a par = minimum strikes (odd-junction count / 2, at least 1). Torch cools / workpiece clock as a gentle time element. Molten orange cooling to silver; last pinprick of starlight vanishes, clunk.

Write a concrete, buildable spec, under 700 words, fun first:
- The exact rules: what a stroke may do (retrace a welded seam? cross a fresh seam = overheat? what overheating costs), what lifting costs, how strikes are counted, undo/reset of a plate.
- The time element and scoring (balanced pass, par, marks). Gentle.
- The six plates of a shift for grades 1-3ish, described so a generator or hand-authored list can make them: shapes deliberately different (straight crack, fork, loop, two separate cracks, a bridge that strands you, etc.). Say whether hand-authored or generated.
- After board six: fresh plate / replay to beat par / leave (Codex's test).
- Feel on a phone: thumb offset or magnifier so the thumb doesn't hide the crack; snapping; sounds optional (WebAudio beeps fine).
- What the Help toggles should be, if you two disagree on something.
