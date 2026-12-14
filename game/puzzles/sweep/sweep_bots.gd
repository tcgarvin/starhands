class_name SweepBots
extends RefCounted
## Bots for Sweep, ported from Hunch's simulator (knowledge/claude/hunch-sim.js).
## They play through the same log a screen keeps, so a bot shift settles
## exactly like a person's.
##   casual   reads one reading at a time and overlooks 3 in 10 of what it
##            gives away (a first-timer)
##   plain    reads one reading at a time
##   patient  perfect logic: locks only what's proved, else the likeliest
##   bold     perfect logic, locks every sector at 80% or better

const BOTS := {
	"casual": {"local": true, "th": 1.0, "slip": 0.3, "secs": 14.0},
	"plain": {"local": true, "th": 1.0, "slip": 0.0, "secs": 10.0},
	"patient": {"local": false, "th": 1.0, "slip": 0.0, "secs": 12.0},
	"bold": {"local": false, "th": 0.8, "slip": 0.0, "secs": 9.0},
}

static func _free(s: Sweep) -> Array:
	var o := []
	for i in s.n:
		if s.st[i] == 0 and s.flag[i] == 0:
			o.append(i)
	return o

## What one reading says about a sector, taking the strongest one beside it.
static func local_odds(s: Sweep) -> Dictionary:
	var k := s.constraints()
	var pr := {}
	var base := float(s.hand()) / maxf(1, k.hidden.size())
	for c in k.hidden:
		pr[c] = -1.0
	for co in k.cons:
		var v: float = float(co.need) / co.cells.size()
		for c in co.cells:
			if v == 0.0 and not co.ge:
				pr[c] = 0.0
			elif pr[c] != 0.0 and (pr[c] < 0.0 or v > pr[c]):
				pr[c] = v
	for c in k.hidden:
		if pr[c] < 0.0:
			pr[c] = base
	return pr

static func _top(pr: Dictionary, cells: Array, k: int) -> Array:
	var c := cells.duplicate()
	c.sort_custom(func(a, b): return pr.get(a, 0.0) > pr.get(b, 0.0) or (pr.get(a, 0.0) == pr.get(b, 0.0) and a < b))
	return c.slice(0, k)

## The sectors a bot marks this sweep.
static func pick(s: Sweep, bot: Dictionary, rng: RandomNumberGenerator) -> Array:
	var pr := local_odds(s) if bot.local else s.probs(400000)
	if pr.is_empty():
		pr = local_odds(s)
	var fr := _free(s)
	var hn := s.hand()
	if s.last_wave():
		return _top(pr, fr, hn)
	var th: float = bot.th - 1e-9
	var out := _top(pr, fr.filter(func(c): return pr.get(c, 0.0) >= th), hn)
	if out.is_empty():
		out = _top(pr, fr, 1)
	if bot.slip > 0.0 and out.size() > 1:
		var kept := out.filter(func(_c): return rng.randf() >= bot.slip)
		out = kept if not kept.is_empty() else out.slice(0, 1)
	return out

## One whole shift: returns {won, share, spare, right, mines, t, log}.
static func play(bot_name: String, seed: int, grade: int) -> Dictionary:
	var bot: Dictionary = BOTS[bot_name]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var s := Sweep.create(seed, grade)
	var log := []
	while s.live():
		var wait := int(bot.secs * (0.7 + 0.6 * rng.randf()) / Sweep.STEP)
		wait = mini(wait, int(s.clock / Sweep.STEP) - 2)
		if wait > 0:
			s.advance(wait)
			log.append(["s", wait])
		for c in pick(s, bot, rng):
			if s.mark(c).ok:
				log.append(["m", c])
		s.lock()
		log.append(["l"])
	return {"won": s.cleared(), "share": s.share(), "spare": s.spare_share(), "right": s.right, "mines": s.mines,
		"t": s.steps * Sweep.STEP, "waves": s.turn, "log": log}
