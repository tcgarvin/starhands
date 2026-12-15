extends SceneTree
## Where Shunt panels are lost. For each bot and grade: clear rate, cells left
## when a panel fails, pushes spent with only a few cells left ("the tail"),
## and how much light a push earns early vs late. "sighted" judges a push by
## its first pop only (what a person can read off the board); greedy sees the
## whole chain; keen also chases chains.
##   Godot --headless --path game --script res://tools/shunt_endgame.gd -- [panels] [bots] [grades] [arc_from]

## What a person can read before pushing: the first pop (with its star sweep
## and, when live, its arc), or a special leaving the board.
func first_wave(s: Shunt, m: Dictionary) -> float:
	var t := s.clone(1)
	var arc := t.has_method("arc_live") and t.arc_live()
	t._shove(m)
	if Shunt.is_power(t.hand):
		return 8.0     # firing a special is visible and usually worth it
	var pop = t._popping()
	if pop == null:
		return 0.0
	var hit := {}
	for j in pop.cells + pop.stones + pop.get("swept", []):
		hit[j] = true
		if arc:
			var x: int = j % t.w
			for k in [j - 1 if x > 0 else -1, j + 1 if x < t.w - 1 else -1, j - t.w, j + t.w]:
				if k >= 0 and k < t.w * t.h:
					hit[k] = true
	var lit := 0
	for j in hit:
		if t.dark[j]:
			lit += 1
	return lit * 10.0 + (pop.cells.size()) * 0.5

func choose(kind: String, s: Shunt, rng: RandomNumberGenerator) -> Dictionary:
	if kind != "sighted":
		return ShuntBots.choose(kind, s, rng)
	var best := {}
	var bv := -INF
	for m in s.all_moves():
		var v := first_wave(s, m) + rng.randf() * 0.1
		if v > bv:
			bv = v
			best = m
	return best

func play(kind: String, seed: int, grade: int) -> Dictionary:
	var s := Shunt.create(seed, grade)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 7919 + 1
	var tail := 0
	var early := 0.0
	var late := 0.0
	var ne := 0
	var nl := 0
	var gained := 0
	var agency := 0.0
	var na := 0
	var run := 0
	var streaks := 0
	var guard := 0
	while not s.over and guard < 200:
		guard += 1
		var m := choose(kind, s, rng)
		if m.is_empty():
			break
		if s.left <= 4:
			tail += 1
		if s.lit_share() >= 0.75:
			var useful := 0
			var ms := s.all_moves()
			for mm in ms:
				if first_wave(s, mm) >= 10.0:
					useful += 1
			agency += float(useful) / maxf(1, ms.size())
			na += 1
		var before := s.left
		var share := s.lit_share()
		s.act(m)
		gained += s.last.gained
		if share >= 0.5:
			run = 0 if before - s.left > 0 else run + 1
			if run == 3:
				streaks += 1
		if share < 0.5:
			early += before - s.left
			ne += 1
		elif share >= 0.75:
			late += before - s.left
			nl += 1
		if not s.over and rng.randf() < ShuntBots.dawdle(kind if kind != "sighted" else "greedy"):
			s.tick()
	return {"cleared": s.cleared, "left": s.left, "tail": tail, "early": early / maxf(1, ne),
		"late": late / maxf(1, nl), "gained": gained, "turns": s.turn, "cells": s.p.cells, "stars": s.fired.star,
		"agency": agency / maxf(1, na) if na > 0 else -1.0, "streaks": streaks}

func _pct(xs: Array, q: float) -> float:
	if xs.is_empty():
		return 0.0
	xs.sort()
	return xs[mini(xs.size() - 1, int(q * xs.size()))]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 3:
		Shunt.arc_from = float(a[3])
	var n := int(a[0]) if a.size() > 0 else 60
	var bots := (a[1] if a.size() > 1 else "casual,sighted,greedy,keen").split(",")
	var grades := (a[2] if a.size() > 2 else "3,8,16").split(",")
	print("arc_from %.2f" % Shunt.arc_from)
	print("grade  bot      clear%  left/fail  tail med/p90  late-useful  3-dry/panel  gained  turns")
	for gs in grades:
		var gr := int(gs)
		for bot in bots:
			var c := 0
			var left := 0.0
			var tails := []
			var ag := 0.0
			var nag := 0
			var dry := 0.0
			var gn := 0.0
			var tu := 0.0
			for i in n:
				var r := play(bot, 1000 + i * 31 + gr * 7, gr)
				if r.cleared:
					c += 1
				else:
					left += r.left
				if r.tail > 0:
					tails.append(r.tail)
				if r.agency >= 0:
					ag += r.agency
					nag += 1
				dry += r.streaks
				gn += r.gained
				tu += r.turns
			print("%5d  %-7s  %5.0f  %9.1f  %5.0f/%-4.0f  %10.0f%%  %11.2f  %6.1f  %5.1f" % [gr, bot, 100.0 * c / n,
				left / maxf(1, n - c), _pct(tails, 0.5), _pct(tails, 0.9), 100.0 * ag / maxf(1, nag), dry / n, gn / n, tu / n])
	quit()
