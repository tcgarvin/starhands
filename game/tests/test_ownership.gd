extends TestCase
## Ships hands own, and the world's ships run as idle ships with NPC owners
## (Tim, 16 Dec 2026; docs/ownership).

const T0 := World.EPOCH + 86400 * 3
const FLOAT := 20000    # what her owner puts in her purse

func _with_dray(a := "brassmoor", b := "kettle") -> Dictionary:
	World.fleet = {}
	var sh := World.new_dray("TESS", "hand:1", "TESTER", a, b, T0)
	World.commission({"own1": sh})
	World.fleet["own1"] = {"av": 0, "as": T0, "ev": {}, "done": {}}
	var st := Economy.fresh(T0)
	Economy.enroll(st, "own1", T0)
	Economy.books(st, "own1").purse = FLOAT
	return st

func _done() -> void:
	World.fleet = {}
	World.commission({})

func test_only_two_settings_set_the_worlds_ships_apart() -> void:
	_with_dray()
	for id in World.WORLD_SHIPS:
		assert_true(World.SHIPS[id].on_time and World.SHIPS[id].backed, "%s keeps time and is backed" % id)
		assert_true(not World.captained(id))
	assert_true(World.captained("own1"), "a hand's ship has a captain who decides")
	assert_true(not World.SHIPS.own1.has("on_time") and not World.SHIPS.own1.has("backed"))
	_done()
	assert_true(not World.SHIPS.has("own1"), "struck off the register")

func test_every_ship_keeps_books_that_add_up() -> void:
	var st := _with_dray()
	Economy.advance(st, T0 + 86400 * 20)
	for id in World.SHIPS:
		var b := Economy.books(st, id)
		assert_true(int(b.trips) > 3, "%s made crossings" % id)
		var had := FLOAT - int(b.goods) - int(b.fuel) if World.captained(id) else 0    # less the crossing in hand, paid for as she goes
		assert_eq(int(b.purse), had + int(b.sold) - int(b.spent) - int(b.wages) + int(b.covered), "%s: the purse is what's left" % id)
		if World.captained(id):
			assert_eq(int(b.covered), 0, "nobody covers a hand's losses")
		else:
			assert_true(int(b.purse) >= 0, "%s can't go broke" % id)
	_done()

func test_a_captain_waits_when_nothing_pays_and_a_world_ship_sails() -> void:
	var st := _with_dray()
	# no gap in price anywhere, so no run covers upkeep
	var swing: float = Economy.cfg().swing
	var norms: Dictionary = Economy.book().norm
	var flat := {}
	for p in norms:
		flat[p] = {}
		for g in norms[p]:
			flat[p][g] = 100.0
	Economy._book.norm = flat
	Economy._cfg.swing = 0.0
	var t := T0 + 86400
	Economy.advance(st, t)
	assert_eq(int(Economy.books(st, "own1").trips), 0, "she hasn't sailed")
	assert_true(World.waiting("own1", 0, t), "she's waiting")
	assert_eq(World.ship_at("own1", t).state, "docked")
	assert_eq(int(World.turnaround("own1", 0, t).left), 0, "and there's no loading to be paid for meanwhile")
	assert_true(int(Economy.books(st, "magpie").trips) > 2, "a world ship sails regardless")
	assert_true(int(Economy.books(st, "magpie").covered) > 0, "at the world's expense")
	# a hired hand aboard: she loads and goes
	World.fleet.own1.aboard = {"0": 1}
	World.fleet.own1.wait["0"] = t - T0
	Economy.advance(st, t + 1300)
	assert_eq(World.ship_at("own1", t + 1300).state, "transit", "she sails with a hand aboard")
	Economy._cfg.swing = swing
	Economy._book.norm = norms
	_done()

func test_changing_lanes_keeps_her_history_straight() -> void:
	var st := _with_dray()
	Economy.advance(st, T0 + 86400 * 4)
	var id := "own1"
	var v := World.voyage_at(id, T0 + 86400 * 4)
	var before := []
	for k in range(v - 3, v + 1):
		before.append(World.voyage_times(id, k))
	var here: String = before[3].from
	var to: String = World.neighbours(here).filter(func(n): return n != before[3].to)[0]
	World.reroute(id, v, to)
	for k in 3:
		var now := World.voyage_times(id, v - 3 + k)
		for key in ["dwell_start", "depart", "arrive", "from", "to"]:
			assert_eq(now[key], before[k][key], "voyage %d's %s" % [v - 3 + k, key])
		assert_eq(World.voyage_at(id, int(now.depart) + 5), v - 3 + k, "the clock agrees")
	var nx := World.voyage_times(id, v)
	assert_eq(nx.from, here)
	assert_eq(nx.to, to)
	assert_eq(int(nx.dwell_start), int(before[3].dwell_start))
	assert_eq(int(nx.arrive) - int(nx.depart), roundi(2160 * World.lane_length(here, to)), "at the new lane's length")
	assert_eq(World.voyage_times(id, v + 1).to, here, "and back again")
	_done()

func test_a_month_in_one_go_or_in_pieces() -> void:
	var out := []
	for pieces in [1, 97]:
		var st := _with_dray("brassmoor", "cinder")
		for i in pieces:
			Economy.advance(st, T0 + 86400 * 30 * (i + 1) / pieces)
		out.append(JSON.stringify([st, World.SHIPS.own1.route, World.voyage_at("own1", T0 + 86400 * 30)]))
		if pieces == 1:
			assert_true(int(Economy.books(st, "own1").trips) > 40, "she worked the whole month")
	assert_eq(out[0], out[1], "same books, same place")
	_done()

func test_a_very_long_absence_is_paid_once() -> void:
	var st := _with_dray()
	Economy.advance(st, T0 + 86400 * 20)
	var b: Dictionary = Economy.books(st, "own1").duplicate()
	Economy.advance(st, T0 + 86400 * 200)
	var c: Dictionary = Economy.books(st, "own1").duplicate()
	assert_true(int(c.purse) > int(b.purse), "she kept earning")
	assert_eq(int(c.purse), FLOAT + int(c.sold) - int(c.spent) - int(c.wages) - int(c.goods) - int(c.fuel), "and it still adds up")
	Economy.advance(st, T0 + 86400 * 200)
	assert_eq(int(Economy.books(st, "own1").purse), int(c.purse), "once")
	_done()

# --- through the game service ------------------------------------------------------

func _svc() -> GameService:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	return g

func test_buying_her() -> void:
	var g := _svc()
	assert_eq(g.owned_ships(), [], "nobody starts with a ship")
	assert_true(not g.buy_ship("TESS").ok, "she costs 7,500")
	var normal := Economy.norm("kettle", "fuel")
	g.dev_credits(World.TUG_PRICE)
	g.dev_place("kettle")
	assert_true(not g.buy_ship("TESS").ok, "she's at Brassmoor")
	g.dev_place("brassmoor")
	assert_true(not g.buy_ship("  ").ok, "she needs a name")
	assert_true(not g.buy_ship("magpie").ok, "and not one that's taken")
	var had := g.credits()
	var r := g.buy_ship("TESS")
	assert_true(r.ok)
	assert_eq(g.credits(), had - World.TUG_PRICE)
	assert_eq(g.owned_ships().size(), 1)
	var w := World.ship_at(r.ship, g.now())
	assert_eq([w.state, w.at], ["docked", "brassmoor"], "she's at the dock")
	assert_true(not g.buy_ship("TWO").ok, "one ship a hand")
	Economy._book.clear()
	assert_eq(Economy.norm("kettle", "fuel"), normal, "a hand's ship doesn't move normal prices")
	g.free()
	_done()

func test_a_month_away_comes_back_to_books_that_add_up() -> void:
	var g := _svc()
	g.dev_own("TESS", "cinder", 0.0, FLOAT)
	g.mark_seen()
	var had := g.credits()
	g.advance_time(30 * 86400)
	var d := g.dispatch()
	assert_true(int(d.ship.trips) > 40, "the dispatch counts her crossings")
	var b := g.books("own1")
	assert_eq(int(d.ship.net), int(b.sold) - int(b.spent), "and says what she made")
	_adds_up(g)
	g.mark_seen()
	assert_true(g.dispatch().is_empty(), "once")
	assert_true(int(b.purse) > 0, "a month's trade pays")
	var t := g.take_purse()
	assert_eq(g.credits(), had + int(b.purse), "it's yours to take")
	assert_eq(int(t.amount), int(b.purse))
	assert_eq(int(g.books("own1").purse), 0)
	g.free()
	_done()

func test_a_save_brings_her_back() -> void:
	var g := _svc()
	g.dev_own("TESS", "cinder", 3.0, FLOAT)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(g._state))
	var before := World.voyage_times("own1", World.voyage_at("own1", g.now()))
	World.commission({})
	World.fleet = saved.fleet
	World.commission(saved.ships)
	var after := World.voyage_times("own1", World.voyage_at("own1", g.now()))
	assert_eq([int(after.depart), int(after.arrive), after.to], [int(before.depart), int(before.arrive), before.to])
	g.free()
	_done()

func test_working_your_own_ship_pays_her_not_you() -> void:
	var g := _svc()
	g.dev_own("TESS", "", 0.0, FLOAT)
	g.set_idle_after(0)
	g.dev_place("kettle")
	var had := g.credits()
	assert_true(g.board_mine().ok, "aboard from another port")
	assert_eq(int(g.books("own1").purse), FLOAT - GameService.TELEPORT_FARE, "on her purse")
	assert_eq(g.location().ship, "own1")
	assert_eq(g.shift_quote("own1", "engine"), 0)
	assert_eq(g.berth_station(), "electrical")
	var sh := g.begin_shift({"kind": "aboard", "ship": "own1", "station": "electrical"})
	assert_true(sh.ok)
	g.advance_time(120)
	var r := g.submit_shift(sh.id, [], 120.0)
	assert_true(r.ok)
	assert_true(r.ship.mine)
	assert_eq(int(r.base) + int(r.bonus), 0, "no wage")
	assert_true(g.cast_off("cinder").ok)
	g.advance_time(86400)
	assert_eq(g.credits(), had, "and no fare")
	assert_eq(g.location().ship, "own1", "still aboard when she docks")
	assert_eq(int(g.location().voyage), 1, "in her next port")
	assert_eq([g.command().state, g.command().at], ["port", "cinder"], "waiting for orders")
	g.free()
	_done()

## docs/ownership: one hand buys a ship, another joins, works and leaves,
## and every credit is accounted for.
func test_two_hands_one_ship() -> void:
	var g := _svc()
	g.dev_own("TESS", "cinder", 0.0, FLOAT)
	g.hand = "hand:2"    # someone else now
	assert_true(not g.is_mine("own1"))
	var had := g.credits()
	var w := World.ship_at("own1", g.now())
	assert_true(g.sign_berth("own1", int(w.voyage)).ok, "she takes a hand at her dock")
	assert_eq(g.pay_terms("own1").kind, "flat")
	var sh := g.begin_shift({"kind": "aboard", "ship": "own1", "station": "electrical"})
	g.advance_time(60)
	var r := g.submit_shift(sh.id, [], 60.0)
	assert_true(r.ok)
	var pay: int = int(r.base) + int(r.bonus)
	g.leave_ship()
	assert_eq(g.credits(), had + pay, "the hand is paid")
	var b := g.books("own1")
	assert_eq(int(b.wages), pay, "by her purse")
	assert_eq(int(b.purse), FLOAT - int(b.goods) - int(b.fuel) - pay, "and nowhere else")
	g.free()
	_done()

# --- captaining her (Tim, 16 Dec: "the gameplay is the captaining") ------------------

func _captain() -> GameService:
	var g := _svc()
	g.dev_own("TESS", "", 0.0, FLOAT)
	g.board_mine()
	g.set_idle_after(0)    # idle mode has its own tests, below
	return g

func _adds_up(g: GameService) -> void:
	var b := g.books("own1")
	var hold := 0
	for x in Economy.aboard(g._state.economy, "own1").cargo.values():
		hold += int(x.paid)
	assert_eq(int(b.purse), int(b.sold) - int(b.spent) - int(b.wages) - int(b.get("taken", 0)) - int(b.goods) - int(b.fuel) - hold, "her books add up")
	assert_true(int(b.purse) >= 0)
	var s := g.statement("own1")
	assert_eq(int(s.start) + int(s.fund) + int(s.take) + int(s.cash), int(s.purse), "her register adds up")
	var lines: Array = g.register("own1").lines
	if not lines.is_empty():
		assert_eq(int(lines[-1].bal), int(s.purse), "its last line is her purse")

func test_her_register_and_pl() -> void:
	var g := _captain()
	var m := g.market().filter(func(x): return int(x.best) > int(x.buy))
	var pick: Dictionary = m[0]
	var r := g.buy_cargo(pick.good, 4)
	g.buy_cargo(pick.good, 2)
	g.buy_supplies("fuel")
	var lines: Array = g.register("own1").lines
	var bought := lines.filter(func(e): return e.k == "cargo")
	assert_eq(bought.size(), 1, "a crate at a time makes one line")
	assert_eq(int(bought[0].q), int(r.qty) + 2)
	assert_true(lines.any(func(e): return e.k == "fuel" and int(e.n) < 0), "her supplies")
	_adds_up(g)
	var s := g.statement("own1")
	assert_true(int(s.cargo) < 0 and int(s.stock) == -int(s.cargo), "cargo aboard isn't a loss")
	assert_eq(int(s.profit), int(s.fuel), "only the fuel's spent so far")
	assert_true(g.cast_off(pick.best_at).ok)
	g.advance_time(3 * 86400)
	g.sell_cargo(pick.good, 999)
	_adds_up(g)
	s = g.statement("own1")
	assert_true(int(s.sales) > 0 and int(s.stock) == 0, "sold")
	assert_eq(int(s.profit), int(s.sales) + int(s.cargo) + int(s.fuel) + int(s.parts) + int(s.wages) + int(s.teleport) + int(s.away))
	g.take_purse(100)
	assert_eq(int(g.statement("own1").take), -100, "her owner's money isn't profit")
	assert_eq(int(g.statement("own1").profit), int(s.profit))
	g.reset_register()
	s = g.statement("own1")
	assert_eq([int(s.cash), int(s.profit), g.register("own1").lines.size()], [0, 0, 0], "a reset starts again")
	assert_eq(int(s.start), int(s.purse))
	_adds_up(g)
	g.free()
	_done()

func test_cargo_bought_before_the_register_is_costed_when_sold() -> void:
	var g := _captain()
	var m := g.market().filter(func(x): return int(x.best) > int(x.buy))
	var pick: Dictionary = m[0]
	var r := g.buy_cargo(pick.good, 6)
	g.reset_register()    # with her hold full, as Tim's was
	assert_true(g.cast_off(pick.best_at).ok)
	g.advance_time(3 * 86400)
	var sold := g.sell_cargo(pick.good, 999)
	var s := g.statement("own1")
	assert_eq(int(s.sales), int(sold.total))
	assert_eq(int(s.cogs), -int(r.total), "what those crates cost, though bought before")
	assert_eq(int(s.cargo), 0, "nothing bought since")
	assert_eq(int(s.margin), int(sold.made))
	assert_eq(int(s.profit), int(s.margin) + int(s.fuel) + int(s.parts), "margin less running costs")
	_adds_up(g)
	g.free()
	_done()

func test_a_new_ship_waits_for_her_owner() -> void:
	var g := _captain()
	for days in [0, 1, 9, 80]:
		g.advance_time(days * 86400)
		var c := g.command()
		assert_eq([c.state, c.at, c.route, int(c.voyage)], ["port", "brassmoor", false, 0], "%d days on she's where you left her" % days)
	assert_eq(int(g.books("own1").trips), 0)
	assert_eq(int(g.books("own1").purse), FLOAT, "and it cost nothing")
	g.free()
	_done()

func test_trading_a_crossing() -> void:
	var g := _captain()
	var m := g.market().filter(func(x): return int(x.best) > int(x.buy))
	assert_true(not m.is_empty(), "something's worth carrying")
	var pick: Dictionary = m[0]
	for x in m:
		if int(x.best) - int(x.buy) > int(pick.best) - int(pick.buy):
			pick = x
	var stock := Economy.stock(g._state.economy, "brassmoor", pick.good)
	var r := g.buy_cargo(pick.good, 12)
	assert_true(r.ok)
	assert_eq(Economy.stock(g._state.economy, "brassmoor", pick.good), stock - int(r.qty), "off the shelf")
	assert_eq(int(g.command().purse), FLOAT - int(r.total), "paid for")
	assert_eq(int(g.command().crates), int(r.qty), "to be loaded")
	assert_true(g.cast_off(pick.best_at).ok)
	assert_eq(g.command().state, "loading")
	assert_eq(int(g.command().left), int(r.qty) * 20, "twenty seconds a crate")
	assert_true(not g.buy_cargo(pick.good, 1).ok, "too late to buy")
	g.advance_time(int(r.qty) * 20 + 5)
	assert_eq([g.command().state, g.command().to], ["sea", pick.best_at])
	assert_true(not g.sell_cargo(pick.good, 1).ok, "no market at sea")
	g.advance_time(int(g.command().left) + 1)
	assert_eq([g.command().state, g.command().at], ["port", pick.best_at])
	assert_true(float(g.command().fuel) < 2.0 and float(g.command().parts) < 2.0, "out of her lockers")
	assert_eq(int(g.command().purse), FLOAT - int(r.total), "which were paid for")
	var s := g.sell_cargo(pick.good, 999)
	assert_eq(int(s.qty), int(r.qty))
	assert_eq(int(g.command().purse), FLOAT + int(s.total) - int(r.total), "the sale goes in her purse")
	assert_true(int(s.made) > 0, "arbitrage pays")
	_adds_up(g)
	g.free()
	_done()

func test_supplies() -> void:
	var g := _captain()
	assert_eq(g.courses().size(), World.PORTS.size() - 1, "every other port")
	assert_eq(g.courses().filter(func(k): return int(k.legs) == 1).size(), World.neighbours("brassmoor").size(), "one lane to her neighbours")
	var h := Economy.aboard(g._state.economy, "own1")
	h.fuel = 0
	assert_true(not g.cast_off("kettle").ok, "not without fuel")
	assert_eq(g.command().state, "port")
	assert_true(g.buy_supplies("fuel").ok)
	assert_true(int(g.command().purse) < FLOAT, "from her purse")
	for i in 8:
		g.buy_supplies("parts")
	assert_true(float(g.command().parts) <= 5.0, "a locker holds five")
	assert_true(g.cast_off("kettle").ok)
	_adds_up(g)
	g.free()
	_done()

func test_sailing_empty_and_thinking_again() -> void:
	var g := _captain()
	assert_true(not g.cast_off("brassmoor").ok, "she's there")
	assert_true(g.cast_off("kettle").ok)
	assert_eq(g.command().state, "sea", "nothing to load: she's away")
	g.advance_time(int(g.command().left) + 1)
	assert_eq(g.command().at, "kettle")
	g.buy_cargo("fuel", 10)
	g.cast_off("brassmoor")
	g.advance_time(60)
	assert_true(g.take_command().ok, "stay in port after all")
	assert_eq([g.command().state, int(g.command().crates)], ["port", 7], "three are stowed")
	g.advance_time(7200)
	assert_eq([g.command().state, int(g.command().crates)], ["port", 0])
	assert_true(g.sell_cargo("fuel", 3).ok)
	_adds_up(g)
	g.free()
	_done()

func test_an_idle_route_and_back() -> void:
	var g := _captain()
	g.buy_cargo("parts", 5)
	assert_true(g.start_route("cinder").ok)
	assert_true(g.command().route)
	assert_true(g.command().cargo.is_empty(), "he sells what you'd bought")
	assert_true(not g.buy_cargo("parts", 1).ok, "he does the trading now")
	g.leave_ship()
	g.advance_time(5 * 86400)
	var trips := int(g.books("own1").trips)
	assert_true(trips > 5, "she worked while you were away")
	assert_true(g.take_command().ok)
	g.advance_time(86400)
	assert_eq(g.command().state, "port", "she docks and waits")
	assert_true(int(g.books("own1").trips) <= trips + 1)
	for cid in g._state.economy.contracts:
		var k: Dictionary = g._state.economy.contracts[cid]
		assert_true(k.ship != "own1" or not k.state in ["assigned", "loaded"], "nothing left booked: %s" % k)
	assert_eq(g.location().kind, "port")
	_adds_up(g)
	# and from the middle of his loading
	g.start_route(World.neighbours(g.command().at)[0])
	g.take_command()
	for p in g._state.economy.rows:
		for x in g._state.economy.rows[p]:
			assert_true(int(g._state.economy.rows[p][x].reserved) >= 0)
	assert_eq(g.command().state, "port")
	g.free()
	_done()

func test_a_cargo_shift_in_port_moves_what_you_bought() -> void:
	var g := _captain()
	g.buy_cargo("parts", 10)
	var n := int(g.command().crates)
	var r := g._apply_cargo("own1", 0, 0, 6)
	assert_eq([r.applied, int(r.left)], [true, n - 6])
	assert_eq(r.goods, {"parts": 6})
	assert_eq(int(g.command().crates), n - 6)
	g.free()
	_done()

func test_a_captains_save_comes_back() -> void:
	var g := _captain()
	g.buy_cargo("parts", 10)
	g.cast_off("cinder")
	var a := g.command()
	g._state = JSON.parse_string(JSON.stringify(g._state))
	g._bind_fleet()
	World._chains.clear()
	var b := g.command()
	for k in ["state", "left", "crates", "to", "room", "fuel"]:
		assert_eq(b[k], a[k], k)
	g.advance_time(86400)
	assert_eq(g.command().at, "cinder")
	assert_true(g.sell_cargo("parts", 10).ok)
	g.free()
	_done()

# --- her purse (Tim, 16 Dec: never negative; the owner adds funds as well as takes) --

func test_an_empty_purse_buys_nothing() -> void:
	var g := _svc()
	g.dev_own("TESS", "", 0.0)
	g.board_mine()
	assert_eq(int(g.command().purse), 0)
	assert_true(not g.buy_cargo("crops", 5).ok)
	assert_true(not g.buy_supplies("fuel").ok)
	g.dev_credits(1000)
	var had := g.credits()
	assert_true(g.fund_purse(200).ok)
	assert_eq([g.credits(), int(g.command().purse)], [had - 200, 200], "from your pocket to her purse")
	var r := g.buy_cargo("crops", 30)
	assert_true(r.ok and int(r.qty) < 30 and int(r.total) <= 200, "as many as it stretches to")
	assert_true(int(g.command().purse) >= 0)
	g.fund_purse(1 << 40)
	assert_eq(g.credits(), 0, "no more than you have")
	assert_true(not g.fund_purse(10).ok)
	g.take_purse(50)
	assert_eq(g.credits(), 50)
	_adds_up(g)
	g.free()
	_done()

func test_a_light_purse_never_goes_under() -> void:
	for money in [0, 30, 500, 1500]:
		var st := _with_dray("brassmoor", "cinder")
		Economy.books(st, "own1").purse = money
		for h in 24 * 20:
			Economy.advance(st, T0 + 3600 * (h + 1))
			var b := Economy.books(st, "own1")
			if int(b.purse) < 0:
				assert_true(false, "%d under at hour %d with %d" % [int(b.purse), h, money])
				break
		var e := Economy.books(st, "own1")
		assert_eq(int(e.purse), money + int(e.sold) - int(e.spent) - int(e.goods) - int(e.fuel), "starting on %d" % money)
		if money == 0:
			assert_eq(int(e.trips), 0, "she can't sail on nothing")
	_done()

func test_a_ship_from_before_her_purse_paid() -> void:
	var g := _captain()
	g.buy_cargo("parts", 10)
	# as yesterday's save had it: the crates owed for, and a purse in the red
	var st: Dictionary = g._state.economy
	st.books.own1.erase("cash")
	st.books.own1.purse = -40
	Economy.pay_up_front(st)
	assert_eq(int(g.command().purse), 0, "a fresh start")
	var r := g.sell_cargo("parts", 4)
	var s := g.sell_cargo("parts", 99)
	assert_true(int(g.command().purse) < int(r.total) + int(s.total), "the bill comes out of the sale")
	assert_true(int(g.command().purse) >= 0)
	g.free()
	_done()

# --- idle mode (Tim, 16 Dec: set up ahead, takes effect once you've been away) --

func test_idle_starts_once_youve_been_away() -> void:
	var g := _svc()
	g.dev_own("TESS", "", 0.0, FLOAT)
	g.board_mine()
	assert_eq(g.idle_plan().after, 3600, "an hour, to begin with")
	var t := g.now()
	g.advance_time(3000)
	assert_true(not g.command().route, "you're only just gone")
	g.advance_time(3000)
	assert_true(not g.command().route, "you came back aboard in between")
	g.advance_time(3601)
	assert_true(g.command().route, "an hour away: he has her")
	assert_true(not g.register("own1").lines.any(func(e): return e.k == "fund"), "his register starts fresh")
	assert_true(int(g.register("own1").since) > t, "when he took her")
	g.advance_time(3 * 86400)
	assert_true(int(g.books("own1").trips) > 3, "and trades")
	assert_true(int(g.statement("own1").sales) > 0, "and his register shows how")
	assert_true(g.command().route, "looking in doesn't stop him")
	assert_true(g.take_command().ok)
	assert_true(not g.command().route, "taking command does")
	g.set_idle_after(4 * 3600)
	g.advance_time(2 * 3600)
	assert_true(not g.command().route)
	assert_true(not g.register("own1").lines.is_empty())
	g.leave_ship()
	g.advance_time(5 * 3600)
	assert_true(g.command().route, "from ashore too")
	assert_true(int(g.register("own1").since) > g.now() - 5 * 3600, "and fresh again")
	_adds_up(g)
	g.take_command()
	assert_true(g.start_route().ok, "START IDLE NOW")
	assert_eq(int(g.register("own1").since), g.now(), "fresh from now")
	_adds_up(g)
	g.free()
	_done()

func test_idle_takes_over_at_sea() -> void:
	var g := _captain()
	g.set_idle_after(3600)
	g.cast_off("kettle")
	g.advance_time(2 * 3600)
	var c := g.command()
	assert_eq([c.state, c.route], ["sea", true])
	g.advance_time(int(c.left) + 2 * 86400)
	assert_true(int(g.books("own1").trips) > 2, "on from there by himself: %s" % [g.idle_plan()])
	g.free()
	_done()

func test_idle_handover_replays_the_same() -> void:
	var out := []
	for step in [86400 * 4, 3600 * 5, 1700]:
		var st := _with_dray("brassmoor", "cinder")
		World.SHIPS.own1.merge({"orders": "hold", "idle_after": 4 * 3600, "seen": T0}, true)
		World.fleet.own1.wait = {"0": Economy.HELD}
		var t := T0
		while t < T0 + 86400 * 4:
			t = mini(t + step, T0 + 86400 * 4)
			Economy.advance(st, t)
		out.append(JSON.stringify([st, World.SHIPS.own1.route, World.voyage_at("own1", t)]))
		assert_true(int(Economy.books(st, "own1").trips) > 5)
	assert_true(out[0] == out[1] and out[1] == out[2], "in one go or in pieces")
	_done()

func test_idle_after_a_very_long_absence() -> void:
	var g := _captain()
	g.set_idle_after(3600)
	g.leave_ship()
	g.advance_time(80 * 86400)
	assert_true(g.command().route)
	assert_true(int(g.books("own1").trips) > 50, "he's been at it: %d" % int(g.books("own1").trips))
	assert_true(int(g.command().purse) >= 0)
	g.free()
	_done()

func test_he_says_what_he_sees() -> void:
	var g := _svc()
	g.dev_own("TESS", "", 0.0)
	g.board_mine()
	g.start_route()
	var p := g.idle_plan()
	assert_eq([p.on, p.state, p.pick, p.broke], [true, "port", "", true], "nothing in her purse")
	assert_eq(p.lanes.size(), World.neighbours("brassmoor").size(), "every lane")
	assert_true(int(p.looks) > 0 and int(p.looks) <= Economy.CHECK)
	assert_true(not p.more.is_empty(), "and what money would do")
	g.dev_credits(FLOAT)
	g.fund_purse(FLOAT)
	p = g.idle_plan()
	assert_eq(p.state, "loading", "he looks again as soon as she's funded")
	assert_eq(p.pick, g.command().to)
	g.free()
	_done()

func test_he_moves_on_from_a_poor_port() -> void:
	for p in ["milkglass", "lastpost", "sunstead"]:
		var st := _with_dray(p, World.neighbours(p)[0])
		Economy.advance(st, T0 + 86400 * 2)
		assert_true(World.voyage_at("own1", T0 + 86400 * 2) > 0, "he doesn't sit at %s" % p)
	_done()

func test_the_charts_prices_sell_her_hold_at_every_port() -> void:
	var g := _svc()
	g.dev_credits(World.TUG_PRICE + 3000)
	g.dev_place("brassmoor")
	g.buy_ship("TESS")
	g.fund_purse(3000)
	assert_eq(g.hold_prices(), {}, "an empty hold shows nothing")
	assert_true(g.buy_cargo("parts", 4).ok)
	var hp := g.hold_prices()
	assert_eq(hp.size(), World.PORTS.size(), "a figure for every port")
	var paid := int(g.command().cargo.parts.paid)
	for p in hp:
		if hp[p].all:
			assert_eq(int(hp[p].net), int(hp[p].sale) - paid, "%s: the sale less what she paid" % p)
	assert_true(hp.brassmoor.net < 0, "selling straight back loses the spread")
	g.free()
	_done()

## Tim (17 Dec 2026): multi-leg courses. Any port, by the shortest chain of
## lanes, passing the ports between without docking.
func test_a_course_of_several_legs() -> void:
	var g := _captain()
	var k: Dictionary = g.courses().filter(func(x): return x.to == "undertow")[0]
	assert_eq(k.path, World.shortest_path("brassmoor", "undertow"))
	assert_true(int(k.legs) >= 2, "more than one lane")
	assert_true(not g.cast_off("undertow").ok, "not on two cells of fuel")
	for i in 5:
		g.buy_supplies("fuel")
		g.buy_supplies("parts")
	var purse := int(g.command().purse)
	assert_true(g.cast_off("undertow").ok)
	var c := g.command()
	assert_eq([c.state, c.to], ["sea", "undertow"], "she's away")
	var w := World.ship_at("own1", g.now())
	assert_eq(w.via, Array(k.via), "passing the ports between")
	assert_eq(int(w.arrive) - int(w.depart), int(k.secs), "the whole chain's time")
	g.advance_time(int(c.left) / 2)
	assert_eq(g.command().state, "sea", "no stop on the way")
	g.advance_time(int(g.command().left) + 1)
	c = g.command()
	assert_eq([c.state, c.at], ["port", "undertow"], "she docks at the end")
	assert_eq(int(c.purse), purse, "her lockers covered it")
	var v := int(c.voyage)
	assert_eq(World.voyage_path("own1", v - 1), k.path, "the run behind her")
	g.buy_supplies("parts")
	g.buy_supplies("fuel")
	assert_true(g.cast_off("bellweather").ok, "one lane on")
	assert_true(not World.SHIPS["own1"].has("via"), "straight there")
	assert_eq(World.voyage_path("own1", v - 1), k.path, "and the run behind her is still written down")
	assert_eq(World.voyage_path("own1", v), ["undertow", "bellweather"])
	_adds_up(g)
	g.free()
	_done()

func test_a_course_longer_than_her_lockers() -> void:
	var g := _captain()
	for i in 3:
		g.buy_supplies("parts")
	assert_true(g.cast_off("lastpost").ok, "two legs out")
	g.advance_time(int(g.command().left) + 1)
	assert_eq(g.command().at, "lastpost")
	if g.command().at != "lastpost":
		return
	for i in 6:
		g.buy_supplies("fuel")
		g.buy_supplies("parts")
	var k: Dictionary = g.courses().filter(func(x): return x.to == "undertow")[0]
	assert_true(float(k.parts) > Economy.LOCKER, "more parts than a locker holds")
	assert_true(int(k.extra) > 0, "and says what the rest costs")
	var purse := int(g.command().purse)
	assert_true(g.cast_off("undertow").ok, "full lockers will do")
	g.advance_time(int(g.command().left) + 1)
	assert_eq(g.command().at, "undertow")
	assert_true(int(g.command().purse) < purse, "the rest came out of her purse")
	_adds_up(g)
	g.free()
	_done()

## Stops on the way: she docks there so you can trade, and her plan waits.
func test_stops_on_a_course() -> void:
	var g := _captain()
	for i in 3:
		g.buy_supplies("fuel")
		g.buy_supplies("parts")
	var path := World.shortest_path("brassmoor", "undertow")
	var stop: String = path[1]
	assert_true(g.cast_off("undertow", [stop, "lastpost"]).ok, "a port off the course is no stop")
	assert_eq(g.command().to, stop, "she sails for the stop")
	assert_eq(g.plan(), ["undertow"], "the rest is her plan")
	g.advance_time(int(g.command().left) + 1)
	assert_eq([g.command().state, g.command().at], ["port", stop], "she docks there")
	assert_true(g.buy_cargo("fuel", 2).ok, "and you can trade")
	assert_true(g.cast_off("undertow").ok)
	assert_eq(g.plan(), [], "done with it")
	for i in 3:
		if g.command().state != "port":
			g.advance_time(int(g.command().left) + 1)
	assert_eq([g.command().state, g.command().at], ["port", "undertow"])
	_adds_up(g)
	g.free()
	_done()

# --- a second ship (docs/fleet) ---

func test_a_second_ship_is_her_own_business() -> void:
	var g := _svc()
	g.dev_own("TESS", "", 0.0, FLOAT)
	g.dev_own("ROSIE", "", 0.0, 3000, "cob")
	assert_eq(g.my_ships(), ["own1", "own2"], "two ships, in the order bought")
	assert_eq(g.owned_ships().map(func(s): return s.name), ["TESS", "ROSIE"])
	assert_eq(World.SHIPS.own2.hull, "cob")
	assert_eq([int(g.books("own1").purse), int(g.books("own2").purse)], [FLOAT, 3000], "a purse each")
	g.dev_credits(World.TUG_PRICE)
	assert_true(not g.can_buy("dray").ok, "two is the most for now")
	# orders name their ship, and touch no other
	for i in 4:
		g.buy_supplies("parts", "own2")
		g.buy_supplies("fuel", "own2")
	var sail := g.cast_off("shingle", [], "own2")
	assert_true(sail.ok, "the Cob sails for a field: %s" % sail.get("why", ""))
	assert_eq(g.command("own1").state, "port", "the Dray stays put")
	assert_true(g.command("own2").state in ["loading", "sea"], "and she's off")
	var cob := int(g.books("own2").purse)
	var m := g.market("own1").filter(func(x): return int(x.buy) > 0)
	var r := {}
	for x in m:
		r = g.buy_cargo(x.good, 3, "own1")
		if r.ok:
			break
	assert_true(r.ok, "the Dray buys cargo: %s" % r.get("why", ""))
	assert_eq(int(g.books("own1").purse), FLOAT - int(r.total), "paid from the Dray's purse")
	assert_eq(int(g.books("own2").purse), cob, "not the Cob's")
	assert_true(g.command("own2").cargo.is_empty(), "nor into her hold")
	assert_true(g.command("nope").is_empty(), "an order for no ship of yours goes nowhere")
	assert_true(not g.fund_purse(10, "magpie").ok, "or for a ship that isn't yours")
	# aboard one, the other is still yours to order
	assert_true(g.board_mine("own1").ok)
	assert_eq(g.my_ship(), "own1", "aboard her, she's the one an order without a name means")
	assert_true(g.take_purse(500, "own2").ok, "from aboard the Dray, money out of the Cob")
	assert_eq(int(g.books("own2").purse), cob - 500)
	# the one you're aboard stays yours; the one you left goes to her robot
	g.set_idle_after(3600, "own2")
	for i in 6:
		g.advance_time(1800)    # aboard with the game open
	assert_true(not g.command("own1").route, "you're aboard the Dray")
	assert_true(g.command("own2").route, "the Cob's robot captain has her")
	_adds_up(g)
	g.free()
	_done()

func test_seen_books_from_one_ship_days() -> void:
	var g := _svc()
	g.dev_own("TESS", "cinder", 0.0, FLOAT)
	g.mark_seen()
	var was: Dictionary = g._state.seen_books.own1.duplicate()
	g._state.seen_books = was    # as a save from before fleets kept it
	g.advance_time(5 * 86400)
	var d := g.dispatch()
	assert_eq(int(d.ship.trips), int(g.books("own1").trips) - int(was.trips), "counted from what you'd seen")
	g.free()
	_done()

func test_from_one_of_your_ships_to_another_at_the_same_dock() -> void:
	var g := _svc()
	g.dev_own("TESS", "", 0.0, FLOAT)
	g.dev_own("ROSIE", "", 0.0, 3000, "cob")
	assert_true(g.board_mine("own1").ok)
	var cr := g.credits()
	assert_true(g.at_her_dock("own2"), "she's across the dock")
	assert_true(g.board_mine("own2").ok)
	assert_eq([g.location().kind, g.location().ship], ["ship", "own2"])
	assert_eq([g.credits(), int(g.books("own2").purse)], [cr, 3000], "a walk, no teleport")
	assert_eq(g.fleet()[0].id, "own2", "the one you're aboard comes first")
	assert_true(g.fleet()[1].here, "and the other's here too")
	g.free()
	_done()

func _fields_visited(g: GameService, id: String) -> int:
	var n := 0
	for v in World.voyage_at(id, g.now()) + 1:
		if World.is_field(World.voyage_times(id, v).to):
			n += 1
	return n

func test_standing_orders_mine_or_trade() -> void:
	var g := _svc()
	g.dev_own("ROSIE", "", 0.0, FLOAT, "cob")
	assert_eq(World.work("own1"), "mine", "a Cob mines unless told otherwise")
	assert_true(not g.set_work("mine", "nope").ok)
	assert_true(g.start_route("", "own1").ok)
	g.advance_time(4 * 86400)
	assert_true(_fields_visited(g, "own1") >= 2, "told to mine, she mines")
	assert_true(int(g.books("own1").trips) > 0)
	g.free()
	var h := _svc()
	h.dev_own("ROSIE", "", 0.0, FLOAT, "cob")
	assert_true(h.set_work("trade", "own1").ok)
	assert_eq(h.idle_plan("own1").work, "trade")
	assert_true(h.start_route("", "own1").ok)
	h.advance_time(4 * 86400)
	assert_eq(_fields_visited(h, "own1"), 0, "told to trade, she never goes mining")
	assert_true(not h.idle_plan("own1").lanes.any(func(l): return l.get("dig", false)), "nor weighs mining runs")
	var d := _svc()
	d.dev_own("TESS", "", 0.0, FLOAT)
	assert_true(not d.set_work("mine", "own1").ok, "a Dray can't be told to mine")
	assert_eq(World.work("own1"), "trade")
	h.free()
	d.free()
	_done()

## docs/fleet: a ship of yours that gets stuck where you can't see her is
## news, once, and comes first; one lying beside you isn't.
func test_a_stuck_ship_is_news_once() -> void:
	var g := _svc()
	g.dev_own("TESS", "", 0.0, FLOAT)
	g.dev_own("ROSIE", "", 0.0, 0, "cob")
	g.mark_seen()
	assert_true(g.fleet().any(func(f): return f.id == "own2" and f.stuck == "broke"), "an empty purse can't sail")
	assert_true(g.dispatch().get("ships", []).is_empty(), "but she's beside you: no news")
	g.dev_place("kettle")
	var d := g.dispatch()
	assert_true(not d.is_empty(), "away from her, it's news")
	assert_eq(String(d.ships[0].id), "own2", "the stuck ship first")
	assert_eq(String(d.ships[0].stuck), "broke")
	assert_eq(DispatchSlip.ship_words(d.ships[0]), "ROSIE: too little to sail")
	g.mark_seen()
	assert_true(g.dispatch().get("ships", []).all(func(r): return r.id != "own2"), "once")
	g.free()
	_done()

## docs/fleet: missions and the chart can ask which of yours lie at a dock.
func test_ships_in_port() -> void:
	var g := _svc()
	g.dev_own("TESS", "", 0.0, FLOAT)
	g.dev_own("ROSIE", "", 0.0, FLOAT, "cob")
	assert_eq(g.ships_in_port("brassmoor"), ["own1", "own2"])
	assert_eq(g.ships_in_port("kettle"), [])
	g.free()
	_done()
