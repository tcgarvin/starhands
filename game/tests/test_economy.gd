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

## The calibration test: a month with robots only.
func test_a_month_of_robots_stays_in_bounds() -> void:
	_robots()
	var st := Economy.fresh(T0)
	var start := _total(st)
	var at_cap := {}
	for h in 30 * 24:
		Economy.advance(st, T0 + (h + 1) * 3600)
		if h < 48:
			continue      # settling in from everything-at-target
		for p in Economy.cfg().ports:
			for g in Economy.goods():
				if not (Economy._consumes(p, g) or Economy.makes(p, g)):
					continue
				var rc := Economy.row_cfg(p, g)
				var f := float(Economy.stock(st, p, g)) / float(rc.target)
				if f < 0.3 or f > 2.5:
					fail("%s %s at %.2f of target, hour %d" % [p, g, f, h])
					return
				if Economy.stock(st, p, g) >= int(rc.capacity) * 0.95:
					at_cap[p + g] = int(at_cap.get(p + g, 0)) + 1
	for k in at_cap:
		assert_true(at_cap[k] <= 6, "%s sat at capacity %d hours" % [k, at_cap[k]])
	assert_eq(_total(st), start + _flows(st), "freight is conserved")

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

func test_long_absence_replays_a_week_and_loses_nothing() -> void:
	_robots()
	var st := Economy.fresh(T0)
	Economy.advance(st, T0 + 86400)
	var before := _total(st) - _flows(st)
	Economy.advance(st, T0 + 86400 * 30)
	assert_eq(_total(st) - _flows(st), before, "nothing in a hold is lost over a month away")
	assert_eq(int(st.t), T0 + 86400 * 30)

func test_ships_carry_what_the_destination_is_short_of() -> void:
	_robots()
	var st := Economy.started(T0)
	Economy.advance(st, T0 + 86400)
	var seen := {}
	for cid in st.contracts:
		var c: Dictionary = st.contracts[cid]
		seen["%s>%s:%s" % [c.from, c.to, c.good]] = true
		assert_true(Economy._consumes(c.to, c.good), "%s is wanted at %s" % [c.good, c.to])
		assert_true(int(c.qty) <= Economy.hold(c.ship), "fits her hold")
	assert_true(seen.has("kettle>brassmoor:fuel"), "fuel comes from Kettle")
	assert_true(seen.has("cinder>brassmoor:ore"), "ore comes from Cinder Cut")
	assert_true(seen.has("sunstead>brassmoor:crops"), "crops come from Sunstead")

func test_a_big_sale_walks_the_price_down() -> void:
	_robots()
	var st := Economy.fresh(T0)
	var one := Economy.walk(st, "brassmoor", "fuel", 1, true)
	var forty := Economy.walk(st, "brassmoor", "fuel", 40, true)
	assert_eq(int(forty.qty), 40)
	assert_true(int(forty.total) < int(one.total) * 40, "each crate fetches a little less")
	var flood := Economy.walk(st, "brassmoor", "fuel", 10000, true)
	assert_true(int(flood.qty) < 10000, "the warehouse stops buying at capacity")
	var q := Economy.quote(st, "kettle", "fuel")
	assert_true(int(q.buy) > int(q.sell), "a spread")
	var r := Economy.trade(st, "kettle", "fuel", 10000, false)
	assert_true(r.ok and Economy.available(st, "kettle", "fuel") >= Economy.row_cfg("kettle", "fuel").target / 4,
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

func test_a_version_3_save_keeps_the_hand_and_starts_the_timetables_over() -> void:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("OLDHAND", Crew.default_look())
	var old := g.get_state()
	old.version = 3
	old.location = {"kind": "ship", "ship": "tern", "voyage": 4}
	old.berths = {"tern:4": 0}
	old.fleet = {"tern": {"av": 4, "as": 0, "ev": {}, "done": {}}}
	var st := g._from_v3(old)
	assert_eq(st.profile.name, "OLDHAND")
	assert_eq(int(st.credits), g.credits())
	assert_eq(st.location, {"kind": "port", "port": "brassmoor"}, "ashore at Brassmoor")
	assert_true(st.fleet.is_empty() and st.berths.is_empty())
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
