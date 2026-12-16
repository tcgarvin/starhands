extends TestCase
## Ships hands own, and the world's ships run as idle ships with NPC owners
## (Tim, 16 Dec 2026; docs/ownership).

const T0 := World.EPOCH + 86400 * 3

func _with_dray(a := "brassmoor", b := "kettle") -> Dictionary:
	World.fleet = {}
	var sh := World.new_dray("TESS", "hand:1", "TESTER", a, b, T0)
	World.commission({"own1": sh})
	World.fleet["own1"] = {"av": 0, "as": T0, "ev": {}, "done": {}}
	var st := Economy.fresh(T0)
	Economy.enroll(st, "own1", T0)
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
		assert_eq(int(b.purse), int(b.sold) - int(b.spent) - int(b.wages) + int(b.covered), "%s: the purse is what's left" % id)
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
	# her owner comes aboard to work her: she loads and goes
	World.fleet.own1.aboard = {"0": 1}
	World.fleet.own1.wait["0"] = t - T0
	Economy.advance(st, t + 1300)
	assert_eq(World.ship_at("own1", t + 1300).state, "transit", "she sails for her owner")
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
	assert_eq(int(c.purse), int(c.sold) - int(c.spent) - int(c.wages), "and it still adds up")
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
	assert_true(not g.buy_ship("TESS", "kettle").ok, "she costs 7,500")
	var normal := Economy.norm("kettle", "fuel")
	g.dev_credits(World.TUG_PRICE)
	g.dev_place("kettle")
	assert_true(not g.buy_ship("TESS", "kettle").ok, "she's at Brassmoor")
	g.dev_place("brassmoor")
	assert_true(not g.buy_ship("  ", "kettle").ok, "she needs a name")
	assert_true(not g.buy_ship("magpie", "kettle").ok, "and not one that's taken")
	assert_true(not g.buy_ship("TESS", "undertow").ok, "and a lane out of Brassmoor")
	var had := g.credits()
	var r := g.buy_ship("TESS", "cinder")
	assert_true(r.ok)
	assert_eq(g.credits(), had - World.TUG_PRICE)
	assert_eq(g.owned_ships().size(), 1)
	var w := World.ship_at(r.ship, g.now())
	assert_eq([w.state, w.at], ["docked", "brassmoor"], "she's at the dock")
	assert_true(not g.buy_ship("TWO", "kettle").ok, "one ship a hand")
	Economy._book.clear()
	assert_eq(Economy.norm("kettle", "fuel"), normal, "a hand's ship doesn't move normal prices")
	g.free()
	_done()

func test_a_month_away_comes_back_to_books_that_add_up() -> void:
	var g := _svc()
	g.dev_own("TESS", "cinder", 0.0)
	g.mark_seen()
	var had := g.credits()
	g.advance_time(30 * 86400)
	var d := g.dispatch()
	assert_true(int(d.ship.trips) > 40, "the dispatch counts her crossings")
	var b := g.books("own1")
	assert_eq(int(d.ship.net), int(b.purse), "and says what she made")
	assert_eq(int(b.purse), int(b.sold) - int(b.spent))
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
	g.dev_own("TESS", "cinder", 3.0)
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
	g.dev_own("TESS", "cinder", 0.0)
	g.dev_place("kettle")
	var had := g.credits()
	assert_true(g.board_mine().ok, "aboard from another port")
	assert_eq(int(g.books("own1").purse), -GameService.TELEPORT_FARE, "on her purse")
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
	g.advance_time(86400)
	assert_eq(g.credits(), had, "and no fare")
	assert_eq(g.location().kind, "port", "put ashore when she docked")
	assert_true(World.fleet.own1.get("aboard", {}).is_empty(), "her captain's on his own again")
	g.free()
	_done()

## docs/ownership: one hand buys a ship, another joins, works and leaves,
## and every credit is accounted for.
func test_two_hands_one_ship() -> void:
	var g := _svc()
	g.dev_own("TESS", "cinder", 0.0)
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
	assert_eq(int(b.purse), int(b.sold) - int(b.spent) - pay, "and nowhere else")
	g.free()
	_done()
