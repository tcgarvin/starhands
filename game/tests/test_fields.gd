extends TestCase
## Mining fields are places of their own (Tim, 17 Dec 2026: "we're not
## mining at an outpost, we have to go somewhere"): a hand's Cob sets her
## course for one, fills her hold, and sells the ore at any port; her robot
## captain does the same in idle play.

const T0 := World.EPOCH + 86400 * 3
const FLOAT := 20000

func _done() -> void:
	World.fleet = {}
	World.commission({})

func test_fields_are_ends_never_on_the_way() -> void:
	assert_eq(World.shortest_path("cinder", "scree"), ["cinder", "scree"])
	assert_eq(World.shortest_path("scree", "brassmoor"), ["scree", "cinder", "brassmoor"])
	assert_true(World.has_lane("scree", "cinder") and World.has_lane("stitch", "shingle"))
	assert_true(not World.has_lane("scree", "brassmoor"))
	for a in World.PORTS:
		for b in World.PORTS:
			if a != b:
				assert_true(World.shortest_path(a, b).all(func(p): return not World.is_field(p)), "%s-%s passes no field" % [a, b])
	var s := World.shortest_path("scree", "shingle")
	assert_eq(s[0], "scree")
	assert_eq(s[-1], "shingle")
	assert_true(s.slice(1, -1).all(func(p): return World.PORTS.has(p)))
	for f in World.FIELDS:
		assert_true(not World.spurs(f).is_empty(), "%s has a lane" % f)
		assert_true(World.field_port(f) in World.spurs(f))
		assert_true(World.neighbours(World.field_port(f)).all(func(p): return World.PORTS.has(p)), "ports' lanes stay port to port")

func _svc() -> GameService:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	return g

func _cob() -> GameService:
	var g := _svc()
	g.dev_own("GRIT", "", 0.0, FLOAT, "cob")
	g.board_mine()
	g.set_idle_after(0)
	return g

func _adds_up(g: GameService) -> void:
	var b := g.books("own1")
	var hold := 0
	for x in Economy.aboard(g._state.economy, "own1").cargo.values():
		hold += int(x.paid)
	assert_eq(int(b.purse), int(b.sold) - int(b.spent) - int(b.wages) - int(b.get("taken", 0)) - int(b.goods) - int(b.fuel) - hold, "her books add up")
	assert_true(int(b.purse) >= 0)

func test_a_dray_cant_mine() -> void:
	var g := _svc()
	g.dev_own("TESS", "", 0.0, FLOAT)
	g.board_mine()
	g.set_idle_after(0)
	assert_true(g.courses().all(func(k): return not World.is_field(k.to)), "no fields on her chart table")
	assert_true(not g.cast_off("scree").ok)
	g.free()
	_done()

func test_a_cob_mines_and_sells_anywhere() -> void:
	var g := _cob()
	assert_eq(World.SHIPS.own1.hull, "cob")
	assert_true(World.is_miner("own1"))
	var k: Array = g.courses().filter(func(x): return x.to == "scree")
	assert_eq(k.size(), 1, "the Scree is on her chart table")
	assert_eq(int(k[0].room), 10, "an empty hold to fill")
	assert_true(g.cast_off("scree").ok, "she sets her course for a field")
	var vt := World.voyage_times("own1", 0)
	assert_eq(vt.via, ["cinder"], "by Cinder Cut")
	g.advance_time(int(vt.arrive) - g.now() + 60)
	var c := g.command()
	assert_true(c.field, "out on the field")
	assert_eq(c.at, "scree")
	assert_eq(String(c.mining.phase), "mining")
	assert_true(not g.buy_cargo("ore", 1).ok, "no market out here")
	# she fills her hold, then lies there for orders
	g.advance_time(World.COB_MINE + 600)
	c = g.command()
	assert_eq(String(c.mining.phase), "full")
	assert_eq(int(c.ore), 10)
	assert_eq(c.state, "port", "waiting on her captain")
	var sale: Array = g.courses().filter(func(x): return x.to == "brassmoor")
	assert_true(int(sale[0].sale) > 500, "her ore priced at Brassmoor")
	assert_true(g.cast_off("brassmoor").ok)
	g.advance_time(60)
	assert_eq(int(Economy.aboard(g._state.economy, "own1").cargo.ore.qty), 10, "ore in her hold")
	g.advance_time(int(World.voyage_times("own1", g.command().voyage).arrive) - g.now() + 60)
	c = g.command()
	assert_eq(c.at, "brassmoor")
	var before := int(c.purse)
	var r := g.sell_cargo("ore", 99)
	assert_true(r.ok and int(r.qty) == 10, "sold at a port that wants it")
	assert_true(int(g.command().purse) > before + 500)
	_adds_up(g)
	g.free()
	_done()

func test_leaving_early_takes_what_shes_cut() -> void:
	var g := _cob()
	g.cast_off("scree")
	g.advance_time(int(World.voyage_times("own1", 0).arrive) - g.now() + World.COB_MINE / 2)
	var c := g.command()
	assert_eq(String(c.mining.phase), "mining")
	var ore := int(c.ore)
	assert_true(ore >= 4 and ore <= 6, "about half: %d" % ore)
	assert_true(g.cast_off("cinder").ok, "off before she's full")
	g.advance_time(30)
	assert_eq(int(Economy.aboard(g._state.economy, "own1").cargo.ore.qty), ore)
	# back out with ore aboard: she fills only the room left
	g.advance_time(int(World.voyage_times("own1", g.command().voyage).arrive) - g.now() + 60)
	var k: Array = g.courses().filter(func(x): return x.to == "scree")
	assert_eq(int(k[0].room), 10 - ore)
	# her cutters wore parts for every crate (cut_wear): stock up again
	assert_true(g.buy_supplies("parts").ok)
	assert_true(g.cast_off("scree").ok)
	g.advance_time(int(World.voyage_times("own1", g.command().voyage).arrive) - g.now() + World.COB_MINE)
	assert_eq(int(g.command().ore), 10 - ore, "the rest of her hold")
	_adds_up(g)
	g.free()
	_done()

func test_her_robot_captain_mines() -> void:
	var g := _cob()
	assert_true(g.start_route().ok)
	var p := g.idle_plan()
	assert_true(p.lanes.size() > 0 and bool(p.lanes[0].get("dig", false)), "mining runs first")
	assert_true(World.is_field(String(p.pick)), "he'd go mining: %s" % p.pick)
	g.advance_time(8 * 86400)
	var b := g.books("own1")
	assert_true(int(b.get("mined", 0)) >= 20, "he's mined: %d" % int(b.get("mined", 0)))
	assert_true(int(b.sold) > 2000, "and sold it: %d" % int(b.sold))
	_adds_up(g)
	g.free()
	_done()

## Tim (17 Dec 2026): the idle modes should make about the same, within some
## margin. Three idle Drays trading and three idle Cobs mining, a month on.
func test_idle_mining_pays_about_what_idle_trading_does() -> void:
	World.fleet = {}
	var ships := {}
	var ports := ["brassmoor", "cinder", "stitch"]
	for i in 3:
		ships["d%d" % i] = World.new_ship("dray", "D%d" % i, "hand:sim", "SIM", ports[i], World.neighbours(ports[i])[0], T0)
		ships["c%d" % i] = World.new_ship("cob", "C%d" % i, "hand:sim", "SIM", ports[i], World.neighbours(ports[i])[0], T0)
	World.commission(ships)
	var st := Economy.fresh(T0)
	for id in ships:
		World.fleet[id] = {"av": 0, "as": T0, "ev": {}, "done": {}}
		Economy.enroll(st, id, T0)
		Economy.books(st, id).purse = FLOAT
	var days := 30
	Economy.advance(st, T0 + days * 86400)
	var made := {"d": 0.0, "c": 0.0}
	for id in ships:
		var b := Economy.books(st, id)
		made[id.left(1)] += float(int(b.purse) + int(b.fuel) + Economy.cargo_cost(st, id) - FLOAT) / days / 3.0
	assert_true(made.c > 0.0 and made.d > 0.0, "both make money: %s" % made)
	var r: float = made.c / made.d
	print("  idle a day: mining %.0f, trading %.0f" % [made.c, made.d])
	assert_true(r > 0.6 and r < 1.6, "mining %.0f a day against trading %.0f (x%.2f)" % [made.c, made.d, r])
	_done()
