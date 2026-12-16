extends TestCase
## Robot crews and ship speed (docs/robot-crews-speed.md): hands' shifts
## boost a station, boosts fade, a ship's arrival follows from its events.

func _svc() -> GameService:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	return g

func _ev(t: int, g := 0.17, st := "electrical", seat := 0) -> Dictionary:
	return {"t": t, "station": st, "seat": seat, "gain": g}

func test_robots_alone_are_x1_and_a_full_crew_is_x80() -> void:
	var sh: Dictionary = World.SHIPS["molly"]
	assert_eq(ShipStats.speed(sh, [], 0, 100), 1.0)
	assert_eq(ShipStats.leg_time(sh, [], 0, float(sh.leg)), int(sh.leg))
	var full := []   # way past the cap, on every seat
	for i in sh.slots.size():
		full.append(_ev(0, 5.0, sh.slots[i], i))
	assert_true(absf(ShipStats.speed(sh, full, 0, 0) - 80.0) < 0.001, "every built station flat out = x80")

func test_two_hands_at_a_station_add_up() -> void:
	var sh: Dictionary = World.SHIPS["molly"]
	var a: int = sh.slots.find("helm")
	var b: int = sh.slots.rfind("helm")
	assert_true(a != b, "a Courser has two helm seats")
	var one := ShipStats.station_level(sh, [_ev(0, 0.2, "helm", a)], 0, 0, "helm")
	assert_true(absf(one - 0.2) < 0.001, "an empty second seat costs nothing")
	var two := [_ev(0, 0.2, "helm", a), _ev(0, 0.3, "helm", b)]
	assert_true(absf(ShipStats.station_level(sh, two, 0, 0, "helm") - 0.5) < 0.001, "two seats add up")
	two.append(_ev(0, 0.9, "helm", b))
	assert_true(absf(ShipStats.station_level(sh, two, 0, 0, "helm") - 1.0) < 0.001, "up to the cap")
	# position and speed agree even after the cap bites
	var secs := ShipStats.leg_time(sh, two, 0, float(sh.leg))
	assert_true(absf(ShipStats.covered_by(sh, two, 0, secs) - float(sh.leg)) < 90.0, "covers the leg in that time")

## Tim, 15 Dec 2026: what's left of a boost isn't lost when she docks.
func test_leftover_boost_carries_over() -> void:
	var id := "molly"
	World.fleet = {}
	var v := World.voyage_at(id, World.EPOCH + 86400) + 1
	var vt := World.voyage_times(id, v)
	var ev := []
	for i in World.SHIPS[id].slots.size():
		ev.append(_ev(int(vt.depart) - 10, 0.6, World.SHIPS[id].slots[i], i))
	World.fleet = {id: {"av": v, "as": vt.dwell_start, "ev": {str(v): ev}, "done": {}}}
	var a := World.voyage_times(id, v)
	var b := World.voyage_times(id, v + 1)
	var robots := int(World.SHIPS[id].leg)
	assert_true(int(a.arrive) - int(a.depart) < robots / 10, "a boosted crossing")
	assert_true(int(b.arrive) - int(b.depart) < robots / 3, "the next one starts with what was left")
	assert_eq(int(b.dwell_start), int(a.arrive), "the timetable joins up")
	var end: float = ShipStats.boost(World.SHIPS[id], ShipStats.seats_at(World.events_for(id, v), int(a.depart), int(a.arrive)))
	var start: float = ShipStats.boost(World.SHIPS[id], ShipStats.seats_at(World.events_for(id, v + 1), int(b.depart), int(b.depart)))
	assert_true(absf(end - start) < 0.001, "none of it fades at the dock")
	# it runs out: in the end she's back on the robots' pace, and every voyage joins the next
	var k := v
	while k < v + 60 and not World.events_for(id, k + 1).is_empty():
		k += 1
		assert_eq(int(World.voyage_times(id, k).dwell_start), int(World.voyage_times(id, k - 1).arrive))
		var mid := int(World.voyage_times(id, k).depart) + 5
		assert_eq(World.voyage_at(id, mid), k, "the clock and the timetable agree")
	assert_true(k < v + 60, "the boost fades away")
	var r := World.voyage_times(id, k + 2)
	assert_eq(int(r.arrive) - int(r.depart), robots)
	World.fleet = {}

func test_boost_fades_in_flight_and_holds_at_the_dock() -> void:
	var sh: Dictionary = World.SHIPS["molly"]
	var hl := int(ShipStats.CFG.half_life)
	var ev := [_ev(100, 0.5)]
	var b0 := ShipStats.station_level(sh, ev, 0, 100, "electrical")
	var b1 := ShipStats.station_level(sh, ev, 0, 100 + hl, "electrical")
	assert_true(absf(b1 - b0 / 2.0) < 0.01, "halves in one half-life")
	var docked := ShipStats.station_level(sh, ev, 100 + hl, 100 + hl, "electrical")
	assert_true(absf(docked - b0) < 0.001, "no fade before she casts off")

func test_leg_time_matches_distance() -> void:
	var sh: Dictionary = World.SHIPS["molly"]
	var ev := [_ev(-10, 0.6), _ev(600, 0.3)]
	var secs := ShipStats.leg_time(sh, ev, 0, float(sh.leg))
	assert_true(secs < int(sh.leg), "faster than robots")
	var d := ShipStats.covered_by(sh, ev, 0, secs)
	assert_true(absf(d - float(sh.leg)) < 15.0, "covers the leg in that time")

func test_sustained_work_lands_in_the_tuning_band() -> void:
	# a grade 1, rested hand clearing a panel every 150 s
	var sh: Dictionary = World.SHIPS["molly"]
	var g := ShipStats.gain(ShipStats.quality(true, 1.0, 0.0, 1, 1.0))
	var ev := []
	var sum := 0.0
	var n := 0
	for i in 40:
		ev.append(_ev(i * 150, g))
	for t in range(3000, 6000, 10):
		sum += ShipStats.station_level(sh, ev, -1, t, "electrical")
		n += 1
	var avg := sum / n
	assert_true(avg > 0.45 and avg < 0.7, "grade 1 holds Electrical around half (got %.2f)" % avg)

func _join_any(g: GameService) -> Dictionary:
	for i in 120:
		for o in g.station_offers("electrical").underway:
			if o.ok and o.left > 1200 and g.join_underway(o.ship, int(o.voyage)).ok:
				return o
		g.advance_time(120)
	return {}

func _play_shift(g: GameService, ctx: Dictionary) -> Dictionary:
	var sh := g.begin_shift(ctx)
	var s := Shunt.create(int(sh.seed), int(sh.grade))
	var rng := RandomNumberGenerator.new()
	var log := []
	while not s.over:
		var m := ShuntBots.choose("greedy", s, rng)
		s.act(m)
		log.append(["m", m.axis, m.i, m.dir])
	g.advance_time(120)
	return g.submit_shift(sh.id, log, 120.0)

func test_a_shift_aboard_brings_her_in_sooner() -> void:
	var g := _svc()
	var o := _join_any(g)
	assert_true(not o.is_empty(), "found a ship to join")
	var loc := g.location()
	var before: int = World.voyage_times(loc.ship, int(loc.voyage)).arrive
	var r := _play_shift(g, {"kind": "aboard", "ship": loc.ship})
	assert_true(r.ok)
	var m: Dictionary = r.ship
	assert_true(m.applied, "the shift counted for the ship")
	assert_true(m.speed_after > m.speed_before, "faster after the shift")
	assert_true(m.level_after > m.level_before)
	var ship: Dictionary = World.SHIPS[loc.ship]
	if ShipStats.weights(ship).keys() == ["electrical"]:
		assert_true(absf(float(m.speed_after) - (1.0 + ShipStats.CFG.range * float(m.level_after))) < 0.001,
			"with only Electrical built, speed = 1 + range * Electrical level")
	assert_true(int(m.saved) > 0, "she docks sooner")
	var after: int = World.voyage_times(loc.ship, int(loc.voyage)).arrive
	assert_true(after < before)
	# the timetable stays whole: position agrees with voyage times
	var w := World.ship_at(loc.ship, g.now())
	assert_eq(int(w.voyage), int(loc.voyage))
	assert_true(w.speed > 1.0)
	var nxt := World.voyage_times(loc.ship, int(loc.voyage) + 1)
	assert_eq(int(nxt.dwell_start), int(after), "next dwell starts when she actually arrives")
	g.free()

func test_fare_is_by_distance_not_time() -> void:
	var g := _svc()
	var o := _join_any(g)
	var loc := g.location()
	var c0 := g.credits()
	var r := _play_shift(g, {"kind": "aboard", "ship": loc.ship})
	var c1 := g.credits() - c0 - int(r.base) - int(r.bonus)
	assert_eq(c1, 0, "no fare until she docks")
	var due := g.fare_due(loc.ship, int(loc.voyage))
	g.advance_time(World.voyage_times(loc.ship, int(loc.voyage)).arrive - g.now() + 5)
	assert_eq(g.location().kind, "port")
	assert_eq(g.credits() - c0 - int(r.base) - int(r.bonus), due, "fare for the distance aboard, however fast")
	g.free()

func test_worked_voyages_fold_into_the_anchor() -> void:
	var g := _svc()
	_join_any(g)
	var loc := g.location()
	_play_shift(g, {"kind": "aboard", "ship": loc.ship})
	var vt := World.voyage_times(loc.ship, int(loc.voyage))
	var later := World.voyage_times(loc.ship, int(loc.voyage) + 3)
	g.advance_time(vt.arrive - g.now() + GameService.FLEET_KEEP + 60)
	g.location()
	var rt: Dictionary = World.fleet[loc.ship]
	assert_true(rt.ev.is_empty(), "events folded away")
	assert_true(int(rt.av) > int(loc.voyage), "the anchor moved on")
	assert_eq(JSON.stringify(World.voyage_times(loc.ship, int(loc.voyage) + 3)), JSON.stringify(later), "timetable unchanged by folding")
	assert_eq(int(World.voyage_times(loc.ship, int(loc.voyage)).arrive), int(vt.arrive), "worked voyage keeps its times")
	g.free()

func test_ships_are_crewed_by_robots() -> void:
	var g := _svc()
	for c in g.crew_for("molly", 5):
		assert_true(c.robot and not c.you, "robot on every seat")
	g.free()
