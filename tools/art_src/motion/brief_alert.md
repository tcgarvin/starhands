## This run: make red alert read, aboard the tug

I looked at the deck rooms in the real game with red alert on (`--alert`). The engine room's alarm is a
3x2 lamp at 110,53: at phone size it doesn't read at all. Tim: "The ship might go into red alert in
some situations, which would impact basically all the rooms." He also said it's not special: each
room decides how it reacts, and a room with no place for an alarm lamp ignores it.

Calm-state subtlety stays as it is. But alert is a real state change, so it's allowed to be noticed:
- Give the rooms that have (or could plausibly have) a place for one a proper alarm: a caged beacon
  on a bulkhead or ceiling, big enough to read at 1x on a phone (think 5-9 px), rotating or pulsing,
  on the shared "alert" clock so every room pulses in step.
- A few pixels of cheap red spill around the lamp (on the wall, a pipe, the floor below) are welcome
  if they're cheap; no whole-room tints.
- Revisit all seven rooms (foundry_tug/deck_*): engine, cargo, bunks, galley, hall, forepeak, helm.
  Keep every existing calm prop. Don't animate the helm's scope glass.
- Rebuild each with motion.py build and update each astra_out.md.
