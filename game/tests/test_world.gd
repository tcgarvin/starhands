extends TestCase
## The world model and the game service's authority rules.

func _svc() -> GameService:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	return g

func test_ship_position_is_a_pure_function_of_time() -> void:
	for id in World.SHIPS:
		var t := World.EPOCH + 123456
		assert_eq(JSON.stringify(World.ship_at(id, t)), JSON.stringify(World.ship_at(id, t)))
		var w := World.ship_at(id, t)
		var vt := World.voyage_times(id, int(w.voyage))
		assert_eq(int(w.depart), int(vt.depart), "%s: timetable agrees with voyage_times" % id)
		assert_eq(w.from, vt.from)

func test_ships_alternate_ports() -> void:
	var a := World.voyage_times("molly", 10)
	var b := World.voyage_times("molly", 11)
	assert_eq(a.to, b.from)
	assert_eq(b.dwell_start, a.arrive, "next dwell starts when the last leg arrives")

func _wait_for_berth(g: GameService) -> Dictionary:
	for i in 300:
		for p in g.postings(g.location().port):
			if p.kind == "berth":
				return p
		g.advance_time(60)
	return {}

func test_berth_voyage_pays_wage_on_arrival_and_moves_hand() -> void:
	var g := _svc()
	var p := _wait_for_berth(g)
	assert_true(not p.is_empty(), "a berth turns up within a few hours")
	var c0 := g.credits()
	assert_true(g.sign_berth(p.ship, int(p.voyage)).ok)
	assert_eq(g.location().kind, "ship")
	var vt := World.voyage_times(p.ship, int(p.voyage))
	g.advance_time(vt.arrive - g.now() + 1)
	var loc := g.location()
	assert_eq(loc.kind, "port")
	assert_eq(loc.port, vt.to)
	assert_eq(g.credits() - c0, int(p.pay), "berth wage paid on arrival")
	g.free()

func test_shift_is_settled_by_replay() -> void:
	var g := _svc()
	var p := _wait_for_berth(g)
	g.sign_berth(p.ship, int(p.voyage))
	var sh := g.begin_shift({"kind": "aboard", "ship": p.ship})
	assert_true(sh.ok)
	var s := Shunt.create(int(sh.seed), int(sh.grade))
	var rng := RandomNumberGenerator.new()
	var log := []
	while not s.over:
		var m := ShuntBots.choose("greedy", s, rng)
		s.act(m)
		log.append(["m", m.axis, m.i, m.dir])
	var c0 := g.credits()
	var r := g.submit_shift(sh.id, log, 60.0)
	assert_true(r.ok)
	assert_eq(r.cleared, s.cleared, "authority's replay agrees with the client")
	assert_eq(g.credits() - c0, int(r.base) + int(r.bonus))
	assert_true(r.bonus > 0, "first shift is rested")
	g.free()

func test_forged_log_is_refused() -> void:
	var g := _svc()
	var p := _wait_for_berth(g)
	g.sign_berth(p.ship, int(p.voyage))
	var sh := g.begin_shift({"kind": "aboard", "ship": p.ship})
	var log := []
	for i in 200:
		log.append(["m", "r", 0, 1])
	var r := g.submit_shift(sh.id, log, 5.0)
	assert_true(not r.ok, "pushing after the shift is over is refused")
	g.free()

func test_rested_bonus_tapers_and_recovers() -> void:
	assert_eq(ShiftRules.rested(0.0), 1.0)
	assert_eq(ShiftRules.rested(10.0), 1.0)
	assert_true(ShiftRules.rested(25.0) > 0.4 and ShiftRules.rested(25.0) < 0.6)
	assert_eq(ShiftRules.rested(40.0), 0.0)
	assert_eq(ShiftRules.recover(45.0, 4 * 3600), 0.0, "four hours away is a full rest")
	var full := ShiftRules.pay(1, 1.0, true, 0.0, 20.0)
	var tired := ShiftRules.pay(1, 1.0, true, 45.0, 20.0)
	assert_eq(full.base, tired.base, "base pay never shrinks")
	assert_eq(tired.bonus, 0)
	assert_eq(int(full.base) + int(full.bonus), 20, "a good rested shift pays what the ship pays")
	assert_eq(int(tired.base), 10, "a tired one half")
	assert_eq(ShiftRules.quote(1, 20.0, 1.0), 20, "the board quotes what you'd get")
	assert_eq(ShiftRules.quote(1, 20.0, 0.0), 10)

func test_cannot_take_dockside_shift_on_absent_ship() -> void:
	var g := _svc()
	var away := ""
	for id in World.SHIPS:
		if World.ship_at(id, g.now()).state == "transit":
			away = id
			break
	if away != "":
		assert_true(not g.begin_shift({"kind": "dockside", "ship": away}).ok)
	g.free()

func test_join_underway_takes_an_open_berth_and_pays_from_joining() -> void:
	var g := _svc()
	var found := {}
	var offers := g.station_offers("electrical")
	for o in offers.underway:
		if o.ok:
			found = o
			break
	if found.is_empty():
		# advance until someone's flying with the berth open
		for i in 60:
			g.advance_time(120)
			offers = g.station_offers("electrical")
			for o in offers.underway:
				if o.ok:
					found = o
					break
			if not found.is_empty():
				break
	assert_true(not found.is_empty(), "some ship underway has an open Electrical berth")
	var r := g.join_underway(found.ship, int(found.voyage))
	assert_true(r.ok, "joined underway")
	var loc := g.location()
	assert_true(loc.kind == "ship" and loc.ship == found.ship, "aboard the ship joined")
	var before := g.credits()
	g.advance_time(int(found.left) + 5)
	assert_true(g.location().kind == "port", "ashore once she docks")
	var wage := g.credits() - before
	var sh: Dictionary = World.SHIPS[found.ship]
	# a ship that has only just cast off rounds to the full fare, so compare
	# against the offer (fare for the distance left), not strictly below fare
	assert_true(absi(wage - int(found.wage)) <= 1 and wage <= int(sh.fare), "fare counts only the distance aboard")
	assert_true(wage > 0, "some wage paid")
	g.free()

func test_sightings_are_real_shared_and_few() -> void:
	World.fleet = {}
	var shown := 0
	var both := 0
	var t0 := World.EPOCH + 20000
	for i in 240:
		var t := t0 + i * World.SIGHT_WINDOW
		for s in World.sightings_aboard("molly", t):
			shown += 1
			assert_true(World.ship_at(s.ship, int(s.mid)).state == "transit", "a real ship in flight")
			# the other ship sees molly at the same moment
			var back := World.sightings_aboard(s.ship, t).filter(func(x): return x.ship == "molly")
			if not back.is_empty():
				both += 1
				assert_true(absf(float(back[0].mid) - float(s.mid)) < 1.0, "same moment from both decks")
	assert_true(shown > 0 and shown < 60, "some, not all (%d in 8 hours)" % shown)
	assert_true(both > 0, "pairs see each other")
	var port := 0
	for i in 240:
		port += World.sightings_port("brassmoor", t0 + i * 60).size()
	assert_true(port > 0, "ships come and go at Brassmoor")

func test_leave_ship_underway_teleports_to_the_nearer_port() -> void:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	for i in 300:
		for p in g.postings(g.location().port):
			if p.kind == "berth" and g.sign_berth(p.ship, int(p.voyage)).ok:
				var vt := World.voyage_times(p.ship, int(p.voyage))
				g.advance_time(int(vt.depart) + (int(vt.arrive) - int(vt.depart)) / 4 - g.now())
				var before := g.credits()
				var r := g.leave_ship()
				assert_true(r.ok, "left in flight")
				assert_eq(g.location().kind, "port")
				assert_eq(g.location().port, vt.from, "a quarter across: back to where she left")
				assert_true(g.credits() > before, "paid for the distance ridden")
				return
		g.advance_time(60)
	fail("never boarded")

func test_teleport_from_aboard_a_ship_underway() -> void:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	for i in 300:
		for p in g.postings(g.location().port):
			if p.kind == "berth" and g.sign_berth(p.ship, int(p.voyage)).ok:
				var vt := World.voyage_times(p.ship, int(p.voyage))
				g.advance_time(int(vt.depart) + (int(vt.arrive) - int(vt.depart)) / 2 - g.now())
				var dest := "brassmoor" if vt.to != "brassmoor" and vt.from != "brassmoor" else "kettle"
				assert_eq(g.teleport_why(dest), "", "teleport offered from aboard")
				var before := g.credits()
				var r := g.teleport_to(dest)
				assert_true(r.ok, "teleported off the ship")
				assert_eq(g.location().kind, "port")
				assert_eq(g.location().port, dest)
				assert_eq(g.berth_station(), "", "berth given up")
				assert_true(g.credits() > before - GameService.TELEPORT_FARE, "paid for the distance ridden")
				return
		g.advance_time(60)
	fail("never boarded")

func test_teleport_between_ports_costs_five_credits() -> void:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	var c0 := g.credits()
	assert_true(not g.teleport_to("brassmoor").ok, "not to where you are")
	var r := g.teleport_to("kettle")
	assert_true(r.ok, "teleported")
	assert_eq(g.location().port, "kettle")
	assert_eq(g.venue(), "ships", "lands at the Docks")
	assert_eq(c0 - g.credits(), GameService.TELEPORT_FARE)
	assert_true(not g.goal("kettle").done, "the Kettle Reach goal still wants a berth")
	g._state.credits = 4
	assert_true(not g.teleport_to("sunstead").ok, "not without the fare")
	assert_eq(g.location().port, "kettle")

func test_joining_a_ship_underway_teleports_on_the_owner() -> void:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	for i in 200:
		for o in g.station_offers("electrical").underway:
			if o.ok and not o.has("field"):
				var c0 := g.credits()
				if g.join_underway(o.ship, int(o.voyage), "electrical").ok:
					assert_eq(g.credits(), c0, "the hand pays nothing to teleport aboard")
					assert_true(g.teleport_payer(o.ship).begins_with("npc:"), "her owner does")
					return
		g.advance_time(120)
	fail("never joined")
