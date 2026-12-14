class_name HoistBots
extends RefCounted
## Bots for calibrating Hoist (Logjam's, ported): "one" looks one move
## ahead; "first" plays 60% random (a first-timer stand-in); "mix" 30%
## random; "random". Bots never pass, and `slow` is the share of moves where
## the clock sends the tier up first (a person thinking).

static func eval_state(s: Hoist) -> float:
	if s.over:
		return -1e7
	var g := s.grid()
	var top := s.h
	var cells := 0
	for b in s.bars:
		top = mini(top, int(b.y))
		cells += int(b.len)
	var holes := 0
	for x in s.w:
		var seen := false
		for y in s.h:
			if g[(y + Hoist.PAD) * s.w + x] != 0:
				seen = true
			elif seen:
				holes += 1
	var key_fill := 0
	for b in s.bars:
		if int(b.k) == Hoist.KEY:
			for x in s.w:
				if g[(int(b.y) + Hoist.PAD) * s.w + x] != 0:
					key_fill += 1
	var hh := s.h - top
	return s.batch * 3000 - s.keys_left * 260 - hh * 14 - (400 if hh >= s.h - 2 else 0) - (2000 if hh >= s.h - 1 else 0) \
		- cells * 1.5 - holes * 2.5 + key_fill * 5 + s.score * 0.004 + (1e6 if s.cleared() else 0.0)

static func best(s: Hoist) -> Dictionary:
	var bv := -INF
	var bm := {}
	for mv in s.legal():
		var c := s.clone()
		c.rs = (c.rs * 7919 + 13) & Hoist.MASK
		c.move(mv.id, mv.x)
		var v := eval_state(c)
		if v > bv:
			bv = v
			bm = mv
	return bm

static func choose(s: Hoist, kind: String, rng: RandomNumberGenerator) -> Dictionary:
	var moves := s.legal()
	if moves.is_empty():
		return {}
	var rand: Dictionary = moves[rng.randi() % moves.size()]
	match kind:
		"random": return rand
		"mix":
			if rng.randf() < 0.3:
				return rand
		"first":
			if rng.randf() < 0.6:
				return rand
	return best(s)

## Play one shift. {cleared, share, spare, moves, crates, keys, chain}.
static func play(kind: String, seed: int, grade: int, slow := 0.0, cap := 0) -> Dictionary:
	var s := Hoist.create(seed, grade, cap)
	var log := []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var guard := 0
	var chain2 := 0
	while s.live() and guard < 2000:
		guard += 1
		if slow > 0.0 and not s.fresh and rng.randf() < slow:
			var n := int(ceil(s.clock / Hoist.STEP)) + 1
			s.advance(n)
			log.append(["s", n])
			if not s.live():
				break
		var mv := choose(s, kind, rng)
		if mv.is_empty():
			s.pass_tier()
			log.append(["p"])
			continue
		var ev = s.move(mv.id, mv.x)
		log.append(["m", mv.id, mv.x])
		for e in ev:
			if e.t == "clear" and int(e.wave) == 2:
				chain2 += 1
	return {"cleared": s.cleared(), "share": s.share(), "spare": s.spare_share(), "moves": s.moves,
		"crates": s.freed(), "keys": s.keys_total, "chain2": chain2, "rows": s.rows, "log": log}
