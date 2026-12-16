extends TestCase
## The map, the warehouses and freight (docs/economy/README.md).

const T0 := World.EPOCH + 86400 * 3

func _robots() -> void:
	World.fleet = {}

func test_every_route_runs_real_lanes_and_every_lane_has_a_ship() -> void:
	var per := {}
	for id in World.SHIPS:
		if World.is_miner(id):
			continue    # miners run from a port to a field (test_mining)
		var path := World.route_path(id)
		for i in path.size() - 1:
			assert_true(World.has_lane(path[i], path[i + 1]), "%s runs real lanes (%s-%s)" % [id, path[i], path[i + 1]])
		if path.size() > 2:
			continue    # an express doesn't serve the lanes she passes along
		var r: Array = World.SHIPS[id].route
		var k := "-".join([r[0], r[1]] if r[0] < r[1] else [r[1], r[0]])
		if not per.has(k):
			per[k] = []
		per[k].append(id)
	assert_eq(per.size(), World.LANES.size(), "every lane has a local ship")
	for k in per:
		assert_true(per[k].size() in [1, 2], "one or two locals on %s" % k)
		assert_true(per[k].any(func(id): return Economy.hold(id) > 0), "%s carries freight" % k)
	assert_true(not World.has_lane("sunstead", "cinder"), "no Sunstead to Cinder Cut lane")
	assert_eq(World.PORTS.size(), 10, "ten ports (15 Dec 2026)")
	for p in World.PORTS:
		assert_true(Economy.cfg().ports.has(p), "%s has a warehouse" % p)
		assert_true(not World.shortest_path("lastpost", p).is_empty(), "%s is on the map's lanes" % p)

## Express runs (15 Dec 2026): dock at the ends, pass the ports between.
func test_an_express_passes_ports_without_docking() -> void:
	_robots()
	var id := "nightmail"
	assert_eq(World.route_path(id), ["lastpost", "milkglass", "brassmoor", "kettle"])
	var v := World.voyage_at(id, T0)
	var vt := World.voyage_times(id, v)
	assert_eq(vt.via, World.voyage_path(id, v).slice(1, -1), "the voyage names the ports she passes")
	for k in range(v, v + 6):
		var t := World.voyage_times(id, k)
		assert_true(t.from in World.SHIPS[id].route and t.to in World.SHIPS[id].route, "docks only at the ends")
	# halfway through a crossing she's on the map along her lanes, not the straight line
	var nx := World.voyage_times(id, v + 1)
	var mid := int((int(nx.depart) + int(nx.arrive)) / 2)
	var w := World.ship_at(id, mid)
	assert_eq(w.state, "transit")
	var path := World.voyage_path(id, v + 1)
	var pp := World.path_point(path, float(w.progress))
	assert_true(World.has_lane(path[pp.lane], pp.next), "she's on a real lane")
	assert_true(World.map_pos(id, mid).distance_to(pp.at) < 0.01)
	assert_eq(World.voyage_path(id, 1), ["kettle", "brassmoor", "milkglass", "lastpost"], "the return passes them the other way")
	assert_true(World.route_length(id) > World.lane_length("lastpost", "kettle"), "paid by the whole run")

func test_shortest_way_across_the_map() -> void:
	var p := World.shortest_path("lastpost", "undertow")
	assert_eq(p[0], "lastpost")
	assert_eq(p[-1], "undertow")
	assert_true("brassmoor" in p and "kettle" in p, "the trunk joins the two ends")

func test_crossings_scale_with_lane_length() -> void:
	for id in World.SHIPS:
		var sh: Dictionary = World.SHIPS[id]
		var want := float(sh.pace) * World.route_length(id)
		assert_true(absf(float(sh.leg) - want) / want < 0.02, "%s: leg %d, pace says %d" % [id, sh.leg, want])

func _total(st: Dictionary) -> int:
	var n := 0
	for p in st.rows:
		for g in st.rows[p]:
			n += int(st.rows[p][g].stock)
	for cid in st.contracts:
		if st.contracts[cid].state == "loaded":
			n += int(st.contracts[cid].qty)
	return n

func _flows(st: Dictionary) -> int:
	var n := 0
	for g in st.tally:
		n += int(st.tally[g].made) - int(st.tally[g].used) - int(st.tally[g].burned)
	return n

## Everything costs what it takes to make and to bring (Tim, 15 Dec 2026).
func test_normal_prices_are_cost_plus() -> void:
	for g in Economy.goods():
		for p in World.PORTS:
			var n := Economy.norm(p, g)
			if Economy.makes(p, g):
				continue
			var cheapest := INF
			for o in Economy.sources(g):
				var d := World.path_length(World.shortest_path(o, p))
				cheapest = minf(cheapest, Economy.norm(o, g) + Economy.haul_cost(d))
			assert_true(absf(n - cheapest) < 0.5, "%s at %s: %.1f, brought for %.1f" % [g, p, n, cheapest])
	assert_true(Economy.norm("brassmoor", "parts") > 300 and Economy.norm("undertow", "parts") < 400, "parts are worth a few shifts")
	assert_eq(roundi(Economy.norm("cinder", "ore")), 55)

## Three months with only the world's own ships: prices hold within the
## swing, nothing jams, ports stay a sensible size, and every crate is
## accounted for. The world's ships can't keep every works in ore, fuel and
## parts (Brassmoor eats all the ore its two Cinder freighters bring), which
## is where a hand's ship comes in; but nobody goes hungry. Booms run further
## than they did when world ships turned down thin loads (16 Dec 2026).
func test_a_season_of_robots_stays_in_bounds() -> void:
	_robots()
	var st := Economy.fresh(T0)
	var start := _total(st)
	var at_cap := {}
	var dry := {}
	for h in 90 * 4:
		Economy.advance(st, T0 + (h + 1) * 21600)
		for p in Economy.cfg().ports:
			for g in Economy.goods():
				if not (Economy._consumes(p, g) or Economy.makes(p, g)):
					continue
				var f := float(Economy.stock(st, p, g)) / Economy.target(st, p, g)
				if f < 0.1:
					dry[p + " " + g] = true
				if (f < 0.1 and g == "rations") or f > 6.0:
					fail("%s %s at %.2f of target, day %d" % [p, g, f, h / 4])
					return
				if Economy.stock(st, p, g) >= Economy.capacity(st, p, g):
					at_cap[p + g] = int(at_cap.get(p + g, 0)) + 1
	assert_true(dry.size() <= 5, "only a few shelves ever ran dry: %s" % [dry.keys()])
	for k in at_cap:
		assert_true(at_cap[k] <= 4 * 45, "%s sat full %d quarter-days" % [k, at_cap[k]])
	for p in st.works:
		for i in st.works[p].size():
			var x := float(st.works[p][i].k) / float(Economy.book().works[p][i])
			assert_true(x >= 0.39 and x < 10.0, "%s works at x%.2f" % [p, x])
	assert_eq(_total(st), start + _flows(st), "freight is conserved")

func test_ports_grow_and_shrink_no_faster_than_they_should() -> void:
	_robots()
	var st := Economy.fresh(T0)
	for p in st.works:
		for i in st.works[p].size():
			var was := int(st.works[p][i].k)
			# a day of the best and the worst prices there can be
			assert_true(absf(pow(Economy._pace(9.0, true), 24) - exp(0.10)) < 0.0001, "up a tenth a day at most")
			assert_true(absf(pow(Economy._pace(-9.0, true), 24) - exp(-0.04)) < 0.0001, "down four in a hundred")
			assert_eq(Economy._pace(9.0, false), 1.0, "nothing grows while it goes short")
			assert_true(was > 0)
			return

## Tim, 15 Dec 2026: no robot pay; upkeep is "just being covered in parts".
func test_upkeep_comes_off_the_shelf_and_a_worked_crossing_costs_less() -> void:
	_robots()
	var id := "hearth"
	var v := World.voyage_at(id, T0) + 1
	var flown := int(World.SHIPS[id].leg) / 3600.0
	assert_true(absf(flown * 0.2 - 1.6) < 0.01, "eight hours under way is 1.6 crates of parts")
	var took := []
	for worked in [false, true]:
		World.fleet = {}
		var vt := World.voyage_times(id, v)
		if worked:
			var ev := []
			for i in World.SHIPS[id].slots.size():
				ev.append({"t": int(vt.depart) - 5, "station": World.SHIPS[id].slots[i], "seat": i, "gain": 0.8})
			World.fleet = {id: {"av": v, "as": vt.dwell_start, "ev": {str(v): ev}, "done": {}}}
		var st := Economy.fresh(T0)
		Economy._load(st, id, v)
		Economy._deliver(st, id, v, int(World.voyage_times(id, v).arrive))
		took.append(int(st.rows[World.voyage_times(id, v).to].parts.took))
		assert_eq(int(st.rows[World.voyage_times(id, v).from].fuel.took), roundi(World.route_length(id) * 60), "fuel by the distance, worked or not")
	assert_eq(took[0], 1600)
	assert_true(took[1] < took[0] / 5, "hands save parts: %d thousandths against %d" % [took[1], took[0]])
	World.fleet = {}

func test_a_captain_loads_what_pays_and_nothing_that_doesnt() -> void:
	_robots()
	var st := Economy.fresh(T0)
	var r := Economy.best_load(st, "kettle", "brassmoor", 30, 3600)
	assert_true(int(r.load.get("fuel", 0)) > 0, "fuel to Brassmoor pays")
	assert_true(float(r.sale) > float(r.cost))
	assert_true(Economy.best_load(st, "kettle", "brassmoor", 30, 3600, 500.0).load.is_empty(), "not for a gap that isn't there")
	var up := Economy.upkeep(st, "kettle", 10.0, 21600)
	assert_true(up > 350 and up < 550, "a robot crossing on the trunk costs about 480 CR: %.0f" % up)

func test_replay_in_pieces_matches_one_go() -> void:
	_robots()
	var a := Economy.fresh(T0)
	var b := Economy.fresh(T0)
	Economy.advance(a, T0 + 86400 * 2)
	var t := T0
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	while t < T0 + 86400 * 2:
		t = mini(T0 + 86400 * 2, t + rng.randi_range(1, 4000))
		Economy.advance(b, t)
		Economy.advance(b, t)    # a duplicate settles nothing twice
	assert_eq(JSON.stringify(a), JSON.stringify(b), "same state whichever way it's stepped")

func test_long_absence_skips_ahead_and_loses_nothing() -> void:
	_robots()
	var st := Economy.fresh(T0)
	Economy.advance(st, T0 + 86400)
	var before := _total(st) - _flows(st)
	Economy.advance(st, T0 + 86400 * 60)
	assert_eq(_total(st) - _flows(st), before, "nothing in a hold is lost over a month away")
	assert_eq(int(st.t), T0 + 86400 * 60)

func test_ships_carry_what_the_destination_is_short_of() -> void:
	_robots()
	var st := Economy.started(T0)
	var seen := {}
	var all := 0
	var wanted := 0
	for d in 10:
		Economy.advance(st, T0 + 86400 * (d + 1))
		for cid in st.contracts:
			var c: Dictionary = st.contracts[cid]
			seen["%s>%s:%s" % [c.from, c.to, c.good]] = true
			all += int(c.qty)
			# a hub may hold a little of what it doesn't use, for the next ship on
			wanted += int(c.qty) if Economy._consumes(c.to, c.good) else 0
			assert_true(int(c.qty) <= Economy.hold(c.ship), "fits her hold")
	assert_true(wanted > all * 0.85, "freight goes where it's used: %d of %d crates" % [wanted, all])
	assert_true(seen.has("kettle>brassmoor:fuel"), "fuel comes from Kettle")
	assert_true(seen.has("cinder>brassmoor:ore"), "ore comes from Cinder Cut")
	assert_true(seen.keys().any(func(k): return k.begins_with("sunstead>")), "Sunstead's goods go out")

func test_a_big_sale_walks_the_price_down() -> void:
	_robots()
	var st := Economy.fresh(T0)
	var one := Economy.walk(st, "brassmoor", "fuel", 1, true)
	var lots := Economy.walk(st, "brassmoor", "fuel", 400, true)
	assert_eq(int(lots.qty), 400)
	assert_true(int(lots.total) < int(one.total) * 400, "each crate fetches a little less")
	var flood := Economy.walk(st, "brassmoor", "fuel", 10000, true)
	assert_true(int(flood.qty) < 10000, "the warehouse stops buying at capacity")
	var q := Economy.quote(st, "kettle", "fuel")
	assert_true(int(q.buy) > int(q.sell), "a spread")
	var r := Economy.trade(st, "kettle", "fuel", 10000, false)
	assert_true(r.ok and Economy.available(st, "kettle", "fuel") >= Economy.target(st, "kettle", "fuel") / 4,
		"a quarter of target is kept back")

func test_named_crates_fill_the_turnaround() -> void:
	_robots()
	var st := Economy.started(T0)
	for id in World.SHIPS:
		var v := World.voyage_at(id, T0)
		var n := 0
		for s in Economy.sequence(st, id, v):
			n += int(s[1])
		assert_eq(n, World.manifest_size(id), "%s: every crate has a name" % id)
	var m := World.manifest_size("molly")
	var all := Economy.name_crates(st, "molly", World.voyage_at("molly", T0), 0, m)
	var sum := 0
	for g in all:
		sum += int(all[g])
	assert_eq(sum, m)

func test_an_old_save_keeps_the_hand_and_starts_the_timetables_over() -> void:
	for version in [3, 4]:
		var g: GameService = load("res://autoload/game_service.gd").new()
		g.persist = false
		g.reset()
		g.sign_on("OLDHAND", Crew.default_look())
		var old := g.get_state()
		old.version = version
		old.location = {"kind": "ship", "ship": "tern", "voyage": 4}
		old.berths = {"tern:4": 0}
		old.fleet = {"tern": {"av": 4, "as": 0, "ev": {}, "done": {}}}
		old.economy = {"t": 0, "rows": {}}
		var st := g._from_old(old)
		assert_eq(int(st.version), GameService.SAVE_VERSION)
		assert_eq(st.profile.name, "OLDHAND")
		assert_true(st.fleet.is_empty() and st.berths.is_empty() and not st.has("economy"))
		if version == 3:
			assert_eq(int(st.credits), g.credits())
			assert_eq(st.location, {"kind": "port", "port": "brassmoor"}, "ashore at Brassmoor")
		else:
			assert_eq(int(st.credits), g.credits() + int(World.SHIPS.tern.fare), "paid for the crossing")
			assert_eq(st.location, {"kind": "port", "port": "sunstead"}, "ashore where she was bound")
		assert_eq(g.pay_terms("molly").kind, "flat", "NPC owners pay flat")
		g.free()

func test_hoist_crates_carry_named_goods() -> void:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	var named := {}
	for i in 600:
		for id in World.ships_at_port("kettle", g.now()):
			var w := World.ship_at(id, g.now())
			var ta := World.turnaround(id, int(w.voyage), g.now())
			if Economy.hold(id) > 0 and ta.phase == "load" and int(ta.left) > 4 and not g.cargo(id, int(w.voyage)).is_empty():
				var r := g._apply_cargo(id, int(w.voyage), 1, 3)
				named = r.get("goods", {})
				break
		if not named.is_empty():
			break
		g.advance_time(120)
	assert_true(not named.is_empty(), "found a ship loading at Kettle")
	var n := 0
	for k in named:
		n += int(named[k])
	assert_eq(n, 3, "every crate moved has a name: %s" % JSON.stringify(named))
	g.free()
