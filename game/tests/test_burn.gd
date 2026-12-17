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
	var rim_i := 0
	for seed in [1, 2, 3, 77, 4242]:
		for gr in [1, 4, 14, 30]:
			var s := Burn.create(seed, gr)
			assert_eq(s.cells.size(), s.w * s.h)
			var starts := 0
			var ports := 0
			var sc := -1
			for c in s.cells.size():
				var t: Dictionary = s.cells[c]
				var x := c % s.w
				var y := c / s.w
				if t.k == "S":
					starts += 1
					sc = c
				elif t.k == "E":
					ports += 1
					assert_eq(c, s.port)
					assert_true(x == 0 or y == 0 or x == s.w - 1 or y == s.h - 1, "the port is on the rim")
				elif (x == 0 or x == s.w - 1) and (y == 0 or y == s.h - 1):
					assert_true(t.k == "L", "the corners are bends")
				elif x == 0 or y == 0 or x == s.w - 1 or y == s.h - 1:
					assert_true(t.k == "L" or t.k == "I" or t.k == "#", "the rim is bends and straights")
					if t.k == "I":
						rim_i += 1
						assert_eq(int(t.r) & 1, 0 if (x == 0 or x == s.w - 1) else 1, "a rim straight lies along the hull")
			assert_eq(starts, 1, "one start")
			assert_eq(ports, 1, "one exhaust port")
			var far: int = absi(sc % s.w - s.port % s.w) + absi(sc / s.w - s.port / s.w)
			assert_true(far >= 4, "the port is well away from the start")
			assert_eq(s.state, "wait")
	assert_true(rim_i > 0, "some straights are dealt on the rim")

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
		if t.crumb and (t.used or t.k == "#" or t.k == "S" or t.k == "E"):
			fail(tag + " fuel cell on a dead tile")
			return false
		if t.get("swap", 0) and not Burn.can_swap(t):
			fail(tag + " swap token on a dead tile")
			return false
	if locked != s.trail.size():
		fail(tag + " locks %d trail %d" % [locked, s.trail.size()])
		return false
	if s.state != "won" and s.run.c != s.trail[s.trail.size() - 1].c:
		fail(tag + " burn off its trail")
		return false
	if s.score != s.credit * 10:
		fail(tag + " score")
		return false
	if s.state == "won" and (s.credit < s.goal or s.run.c != s.port):
		fail(tag + " won without a full gauge at the port")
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

func _tokens(s: Burn) -> int:
	var n := 0
	for t in s.cells:
		n += int(t.get("swap", 0))
	return n

func test_swap_tokens_from_grade_9() -> void:
	for seed in [1, 2, 3, 77]:
		assert_eq(_tokens(Burn.create(seed, 8)), 0, "no swap tokens before grade 9")
		assert_eq(_tokens(Burn.create(seed, 9)), 1, "one swap token at grade 9")
		assert_eq(_tokens(Burn.create(seed, 30)), 1, "one at a time")

func test_swap_gets_out_of_a_pickle() -> void:
	# straight up from the start: a token, then a bolted straight lying
	# across the way (a dead end no turn can fix); a cross beside it
	var s := Burn.custom([
		"L1 I1 L1 I1 L2",
		"I0 L1 I0 L2 I0",
		"I0 X I1b L3 I0",
		"I0 L1 I0w L2 I0",
		"L0 I1 S0 I1 L3"], 1.0, 999, 0.0)
	assert_eq(s.rotate(12).why, "Bolted")
	assert_eq(s.swap(12, 11).why, "No swap held")
	var got := false
	for i in 60:
		for e in s.advance(1):
			if e.t == "swap_got":
				got = true
	assert_true(got, "ran through the token")
	assert_eq(s.swaps, 1)
	assert_eq(int(s.cells[17].get("swap", 0)), 0, "the token is taken")
	assert_eq(s.fate().kind, "doomed", "the bolted straight is a dead end")
	assert_true(not s.swap(12, 17).ok, "not a section the burn is in")
	assert_true(not s.swap(12, 22).ok, "not the start")
	var r := s.swap(12, 11)
	assert_true(r.ok, "swapped")
	assert_eq(s.cells[12].k, "X")
	assert_eq(s.cells[11].k, "I")
	assert_eq(int(s.cells[11].bolt), 1, "the bolt goes with its section")
	assert_eq(s.swaps, 0, "spent")
	assert_true(not s.swap(1, 2).ok, "only one")
	assert_true(s.fate().kind != "doomed", "the way is open")

## A bot that spends a swap on two cold sections as soon as it holds one,
## keeping the log the screen would. {s, log, used, redealt}.
func _swap_play(seed: int, gr: int) -> Dictionary:
	var s := Burn.create(seed, gr)
	var b: Dictionary = BurnBots.BOTS.regular
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var log := []
	var next := 0.0
	var clock := 0.0
	var used := 0
	var redealt := false
	while s.live() and clock < 300.0:
		s.advance(2)
		log.append(["s", 2])
		clock += 2 * Burn.STEP
		if s.swaps > 0 and s.live():
			var cold := []
			for c in s.cells.size():
				if Burn.can_swap(s.cells[c]) and not s.cells[c].get("swap", 0):
					cold.append(c)
			assert_true(s.swap(cold[0], cold[1]).ok, "swap")
			log.append(["w", cold[0], cold[1]])
			used += 1
			assert_eq(_tokens(s), 0, "none on the floor straight after")
		if used > 0 and _tokens(s) > 0:
			redealt = true
		if clock >= next and s.live():
			log.append_array(BurnBots.act(s, rng, b))
			next = clock + float(b.every)
	return {"s": s, "log": log, "used": used, "redealt": redealt}

func test_swap_token_is_dealt_again_after_use_and_replays() -> void:
	var gr := 12
	var used := 0
	var redealt := 0
	for seed in range(1, 30):
		var r := _swap_play(seed, gr)
		var s: Burn = r.s
		if r.used == 0:
			continue
		used += 1
		redealt += 1 if r.redealt else 0
		var q := ShiftRules.replay_burn(seed, gr, r.log)
		assert_true(q != null, "replays")
		if q == null:
			return
		assert_eq(q.credit, s.credit, "same gauge")
		assert_eq(q.stats.swaps, r.used, "same swaps")
		assert_eq(q.state, s.state, "same end")
	assert_true(used >= 5, "bots run through swap tokens (%d)" % used)
	assert_true(redealt >= 1, "a new token after a used swap (%d)" % redealt)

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
		"L1 L2 L2 L2 L2 L2 L2 L2",
		"S1 I1 I1 I1 I1 I1 I1 E3",
		"L0 L3 L3 L3 L3 L3 L3 L3",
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
	assert_true(won, "a full gauge and out the port")
	assert_eq(s.run.c, s.port)
	assert_true(s.t < 2.0, "boost runs it fast")

func test_full_gauge_is_not_enough() -> void:
	# the gauge fills on the second section but there's no port ahead:
	# it keeps burning, and the hull still flames it out
	var s := Burn.custom([
		"L1 L2 L2 L2 L2",
		"S1 I1 I1 I1 I1",
		"L0 L3 E0 L3 L3",
	], 1.0, 2, 0.0)
	s.breakers = 0
	var full := false
	for i in 60 * 10:
		for e in s.advance(1):
			if e.t == "full":
				full = true
		if not s.live():
			break
	assert_true(full, "the gauge filled")
	assert_eq(s.state, "lost")
	assert_true(s.share() < 1.0 and s.share() >= 0.89, "a full gauge short of the port is most of the job")

func test_shut_port_is_a_dead_end() -> void:
	var s := Burn.custom([
		"L1 L2 L2",
		"S1 I1 E3",
		"L0 L3 L3",
	], 1.0, 50, 0.0)
	s.breakers = 0
	assert_true(not s.rotate(5).ok, "the port can't be turned")
	for i in 60 * 10:
		s.advance(1)
		if not s.live():
			break
	assert_eq(s.state, "lost")
	assert_eq(s.why, "port")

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

# --- the Engine station in the game service -----------------------------------

func _svc() -> GameService:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	return g

func _dock_engine(g: GameService) -> String:
	for i in 200:
		for d in g.station_offers("engine").dockside:
			if d.left > 300:
				return d.ship
		g.advance_time(60)
	return ""

func test_engine_dockside_shift_settles_by_replay() -> void:
	var g := _svc()
	var ship := _dock_engine(g)
	assert_true(ship != "", "a ship with an engine at the dock")
	assert_true("engine" in World.SHIPS[ship].slots)
	var sh := g.begin_shift({"kind": "dockside", "ship": ship, "station": "engine"})
	assert_true(sh.ok, "shift starts")
	assert_eq(sh.station, "engine")
	var r := BurnBots.play("regular", int(sh.seed), int(sh.grade))
	g.advance_time(60)
	var res := g.submit_shift(sh.id, r.log, 60.0)
	assert_true(res.ok, "settled")
	assert_eq(res.station, "engine")
	assert_eq(res.cleared, r.won)
	assert_true(res.base > 0, "paid")
	assert_true(res.ship.applied, "the ship got the boost")
	assert_eq(res.ship.station, "engine")
	assert_true(g.skill("engine") >= 1.0)
	assert_eq(g.skill("electrical"), 1.0, "electrical skill untouched")

func test_truncated_engine_log_is_refused() -> void:
	var g := _svc()
	var ship := _dock_engine(g)
	var sh := g.begin_shift({"kind": "dockside", "ship": ship, "station": "engine"})
	var res := g.submit_shift(sh.id, [["s", 10]], 1.0)
	assert_true(not res.ok, "a shift that hasn't ended doesn't settle")

func test_leaving_a_shift_unfinished() -> void:
	var g := _svc()
	var ship := _dock_engine(g)
	var sh := g.begin_shift({"kind": "dockside", "ship": ship, "station": "engine"})
	var before := g.skill("engine")
	g.abandon_shift(sh.id)
	assert_true(not g.submit_shift(sh.id, [], 1.0).ok, "nothing left to hand in")
	assert_eq(g.skill("engine"), before, "no skill for an unfinished shift")
	assert_true(g.begin_shift({"kind": "dockside", "ship": ship, "station": "engine"}).ok, "free to start another")

func test_take_seat_aboard() -> void:
	var g := _svc()
	for i in 200:
		for o in g.station_offers("electrical").underway:
			if o.ok and "engine" in World.SHIPS[o.ship].slots and g.join_underway(o.ship, int(o.voyage)).ok:
				assert_eq(g.berth_station(), "electrical")
				assert_true(g.take_seat("engine").ok)
				assert_eq(g.berth_station(), "engine")
				var sh := g.begin_shift({"kind": "aboard", "ship": o.ship, "station": "engine"})
				assert_true(sh.ok)
				return
		g.advance_time(120)
	fail("found no ship to join")

func test_art_is_on_palette() -> void:
	var texs := [BurnArt.cell_sprite(true), BurnArt.cell_sprite(false), BurnArt.swap_sprite(true), BurnArt.swap_sprite(false)]
	for k in ["I", "L", "X", "D", "S", "#"]:
		for r in 4:
			texs.append(BurnArt.tile(k, r, 0, 0, false))
			texs.append(BurnArt.tile(k, r, 3, 0, k == "L"))
			texs.append(BurnArt.tile(k, r, 1, 2, false))
	for t in texs:
		var img: Image = t.get_image()
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a == 0.0:
					continue
				if c.a < 1.0 or Pal.name_of(c) == "":
					fail("off-palette pixel %s" % c.to_html())
					return
