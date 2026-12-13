extends TestCase
## Burn (Engine station) rules port.

func test_rng_matches_js_mulberry32() -> void:
	var s := Burn.new()
	s.rs = 1
	var got := [s.rnd(), s.rnd(), s.rnd()]
	var want := [0.6270739405881613, 0.002735721180215478, 0.5274470399599522]
	for i in 3:
		assert_true(absf(got[i] - want[i]) < 1e-12, "rnd %d" % i)

func test_deal_shape() -> void:
	for seed in [1, 2, 3, 77, 4242]:
		for gr in [1, 4, 14, 30]:
			var s := Burn.create(seed, gr)
			assert_eq(s.cells.size(), s.w * s.h)
			var starts := 0
			for c in s.cells.size():
				var t: Dictionary = s.cells[c]
				var x := c % s.w
				var y := c / s.w
				if t.k == "S":
					starts += 1
				elif x == 0 or y == 0 or x == s.w - 1 or y == s.h - 1:
					assert_true(t.k == "L" or t.k == "#", "the rim is bends")
			assert_eq(starts, 1, "one start")
			assert_eq(s.state, "wait")

## Scurry's own invariants, checked every step of bot play.
func _check(s: Burn, tag: String) -> bool:
	var seen := {}
	var locked := 0
	for v in s.trail:
		var t: Dictionary = s.cells[v.c]
		if not ((int(t.used) >> int(v.ci)) & 1):
			fail(tag + " trail tile not locked")
			return false
		var key := "%d:%d" % [v.c, v.ci]
		if seen.has(key):
			fail(tag + " channel run twice")
			return false
		seen[key] = true
	if s.trail.size() > s.trail_max:
		fail(tag + " trail too long")
		return false
	for t in s.cells:
		locked += (int(t.used) & 1) + ((int(t.used) >> 1) & 1)
		if t.crumb and (t.used or t.k == "#" or t.k == "S"):
			fail(tag + " fuel cell on a dead tile")
			return false
	if locked != s.trail.size():
		fail(tag + " locks %d trail %d" % [locked, s.trail.size()])
		return false
	if s.run.c != s.trail[s.trail.size() - 1].c:
		fail(tag + " burn off its trail")
		return false
	if s.score != s.credit * 10:
		fail(tag + " score")
		return false
	if (s.state == "won") != (s.credit >= s.goal):
		fail(tag + " won/goal")
		return false
	if s.dash and s.state == "play" and int(s.fate().slack) <= Burn.CFG.dash_keep:
		fail(tag + " boosting with nothing in hand")
		return false
	return true

func test_invariants_under_bot_play() -> void:
	for i in 12:
		var gr := 1 + i * 3
		var s := Burn.create(500 + i, gr)
		var rng := RandomNumberGenerator.new()
		rng.seed = i
		var b: Dictionary = BurnBots.BOTS[["casual", "regular", "keen"][i % 3]]
		var next := 0.6
		var clock := 0.0
		while s.live() and clock < 300.0:
			s.advance(2)
			clock += 2 * Burn.STEP
			if not _check(s, "g%d t%.2f" % [gr, clock]):
				return
			if clock >= next and s.live():
				BurnBots.act(s, rng, b)
				next = clock + float(b.every)
		assert_true(s.over(), "floor ends")

func test_replay_matches_play() -> void:
	for i in 8:
		var gr := 1 + i * 4
		var seed := 900 + i * 17
		var r := BurnBots.play(["casual", "regular", "keen"][i % 3], seed, gr)
		var s := ShiftRules.replay_burn(seed, gr, r.log)
		assert_true(s != null, "replays")
		if s == null:
			return
		assert_eq(s.credit, r.credit, "same gauge")
		assert_eq(s.cleared(), r.won, "same outcome")
		assert_true(absf(s.t - r.t) < 1e-9, "same time")

func test_replay_refuses_junk() -> void:
	assert_true(ShiftRules.replay_burn(5, 1, [["x", 1]]) == null)
	assert_true(ShiftRules.replay_burn(5, 1, [["s", -3]]) == null)
	assert_true(ShiftRules.replay_burn(5, 1, [["s", 999999999]]) == null)

func test_idle_floor_flames_out_after_breakers() -> void:
	# nobody taps: the burn runs into something, the breakers forgive it
	# twice (grade 1), then it flames out
	var s := Burn.create(31, 1)
	var trips := 0
	while s.live() and s.steps < 60 * 300:
		for e in s.advance(1):
			if e.t == "trip":
				trips += 1
	assert_eq(s.state, "lost")
	assert_eq(trips, 2)
	assert_true(s.share() < 1.0)

func test_straight_run_and_boost() -> void:
	var s := Burn.custom([
		"L1 L2 L2 L2 L2 L2 L2",
		"S1 I1 I1 I1 I1 I1 L2",
		"L0 L3 L3 L3 L3 L3 L3",
	], 1.0, 4, 0.0)
	s.advance(1)
	assert_eq(s.state, "play")
	assert_eq(s.boost(true), "on")
	var won := false
	for i in 600:
		for e in s.advance(1):
			if e.t == "win":
				won = true
		if not s.live():
			break
	assert_true(won, "four sections lights the gauge")
	assert_true(s.t < 2.0, "boost runs it fast")

func test_turn_rules() -> void:
	var s := Burn.custom([
		"L1 L2 L2",
		"S1 X I0b",
		"L0 L3 #",
	], 0.5, 100, 5.0)
	assert_true(not s.rotate(4).ok, "a cross goes both ways")
	assert_true(not s.rotate(5).ok, "bolted")
	assert_true(not s.rotate(8).ok, "slag")
	assert_true(s.rotate(1).ok, "a bend turns")
	# the socket can be aimed while it waits
	var before: int = s.run.to
	assert_true(s.rotate(3).ok)
	assert_true(s.run.to != before)

func test_breaker_holds_and_keeps_gauge() -> void:
	# a straight that ends at the rim: trips a breaker, keeps the gauge
	var s := Burn.custom([
		"L1 L2 L2 L2",
		"S1 I1 I1 I1",
		"L0 L3 L3 L3",
	], 1.0, 100, 0.0)
	s.breakers = 1
	s.p.hold = 2.0
	var tripped := false
	for i in 60 * 10:
		for e in s.advance(1):
			if e.t == "trip":
				tripped = true
		if tripped:
			break
	assert_true(tripped)
	assert_eq(s.state, "hold")
	assert_eq(s.credit, 3)
	assert_eq(s.cells[s.run.c].k, "S")
