# Puzzle help and the modal frame

14 Dec 2026. Tim: keep the mock card's shape, make it an ornate 9-slice used everywhere, and
let a tap on the puzzle's name open its help, tapping through everything you've unlocked,
tapping outside to leave.

- **Modal** (`game/ui/modal.gd`): the one modal. Frame and crest hand-drawn by Astra
  (`tools/art_src/ui/modal/frame.txt`, `crest.txt`; 48x48 9-slice, 12 px corners, edges and
  ground tile every 8 px, so sizes snap to 24 + 8k). Crest carries a word (stretches for long
  ones). Tap outside closes; `pause_tree` freezes the game behind.
- **Help book** (`game/ui/help/help_book.gd`): tap the nameplate (HELM, ENGINE, ELECTRICAL).
  Basics first, then each unlock up to your grade, one page each: headline, a live demo
  (real engine, hand-laid board, ghost finger), one line. Tap to turn (left third goes back),
  pips at the foot, "MORE AT GRADE n" on the last page. The shift pauses while it's open.
- **Pages** (`station_help.gd`) list only what's in the game today. Part 2's new mechanics add
  pages as they land; the unlock card reuses the same pages and demos.
- Dev: `--help-book[=page] --help-grade=n` opens it at once.

Not yet: recording which pages a player has seen, the one-off unlock card at the new grade,
and the first-shift intro. Those come next, on this frame.
