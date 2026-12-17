extends TestCase
## Shunt rules port.

func test_rng_matches_js_mulberry32() -> void:
	# First three values of mulberry32 seeded with 1 in the JS engine's rnd().
	var s := Shunt.new()
	s.rs = 1
	var got := [s.rnd(), s.rnd(), s.rnd()]
	var want := [0.6270739405881613, 0.002735721180215478, 0.5274470399599522]
	for i in 3:
		assert_true(absf(got[i] - want[i]) < 1e-12, "rnd %d: %f vs %f" % [i, got[i], want[i]])

func test_deal_is_full_and_has_no_pops() -> void:
	for seed in [1, 2, 3, 99, 12345]:
		var s := Shunt.create(seed, 5)
		for t in s.g:
			assert_true(t != null, "board full")
		assert_true(s._popping() == null, "a fresh deal never has a pop waiting")
		assert_true(s.left > 0)

func test_same_seed_same_game() -> void:
	var a := Shunt.create(42, 7)
	var b := Shunt.create(42, 7)
	for i in 6:
		var m: Dictionary = a.all_moves()[i * 3 % a.all_moves().size()]
		a.act(m)
		b.act(m)
	assert_eq(JSON.stringify(a.g), JSON.stringify(b.g))
	assert_eq(a.score, b.score)

func test_push_moves_line_and_takes_out_tile() -> void:
	var s := Shunt.create(7, 1)
	var hand_id: int = s.hand.id
	var exit_id: int = s.g[5].id    # row 0, pushed right: the tile at the far right falls out
	var pushes := s.pushes
	var ev = s.act({"axis": "r", "i": 0, "dir": 1})
	assert_true(ev != null)
	assert_eq(ev[0].in_id, hand_id)
	assert_eq(ev[0].out_id, exit_id)
	assert_true(s.pushes <= pushes - 1 + s.last.gained)

func test_board_stays_full_and_consistent_over_random_play() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for seed in 20:
		var s := Shunt.create(seed + 1, 1 + seed)
		var guard := 0
		while not s.over and guard < 60:
			guard += 1
			var ms := s.all_moves()
			s.act(ms[rng.randi_range(0, ms.size() - 1)])
			if s.over:
				break
			for t in s.g:
				if t == null:
					fail("hole in board after a push (seed %d)" % seed)
					return
			assert_eq(s.left, s.dark.count(true), "left matches dark cells")
			assert_true(s._popping() == null, "nothing left to pop after a push")

func test_greedy_bot_restores_low_grades() -> void:
	var cleared := 0
	for i in 10:
		if ShuntBots.play("greedy", 500 + i, 1).cleared:
			cleared += 1
	assert_true(cleared >= 8, "greedy restores grade-1 panels (%d/10)" % cleared)

func test_curve_is_gentle() -> void:
	var s := Shunt.new()
	var p1 := ShuntCurve.params(1, s)
	var p20 := ShuntCurve.params(20, s)
	assert_eq(p1.colours, 5)
	assert_eq(p20.colours, 5, "still five colours at grade 20")
	assert_true(p1.think >= 12.0 and p20.think >= 6.0)

func test_skill_moves_slowly() -> void:
	var r := 1.0
	r = StationSkill.apply(r, true, 1.0, 0.3)
	assert_eq(StationSkill.grade(r), 1, "one good shift is not a promotion")
	r = StationSkill.apply(r, true, 1.0, 0.6)
	assert_eq(StationSkill.grade(r), 2, "a clearly easy shift moves a grade")
	assert_eq(StationSkill.apply(1.0, false, 0.1, 0.0), 1.0, "never below 1")

func test_art_maps_are_well_formed() -> void:
	var all := ShuntArt.PARTS.duplicate()
	for k in ShuntArt.SPECIALS:
		all.append(ShuntArt.SPECIALS[k])
	for e in all:
		assert_eq(e.map.size(), ShuntArt.COMP)
		for row in e.map:
			assert_eq(row.length(), ShuntArt.COMP)
			for ch in row:
				assert_true(ch == "." or e.key.has(ch), "char '%s' has a colour" % ch)
	for k in ShuntArt.SOCKETS:
		assert_eq(ShuntArt.SOCKETS[k].map.size(), ShuntArt.SOCK, k)
	assert_eq(ShuntArt.PARTS.size(), 7)

func _mouse(b: ShuntBoard, pos: Vector2, pressed := -1) -> void:
	var e: InputEvent
	if pressed < 0:
		e = InputEventMouseMotion.new()
	else:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed == 1
	e.position = pos
	b._gui_input(e)

func _drag_board() -> Array:
	var b := ShuntBoard.new()
	b.size = Vector2(ShuntBoard.SIDE, ShuntBoard.SIDE)
	var s := Shunt.create(5, 1)
	b.bind(s)
	var got := []
	b.push_requested.connect(func(m): got.append(m))
	return [b, got]

func test_drag_right_pushes_row_in_from_left() -> void:
	var r := _drag_board()
	var b: ShuntBoard = r[0]
	var p := Vector2(b.cell_pos(2 * 6 + 3)) + Vector2(12, 12)   # row 2
	_mouse(b, p, 1)
	_mouse(b, p + Vector2(5, 1))
	_mouse(b, p + Vector2(14, 2))
	_mouse(b, p + Vector2(14, 2), 0)
	assert_eq(r[1].size(), 1)
	assert_eq(JSON.stringify(r[1][0]), JSON.stringify({"axis": "r", "i": 2, "dir": 1}))
	b.free()

func test_drag_up_pushes_column_from_bottom() -> void:
	var r := _drag_board()
	var b: ShuntBoard = r[0]
	var p := Vector2(b.cell_pos(4 * 6 + 1)) + Vector2(12, 12)   # column 1
	_mouse(b, p, 1)
	_mouse(b, p + Vector2(0, -20))
	_mouse(b, p + Vector2(0, -20), 0)
	assert_eq(JSON.stringify(r[1][0]), JSON.stringify({"axis": "c", "i": 1, "dir": -1}))
	b.free()

func test_short_drag_snaps_back() -> void:
	var r := _drag_board()
	var b: ShuntBoard = r[0]
	var p := Vector2(b.cell_pos(0)) + Vector2(12, 12)
	_mouse(b, p, 1)
	_mouse(b, p + Vector2(6, 0))
	_mouse(b, p + Vector2(6, 0), 0)
	assert_eq(r[1].size(), 0, "a drag under a third of a cell does nothing")
	b.free()

func test_star_matches_its_colour_and_sweeps() -> void:
	# The help demo's panel: push a 0 in from the right; the star joins a
	# group of four 0s, so every other 0 on the panel goes too and lights.
	var s := ShuntDemos.panel([
		"0 2 3 1 0",
		"3 1 4 2 1",
		"4 1 3 S0 0",
		"2 4 0 1 3"], [
		"#...#",
		".....",
		"..###",
		"..#.."], 0)
	assert_true(s._popping() == null, "nothing pops before the push")
	var ev = s.act({"axis": "r", "i": 2, "dir": -1})
	var pop: Dictionary = ev.filter(func(e): return e.t == "pop")[0]
	assert_eq(pop.cells.size(), 4, "the star counts as a 0")
	assert_true(pop.swept.size() >= 2, "the other 0s go with it")
	assert_eq(s.fired.star, 1)
	assert_eq(s.left, 0, "swept parts light their sockets")

func test_fresh_star_never_arrives_as_a_pop() -> void:
	for seed in 40:
		var s := Shunt.create(seed + 1, 8)
		assert_true(s._popping() == null, "deal with stars has no pop waiting (seed %d)" % seed)

func test_arc_comes_from_chaining() -> void:
	var rows := ["1 0 1 2 4", "1 1 3 1 1", "3 4 3 0 1", "2 3 1 1 2"]
	var dark := ["...##", ".....", ".....", "#...."]
	var s := ShuntDemos.panel(rows, dark, 1)
	var ev: Array = s.act({"axis": "c", "i": 4, "dir": 1})
	var pops := ev.filter(func(e): return e.t == "pop")
	assert_eq(pops.size(), 2, "the push chains: two pops")
	assert_eq(pops[0].surge.size(), 0, "a chain's first pop doesn't arc")
	assert_eq(pops[1].surge.size(), 2, "its second arcs two steps out")
	assert_eq(s.left, 1, "the socket three steps away stays dark")
	assert_true(s.dark[4])
