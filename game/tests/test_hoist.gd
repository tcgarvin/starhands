extends TestCase
## Hoist (Cargo station): Logjam's rules ported, the manifest and replay.

func _svc() -> GameService:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	return g

func _no_floaters(s: Hoist) -> bool:
	var g := s.grid()
	for b in s.bars:
		if int(b.y) >= s.h - 1:
			continue
		var held := false
		for i in int(b.len):
			if g[(int(b.y) + 1 + Hoist.PAD) * s.w + int(b.x) + i] != 0:
				held = true
		if not held:
			return false
	return true

func test_deal_shape() -> void:
	for seed in 20:
		var s := Hoist.create(seed, 1)
		assert_eq(s.keys_total, 9, "grade 1: 3 batches of 3")
		assert_true(_no_floaters(s), "nothing floats after the deal")
		var gold := 0
		for b in s.bars:
			gold += 1 if int(b.k) == Hoist.KEY else 0
		for u in s.next:
			gold += 1 if int(u.k) == Hoist.KEY else 0
		assert_true(gold >= 1 and gold <= 2, "a gold crate in the bay and one waiting")
		assert_true(not s.legal().is_empty(), "there's a move")

func test_rules_hold_over_many_moves() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for seed in 15:
		var s := Hoist.create(100 + seed, 1 + seed * 3)
		var guard := 0
		while s.live() and guard < 300:
			guard += 1
			var mv := HoistBots.choose(s, "mix", rng)
			if mv.is_empty():
				s.pass_tier()
			else:
				assert_true(s.move(mv.id, mv.x) != null, "a legal move is taken")
			if not s.over:
				assert_true(_no_floaters(s), "nothing left floating")
			var gold := 0
			for b in s.bars:
				gold += 1 if int(b.k) == Hoist.KEY else 0
			assert_true(s.keys_left >= 0 and s.freed() + gold <= s.keys_total, "the gold count adds up")

func test_illegal_slides_refused() -> void:
	var s := Hoist.create(3, 1)
	for b in s.bars:
		var r := s.slide_range(b)
		assert_eq(s.move(int(b.id), int(r[1]) + 1 if int(r[1]) + 1 < s.w else -1), null, "can't slide through a crate")
		break

func test_cap_limits_gold() -> void:
	var s := Hoist.create(9, 1, 4)
	assert_eq(s.keys_total, 4, "only what's left on the manifest")
	assert_eq(s.sizes, [3, 1])

func test_clock_sends_the_tier() -> void:
	var s := Hoist.create(5, 1)
	var rows := s.rows
	s.advance(int(s.think / Hoist.STEP) + 5)
	assert_eq(s.rows, rows, "the clock waits for the first move")
	var mv: Dictionary = s.legal()[0]
	s.move(mv.id, mv.x)
	rows = s.rows
	s.advance(int(s.think / Hoist.STEP) + 2)
	assert_eq(s.rows, rows + 1, "then the lift comes up by itself")

func test_replay_matches_play() -> void:
	for seed in 6:
		var r := HoistBots.play("one", 500 + seed, 4, 0.2)
		var s := ShiftRules.replay_hoist(500 + seed, 4, r.log)
		assert_true(s != null, "replays")
		assert_eq(s.freed(), r.crates, "same gold crates")
		assert_eq(s.cleared(), r.cleared)
	assert_eq(ShiftRules.replay_hoist(1, 1, [["m", 999, 3]]), null, "a forged slide is refused")

func test_curve_is_gentle() -> void:
	var a := HoistCurve.params(1)
	assert_eq(a.sling, 0.0, "no slings at grade 1")
	assert_eq(a.ballast, 0.0)
	assert_true(HoistCurve.params(2).sling > 0.0, "slings from 2")
	assert_true(HoistCurve.params(5).ballast > 0.0, "ballast from 5")
	var prev := 99.0
	for g in range(1, 60):
		var p := HoistCurve.params(g)
		assert_true(float(p.think) <= prev, "the clock never lengthens")
		prev = float(p.think)
	assert_true(float(HoistCurve.params(60).think) >= 8.0, "floor")

func test_manifest_sets_departure() -> void:
	var g := _svc()
	var t := g.now()
	var w := World.ship_at("molly", t)
	# find her docked
	for i in 400:
		w = World.ship_at("molly", g.now())
		if w.state == "docked" and w.depart - g.now() > 600:
			break
		g.advance_time(60)
	var ta := World.turnaround("molly", int(w.voyage), g.now())
	assert_eq(int(ta.total), int(ShipInfo.model("molly").manifest), "her model's manifest")
	assert_true(int(ta.left) > 0 and int(ta.left) <= int(ta.total))
	var dep0 := int(World.voyage_times("molly", int(w.voyage)).depart)
	g.dev_place(w.at)
	var sh := g.begin_shift({"kind": "dockside", "ship": "molly", "station": "cargo"})
	assert_true(sh.ok, "a cargo shift starts at the dock")
	assert_true(int(sh.cap) > 0)
	var r := HoistBots.play("one", int(sh.seed), int(sh.grade), 0.0, int(sh.cap))
	g.advance_time(90)
	var res := g.submit_shift(sh.id, r.log, 90.0)
	assert_true(res.ok, "settled")
	assert_eq(res.station, "cargo")
	assert_eq(int(res.crates), r.crates)
	assert_true(res.ship.applied, "crates came off her manifest")
	var dep1 := int(World.voyage_times("molly", int(w.voyage)).depart)
	assert_true(dep1 < dep0, "she casts off sooner")
	assert_eq(dep0 - dep1, int(res.ship.saved))
	# each crate saves its share of robot work: dwell / manifest seconds
	var per := float(World.SHIPS.molly.dwell) / float(ta.total)
	assert_true(absf((dep0 - dep1) - int(res.ship.crates) * per) <= 2.0, "a crate is a crate")

func test_cargo_not_in_flight_and_not_a_berth() -> void:
	var g := _svc()
	for p in g.postings("brassmoor"):
		if p.kind == "berth":
			assert_true(p.station != "cargo", "nobody sails as Cargo")
	assert_true(g.station_offers("cargo").underway.is_empty(), "no Cargo underway")
	# find a ship in flight and try
	for id in World.SHIPS:
		var w := World.ship_at(id, g.now())
		if w.state == "transit":
			var r := g.begin_shift({"kind": "dockside", "ship": id, "station": "cargo"})
			assert_true(not r.ok, "no dockside shift on a ship in flight")
			# nor aboard her: no restowing a ship's hold (Tim, 15 Dec)
			g._state.location = {"kind": "ship", "ship": id, "voyage": int(w.voyage)}
			var a := g.begin_shift({"kind": "aboard", "ship": id, "station": "cargo"})
			assert_true(not a.ok, "no restowing in flight")
			assert_true(g.cargo_left(id, int(w.voyage)) == 0, "nothing to move in flight")
			break

## Tim, 15 Dec 2026: no Cargo station; "everyone can do it at the same time".
func test_a_whole_crew_loads_at_once_from_one_manifest() -> void:
	World.fleet = {}
	var id := "magpie"
	var t := World.EPOCH + 86400 * 5
	var v := World.voyage_at(id, t) + 1
	var vt := World.voyage_times(id, v)
	var per := float(World.SHIPS[id].dwell) / World.manifest_size(id)
	var at := int(vt.dwell_start) + 120
	var left := int(World.turnaround(id, v, at).left)
	World.fleet = {id: {"av": v, "as": vt.dwell_start, "ev": {str(v): []}, "done": {}}}
	for seat in World.SHIPS[id].slots.size():
		World.fleet[id].ev[str(v)].append({"t": at, "station": "cargo", "seat": seat, "gain": 0.0, "crates": 10})
	assert_eq(int(World.turnaround(id, v, at).left), left - 40, "four hands, ten crates each, off the one manifest")
	assert_true(absf(int(vt.depart) - int(World.voyage_times(id, v).depart) - 40 * per) <= 1.0, "and she sails that much sooner")
	assert_true(World.events_for(id, v + 1).is_empty(), "crates don't carry over as a boost")
	World.fleet = {}

func test_port_sheds_always_have_restowing() -> void:
	var g := _svc()
	g.dev_place("brassmoor")
	assert_true(not g.begin_shift({"kind": "warehouse", "port": "vessa", "station": "cargo"}).ok, "only where you are")
	var sh := g.begin_shift({"kind": "warehouse", "port": "brassmoor", "station": "cargo"})
	assert_true(sh.ok and sh.restow, "the sheds take a hand any time")
	var r := HoistBots.play("one", int(sh.seed), int(sh.grade), 0.0, 0)
	g.advance_time(90)
	var res := g.submit_shift(sh.id, r.log, 90.0)
	assert_true(res.ok and res.restow, "settled as restowing")
	assert_true(not res.ship.applied, "nothing for any ship")
	# nominal: less than the same work for any ship
	var full := ShiftRules.pay(int(sh.grade), r.share, r.cleared, 0.0, 14.0)
	assert_true(int(res.base) < int(full.base), "restowing pays less")
