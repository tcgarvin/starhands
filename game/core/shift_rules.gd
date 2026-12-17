class_name ShiftRules
extends RefCounted
## Authority-side rules for a puzzle shift: replaying the action log, pay,
## the rested bonus and skill. Pure functions, so a server can run the same
## code (or a port of it) to settle a shift it didn't watch.

## Rested bonus (Tim + Codex, 13 Dec 2026). Base pay is always paid in full;
## the bonus on top tapers with active puzzle minutes and recovers while away.
## Since 15 Dec 2026 they're halves: a tired hand earns half a rested one's pay,
## as they do half the work for the ship (ShipStats rested_floor).
const FATIGUE_FULL_UNTIL := 10.0   # minutes of play at full bonus (~5 shifts)
const FATIGUE_ZERO_AT := 40.0      # minutes of play where the bonus is gone
const FATIGUE_CAP := 45.0
const RECOVER_PER_MIN := 0.2       # 1 minute of fatigue back per 5 minutes away
const BASE_SHARE := 0.5

## Fatigue after `seconds` away from puzzles.
static func recover(fatigue_min: float, seconds: int) -> float:
	return maxf(0.0, fatigue_min - RECOVER_PER_MIN * seconds / 60.0)

## How much of the rested bonus is still on offer, 0..1.
static func rested(fatigue_min: float) -> float:
	return clampf(1.0 - (fatigue_min - FATIGUE_FULL_UNTIL) / (FATIGUE_ZERO_AT - FATIGUE_FULL_UNTIL), 0.0, 1.0)

static func add_play(fatigue_min: float, seconds: float) -> float:
	return minf(FATIGUE_CAP, fatigue_min + seconds / 60.0)

## A shift's full value in credits, before the base/bonus split. `rate` is
## what the job pays a rested hand for finishing it at grade 1; half done pays
## about half, and each grade adds 4%.
const DONE := 65.0    # 20 for turning up, 30 by how much got done, 15 for finishing
static func value(grade: int, lit_share: float, cleared: bool, rate: float) -> float:
	return rate * (20.0 + 30.0 * lit_share + (15.0 if cleared else 0.0)) / DONE * (1.0 + 0.04 * (grade - 1))

static func pay(grade: int, lit_share: float, cleared: bool, fatigue_min: float, rate: float) -> Dictionary:
	var v := value(grade, lit_share, cleared, rate)
	var r := rested(fatigue_min)
	var base := roundi(v * BASE_SHARE)
	return {"base": base, "bonus": roundi(v * (BASE_SHARE + (1.0 - BASE_SHARE) * r)) - base, "rested": r}

## What a finished shift would pay a hand this rested (0..1), for job boards.
static func quote(grade: int, rate: float, rested_now: float) -> int:
	return roundi(value(grade, 1.0, true, rate) * (BASE_SHARE + (1.0 - BASE_SHARE) * rested_now))

## Replay a Shunt shift from its log. Each entry is ["m", axis, i, dir] or
## ["t"] (the clock took a charge). Returns the engine at the end, or null if
## the log contains an illegal action.
static func replay_shunt(seed: int, grade: int, log: Array) -> Shunt:
	var s := Shunt.create(seed, grade)
	for a in log:
		if s.over:
			return null
		if a[0] == "m":
			if s.act({"axis": a[1], "i": int(a[2]), "dir": int(a[3])}) == null:
				return null
		elif a[0] == "t":
			s.tick()
		else:
			return null
	return s

## Replay a Burn (Engine) shift from its log. Entries: ["s", n] run n fixed
## steps, ["r", cell] turn a section (or aim the socket), ["d", 1|0] boost
## on/off (or light it during the wait), ["w", a, b] spend the swap held on
## sections a and b. A refused tap or boost is legal
## (the screen logs only what the engine accepted, but a late duplicate is
## harmless). The shift must be over at the end. Returns the engine, or null
## if the log is malformed or runs past the end.
const BURN_MAX_STEPS := 60 * 60 * 10   # ten minutes of steps
static func replay_burn(seed: int, grade: int, log: Array) -> Burn:
	var s := Burn.create(seed, grade)
	for a in log:
		if not (a is Array) or a.is_empty():
			return null
		match String(a[0]):
			"s":
				var n := int(a[1])
				if n < 0 or s.steps + n > BURN_MAX_STEPS or not s.live():
					return null
				s.advance(n)
			"r":
				if not s.live():
					return null
				s.rotate(int(a[1]))
			"d":
				if not s.live():
					return null
				s.boost(int(a[1]) != 0)
			"w":
				if not s.live() or a.size() < 3:
					return null
				s.swap(int(a[1]), int(a[2]))
			_:
				return null
	return s

## Replay a Sweep (Helm) shift from its log. Entries: ["s", n] run n fixed
## steps (the sweep clock), ["m", cell] mark or unmark a sector, ["l"] lock
## the sweep's marks. A refused mark or lock is harmless. Returns the engine,
## or null if the log is malformed or runs past the end.
const SWEEP_MAX_STEPS := 60 * 60 * 15
static func replay_sweep(seed: int, grade: int, log: Array) -> Sweep:
	var s := Sweep.create(seed, grade)
	for a in log:
		if not (a is Array) or a.is_empty() or not s.live():
			return null
		match String(a[0]):
			"s":
				var n := int(a[1])
				if n < 0 or s.steps + n > SWEEP_MAX_STEPS:
					return null
				s.advance(n)
			"m":
				s.mark(int(a[1]))
			"l":
				s.lock()
			_:
				return null
	return s

## Replay a Hoist (Cargo) shift from its log. Entries: ["s", n] run n fixed
## steps (the lift clock), ["m", id, x] slide crate id to x, ["p"] pass (the
## next tier now). cap is the most gold crates dealt (what was left on her
## manifest when the shift began). A refused slide is illegal here: the screen
## logs only slides the engine took. Returns the engine, or null if the log
## is malformed or runs past the end.
const HOIST_MAX_STEPS := 60 * 60 * 20
static func replay_hoist(seed: int, grade: int, log: Array, cap := 0) -> Hoist:
	var s := Hoist.create(seed, grade, cap)
	for a in log:
		if not (a is Array) or a.is_empty() or not s.live():
			return null
		match String(a[0]):
			"s":
				var n := int(a[1])
				if n < 0 or s.steps + n > HOIST_MAX_STEPS:
					return null
				s.advance(n)
			"m":
				if a.size() < 3 or s.move(int(a[1]), int(a[2])) == null:
					return null
			"p":
				s.pass_tier()
			_:
				return null
	return s

## Replay a Hew (Mining) shift from its log. Entries: ["s", n] run n fixed
## steps (the grapple clock), ["c", cell] cut the seam there, ["t", dir]
## turn the rock. A refused cut is illegal (the screen logs only cuts the
## engine took); a refused turn is harmless. cap is the most scoops (what was
## left of her hopper). Returns the engine, or null if the log is malformed
## or runs past the end.
const HEW_MAX_STEPS := 60 * 60 * 12
static func replay_hew(seed: int, grade: int, log: Array, cap := 0) -> Hew:
	var s := Hew.create(seed, grade, cap)
	for a in log:
		if not (a is Array) or a.is_empty() or not s.live():
			return null
		match String(a[0]):
			"s":
				var n := int(a[1])
				if n < 0 or s.steps + n > HEW_MAX_STEPS:
					return null
				s.advance(n)
			"c":
				if a.size() < 2 or s.cut(int(a[1])) == null:
					return null
			"t":
				if a.size() >= 2:
					s.turn(int(a[1]))
			_:
				return null
	return s
