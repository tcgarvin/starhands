# Damage and repair: options for Tim (18 Dec 2026)

Fable reconciling `fable-take.md` and `codex-take.md`. Ideas are marked (F), (C) or (both). Nothing built.

## Where we agree

- **Named faults, not hull points** (both). "Gash, port quarter." Each has a place on the hull, its own damage art and an amount of work. The hidden hull plate lights up.
- **She flies exactly as well as before** (both). Damage is a debt that comes due in port, never a penalty underway.
- **Damage only from risk the captain chose** (both). First source: a rich, dangerous mining field with the strike chance on its card. Later rough lanes, then combat. Never from wear, a dice roll or a hand playing badly.
- **Port gate beside Cargo** (both). Robots start repairs the moment she lands, alongside loading; she casts off when both are done, so light damage hides inside the normal dwell. Hands each get their own board and draw down one shared job. Show both clocks.
- **Dry dock for the bad ones** (both). A capped job (F), visibly hauled out with scaffolding (C), on ALL WORK so it draws hands (both).
- **Idle and griefing** (both). Robots are free labour, parts are the cost. A ship is never stranded. A visiting hand can never cause damage, spoil a board or hold departure open.
- **Repair is hull and structure only**; a struck wheel stays Balance's (F).

## Where we differ

**The puzzle.**
Stitch (C): a close-up of a cracked plate with stars showing through. Put a thumb on a stud and draw one continuous weld along the branching crack. Crossing a fresh seam overheats the torch; lifting to re-strike costs time. The game is finding the long stroke that closes it in one go.
Patch (F): a ragged hole in a grid, a rack of three polyomino plates, drag and rotate to fill it exactly, scrap a useless plate at a cost in parts.
My pick: **Stitch leads.** It is quicker per board, it is one gesture, and molten metal following your thumb is the most phone-native thing either of us proposed. Patch is deeper but slower, and its spatial shuffling sits closer to Hoist than I admitted. My honest worry about Stitch is that one-stroke puzzles have a rule (start at an odd junction) and may go flat once you know it. Only a prototype settles that.
They also fit different damage: a crack is welded, a hole is plated (option 3).

**In-flight repair.**
Codex: a hand with a field kit can do everything short of a final dock inspection, which fits inside loading. Fable: cap at half of each fault so the dock crowd still has work.
My pick: **Codex's, for ordinary faults.** A bored hand in flight is the person we most want to give a job, and "bring her home ready to sail" is a better reward than "half done". Keep my cap only for dry-dock faults, so a wreck is still an occasion at the port. Robots never repair in flight (both).

**Paying, and the absent owner.**
Codex: the bill is capped and reserved when the captain chooses the risk; the robot captain never volunteers for danger. Fable: parts bought at port price on arrival, with a free slow jury-rig if she cannot pay.
My pick: **Codex's.** A reserved bill means no surprise and no stranded ship, so the jury-rig is not needed. Two things of mine survive: parts come from the crates she already carries, and hands waste less than robots, so hand repair is cheaper as well as quicker. If an owner leaves standing orders for a risky field, the robot captain follows them only while the reserve can be funded, then falls back to safe work.

## Options

1. **Stitch only.** One repair puzzle; every fault is a run of cracked plates.
2. **Patch only.** One repair puzzle; every fault is a hole to plate.
3. **Two kinds of damage.** Cracks are Stitch: light, common, fixable underway with a field kit. Holes are Patch: heavy, yard-only, the dry dock game.
4. **One board, two phases.** Plate the hole (Patch), then weld the seams your plates left (Stitch), so tidy packing makes an easy weld. Clever, but the longest board.

## Recommendation

**Option 3 as the destination, built Stitch first.** Ship the damage model with cracks and Stitch alone; add holes and Patch when dry dock and combat arrive. Take the three Codex picks above. And take Codex's best caution: put the puzzle on a damaged NPC freighter in the yard before building any damage system, and see whether hands go there by choice.

## First prototype

One low-fi HTML page in the style of `docs/maintenance/proto/balance.html`, with **both puzzles as tabs**, six boards each, a cooling timer and a score.

It should answer:
- Is Stitch still fun on board six, once you know the odd-junction trick? Do loops, awkward starts and the overheat rule keep it alive?
- Does drawing with a thumb feel good, with generous snapping, or does the thumb hide the crack?
- Does Patch's drag-and-rotate work at phone size, and does a bad rack feel unfair?
- Seconds per board for each, and which one you start again unprompted.

If Stitch passes, Patch waits for dry dock. If Stitch goes flat, Patch leads and option 2 is the answer.

## Codex's sign-off (codex-review.md)

Codex signs off on the direction with three changes:
1. **Recommend option 1 (Stitch everywhere), and let option 3 earn its way in.** The dry-dock wreck is the biggest repair occasion in the game; it would be a shame if it were the one place the favourite puzzle can't be played.
2. **Make the fewest strikes the game.** Most crack shapes need more than one stroke (even a Y has four odd junctions), so each plate gets a par for strikes, shows where you went wrong, and invites a replay. The cooling bonus stays gentle so you can look ahead.
3. **Prototype Stitch alone**, spending Patch's budget on how the weld feels under a thumb: six deliberately different plates, then a fresh one, a replay to beat par, or leave. Patch gets the same audition only if Stitch fails.

Correction from Codex: the robot captain never takes a ship into a risky field while the owner is away, even with a funded reserve (standing orders would turn an occasional adventure into a recurring bill). That replaces the last sentence of "Paying" above.

## Where it lands (Claude)

Both now agree on the next step: a Stitch-only prototype with par strikes. The one open point, Stitch everywhere (option 1) vs cracks and holes as two puzzles (option 3), only matters once dry dock and combat exist, and the prototype will inform it.
