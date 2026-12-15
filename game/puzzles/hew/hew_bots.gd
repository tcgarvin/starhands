class_name HewBots
extends RefCounted
## Bots for calibrating Hew (Tumble's, ported): "random"; "greedy" (always
## the biggest seam on show, turns only when nothing is left: a casual
## player, and no better than random, which is the game's lesson); "first"
## (half random, half greedy: a first-timer); "steady" (greedy, one move
## ahead a third of the time); "keen" (one move ahead two times in three);
## "one" (one move ahead every move). Each move takes `pace` seconds of the
## grapple clock, give or take half (a person looking).

static func _biggest(s: Hew) -> Dictionary:
	var best := {}
	for g in Hew.seams(s.b):
		if best.is_empty() or int(g.worth) > int(best.worth):
			best = g
	return best

static func _best_turn(s: Hew) -> int:
	var bd := -1
	var bv := -1
	for d in 4:
		var pk := s.peek_turn(d)
		if pk.is_empty():
			continue
		var big := 0
		for g in Hew.seams(pk.b):
			big = maxi(big, int(g.worth))
		if big > bv:
			bv = big
			bd = d
	return bd

static func _greedy(s: Hew) -> Dictionary:
	var g := _biggest(s)
	if not g.is_empty():
		return {"cut": int(g.at)}
	if s.tips > 0:
		var d := _best_turn(s)
		if d >= 0:
			return {"turn": d}
	return {}

static func _random(s: Hew, rng: RandomNumberGenerator) -> Dictionary:
	var gs := Hew.seams(s.b)
	if not gs.is_empty() and (s.tips == 0 or rng.randf() > 0.08):
		return {"cut": int(gs[rng.randi() % gs.size()].at)}
	return _greedy(s)

static func _one(s: Hew) -> Dictionary:
	var r := Hew.solve(s.b, s.down, s.tips, 1, 0.0, int(s.p.tip_at), int(s.p.max_tips))
	return r.line[0] if not (r.line as Array).is_empty() else _greedy(s)

static func choose(s: Hew, kind: String, rng: RandomNumberGenerator) -> Dictionary:
	match kind:
		"random": return _random(s, rng)
		"greedy": return _greedy(s)
		"first": return _random(s, rng) if rng.randf() < 0.5 else _greedy(s)
		"steady": return _one(s) if rng.randf() < 0.35 else _greedy(s)
		"keen": return _one(s) if rng.randf() < 0.7 else _greedy(s)
	return _one(s)

## Play one shift. {cleared, share, spare, scoops, rocks, cuts, log}.
static func play(kind: String, seed: int, grade: int, pace := 4.0, cap := 0) -> Dictionary:
	var s := Hew.create(seed, grade, cap)
	var log := []
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var guard := 0
	while s.live() and guard < 500:
		guard += 1
		var n := maxi(1, int(pace * rng.randf_range(0.5, 1.5) / Hew.STEP))
		s.advance(n)
		log.append(["s", n])
		if not s.live():
			break
		var mv := choose(s, kind, rng)
		if mv.has("cut"):
			if s.cut(int(mv.cut)) != null:
				log.append(["c", int(mv.cut)])
		elif mv.has("turn"):
			if s.turn(int(mv.turn)) != null:
				log.append(["t", int(mv.turn)])
	return {"cleared": s.cleared(), "share": s.share(), "spare": s.spare_share(), "scoops": s.scoops(),
		"rocks": s.rocks_done, "cuts": s.cuts, "log": log, "score": s.score}
