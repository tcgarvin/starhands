class_name ShuntBots
extends RefCounted
## Bots for calibrating Shunt's curve (game/tools/shunt_sim.gd) and for tests.
##   random  any legal push
##   casual  greedy half the time, random otherwise, and dawdles (the clock
##           takes an extra charge on ~30% of pushes)
##   greedy  the push that lights the most this turn (one move ahead)
##   keen    greedy, but also values chains and charge back, and never dawdles

static func choose(kind: String, s: Shunt, rng: RandomNumberGenerator) -> Dictionary:
	var moves := s.all_moves()
	if moves.is_empty():
		return {}
	if kind == "random" or (kind == "casual" and rng.randf() < 0.5):
		return moves[rng.randi_range(0, moves.size() - 1)]
	var best := {}
	var best_v := -INF
	for m in moves:
		var t := s.clone(rng.randi_range(1, 1 << 30))
		t.act(m)
		var r := t.last
		var v: float = r.lit * 10.0 + r.tiles * 0.5 + rng.randf() * 0.1
		if kind == "keen":
			v += r.wave * 3.0 + r.gained * 6.0 + (100.0 if t.cleared else 0.0)
		if v > best_v:
			best_v = v
			best = m
	return best

## Dawdle chance per push: how often the clock takes an extra charge.
static func dawdle(kind: String) -> float:
	match kind:
		"casual": return 0.3
		"random": return 0.1
		"greedy": return 0.1
	return 0.0

## Play one panel to the end. Returns the outcome summary.
static func play(kind: String, seed: int, grade: int) -> Dictionary:
	var s := Shunt.create(seed, grade)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 7919 + 1
	var guard := 0
	while not s.over and guard < 200:
		guard += 1
		var m := choose(kind, s, rng)
		if m.is_empty():
			break
		s.act(m)
		if not s.over and rng.randf() < dawdle(kind):
			s.tick()
	return {"cleared": s.cleared, "lit": s.lit_share(), "spare": float(s.pushes) / maxf(1, s.start_pushes),
		"turns": s.turn, "chain": s.best_chain, "charge": s.start_pushes}
