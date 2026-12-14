extends TestCase
## Sweep (Helm station): Hunch's rules ported, shifts and replay.

func test_rng_matches_js_mulberry32() -> void:
	var s := Sweep.new()
	s.rs = 1
	var got := [s.rnd(), s.rnd(), s.rnd()]
	var want := [0.6270739405881613, 0.002735721180215478, 0.5274470399599522]
	for i in 3:
		assert_true(absf(got[i] - want[i]) < 1e-12, "rnd %d" % i)

func test_solver_counts_layouts() -> void:
	# one reading of 1 over two hidden sectors, one contact: two layouts, 50/50
	var r = Sweep.solve([0, 1], [{"need": 1, "cells": [0, 1], "ge": false}], 1, 1000)
	assert_eq(r.total, 2.0)
	assert_true(absf(r.p[0] - 0.5) < 1e-9)
	# a 1 over three, and one more contact somewhere among two others
	r = Sweep.solve([0, 1, 2, 3, 4], [{"need": 1, "cells": [0, 1, 2], "ge": false}], 2, 1000)
	assert_eq(r.total, 6.0)
	assert_true(absf(r.p[3] - 0.5) < 1e-9)
	# at least one
	r = Sweep.solve([0, 1], [{"need": 1, "cells": [0, 1], "ge": true}], 2, 1000)
	assert_eq(r.total, 1.0)

func test_deal_shape() -> void:
	for seed in [1, 2, 77, 4242]:
		for gr in [1, 4, 9, 16, 31]:
			var s := Sweep.create(seed, gr)
			var p := SweepCurve.params(gr)
			assert_eq(s.n, int(p.w) * int(p.h))
			var m := 0
			for i in s.n:
				m += s.mine[i]
				if s.st[i] == 1:
					assert_eq(s.mine[i], 0, "nothing known safe is a contact")
			assert_eq(m, int(p.mines))
			assert_true(s.target < s.mines)
			assert_eq(s.state, "play")
			if gr <= 6:
				assert_true(not s.plain_sure().is_empty(), "grade %d opens with a contact given away" % gr)

func test_must_mark_to_lock() -> void:
	var s := Sweep.create(5, 1)
	assert_eq(s.lock()[0].t, "need")
	var c: int = s.plain_sure()[0].cell
	assert_true(s.mark(c).ok)
	var ev := s.lock()
	assert_eq(ev[0].t, "lock")
	assert_eq(s.turn, 2)
	assert_eq(s.flag[c], 1)
	assert_true(not s.mark(c).ok, "locked marks stay")

func test_extra_marks_buy_readings() -> void:
	var a := Sweep.create(11, 1)
	var b := Sweep.create(11, 1)
	var hid := []
	for i in a.n:
		if a.st[i] == 0:
			hid.append(i)
	a.mark(hid[0])
	var ea := a.lock()
	b.mark(hid[0])
	b.mark(hid[1])
	b.mark(hid[2])
	var eb := b.lock()
	var ra := 0
	var rb := 0
	for e in ea:
		if e.t == "readings":
			ra = e.cells.size()
	for e in eb:
		if e.t == "readings":
			rb = e.cells.size()
	assert_true(rb > ra, "three marks bring more readings than one (%d vs %d)" % [rb, ra])

func test_clock_locks_or_loses_a_contact() -> void:
	var s := Sweep.create(5, 1)
	var steps := int(ceil(s.think / Sweep.STEP)) + 1
	s.advance(steps)
	assert_eq(s.turn, 2, "the sweep came round")
	assert_eq(s.lost, 1, "nothing marked: one contact lost")
	assert_eq(s.hand(), s.mines - 1)
	# idle to the end: every sweep loses one, the last loses the rest
	s.advance(60 * 60 * 10)
	assert_true(s.over(), "the scope ends")
	assert_eq(s.right, 0)
	assert_true(not s.cleared())

func test_last_sweep_takes_every_mark() -> void:
	var s := Sweep.create(9, 1)
	while not s.last_wave():
		var fr := SweepBots._free(s)
		s.mark(fr[0])
		s.lock()
	var fr := SweepBots._free(s)
	s.mark(fr[0])
	if s.hand() > 1:
		assert_eq(s.lock()[0].t, "need_all")
	for c in fr.slice(1, s.hand()):
		s.mark(c)
	s.lock()
	assert_true(s.over())
	assert_eq(s.locked.size(), s.mines)

func test_bots_play_and_replay_matches() -> void:
	for i in 8:
		var gr: int = [1, 3, 5, 8, 11, 16, 23, 31][i]
		var seed := 700 + i * 13
		var r := SweepBots.play(["casual", "plain", "patient", "bold"][i % 4], seed, gr)
		var s := ShiftRules.replay_sweep(seed, gr, r.log)
		assert_true(s != null, "replays")
		if s == null:
			return
		assert_true(s.over())
		assert_eq(s.cleared(), r.won, "same outcome")
		assert_eq(s.share(), r.share, "same share")
		assert_true(absf(s.steps * Sweep.STEP - r.t) < 1e-9, "same time")

func test_patient_bot_clears_early_grades() -> void:
	for i in 10:
		var r := SweepBots.play("patient", 100 + i, 1)
		assert_true(r.won, "grade 1 is gentle")

func test_replay_refuses_junk() -> void:
	assert_true(ShiftRules.replay_sweep(5, 1, [["x", 1]]) == null)
	assert_true(ShiftRules.replay_sweep(5, 1, [["s", -3]]) == null)
	assert_true(ShiftRules.replay_sweep(5, 1, [["s", 999999999]]) == null)

func test_curve_is_gentle() -> void:
	var a := SweepCurve.params(1)
	var b := SweepCurve.params(2)
	assert_eq(a.mines, b.mines)
	assert_true(float(SweepCurve.params(20).think) < float(a.think))
	assert_true(float(SweepCurve.params(200).think) >= 18.0)

func _svc() -> GameService:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	return g

func test_helm_dockside_shift_settles_by_replay() -> void:
	var g := _svc()
	var ship := ""
	for i in 300:
		for d in g.station_offers("helm").dockside:
			if d.left > 300:
				ship = d.ship
		if ship != "":
			break
		g.advance_time(60)
	assert_true(ship != "", "a ship with a helm at the dock")
	var sh := g.begin_shift({"kind": "dockside", "ship": ship, "station": "helm"})
	assert_true(sh.ok, "shift starts")
	var r := SweepBots.play("patient", int(sh.seed), int(sh.grade))
	g.advance_time(120)
	var res := g.submit_shift(sh.id, r.log, 100.0)
	assert_true(res.ok, "settled")
	assert_eq(res.station, "helm")
	assert_eq(res.cleared, r.won)
	assert_eq(res.found, r.right)
	assert_true(res.base > 0, "paid")
	assert_true(res.ship.applied, "the ship got the boost")
	assert_true(g.skill("helm") > 1.0 or not r.won)
