extends TestCase
## Locations and venues: the WORK pick, goals, the dispatch, venue
## persistence, dark slots, the owned-ships mock and prices.

func _svc(path := "") -> GameService:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = path != ""
	if path != "":
		g.save_path = path
	g.reset()
	g.sign_on("TESTER", Crew.default_look())
	return g

## Advance until cond(g) holds (a minute at a time, up to a few hours).
func _until(g: GameService, cond: Callable) -> bool:
	for i in 600:
		if cond.call(g):
			return true
		g.advance_time(60)
	return false

func test_work_pick_prefers_dockside() -> void:
	var g := _svc()
	var found := _until(g, func(s): return not s.station_offers("electrical").dockside.filter(func(d): return d.left >= 60).is_empty())
	assert_true(found, "a ship docks within hours")
	var p := g.best_work()
	assert_eq(p.kind, "dockside", "dockside first")
	assert_eq(p.station, "electrical")
	assert_true(g.work_still_good(p), "the pick is good right away")
	g.free()

func test_work_pick_joins_underway_when_dock_is_empty() -> void:
	var g := _svc()
	var found := _until(g, func(s):
		var o: Dictionary = s.station_offers("electrical")
		return o.dockside.filter(func(d): return d.left >= 60).is_empty() and not o.underway.filter(func(u): return u.ok).is_empty())
	assert_true(found, "an empty dock with a ship underway turns up")
	var p := g.best_work()
	assert_eq(p.kind, "join", "join a ship underway when nobody's docked")
	assert_true(p.has("to") and p.has("wage") and p.has("grade"), "terms to show before joining")
	g.free()

func test_work_pick_none_names_next_arrival() -> void:
	var g := _svc()
	# take every open underway berth out of reach: grade far too low is not
	# possible, so look for a moment with nothing at all
	var found := _until(g, func(s):
		var o: Dictionary = s.station_offers("electrical")
		return o.dockside.filter(func(d): return d.left >= 60).is_empty() and o.underway.filter(func(u): return u.ok).is_empty())
	if found:
		var p := g.best_work()
		assert_eq(p.kind, "none")
		assert_true(p.due_ship != "" and int(p.due_in) > 0, "says which ship is due")
	g.free()

func test_work_pick_stays_stable() -> void:
	var g := _svc()
	var found := _until(g, func(s): return s.station_offers("electrical").dockside.filter(func(d): return d.left >= 120).size() >= 2)
	if not found:
		g.free()
		return
	var docks: Array = g.station_offers("electrical").dockside.filter(func(d): return d.left >= 120)
	docks.sort_custom(func(a, b): return a.left < b.left)
	# the worse of the two, held as the current pick, is kept while good
	var prev := {"kind": "dockside", "ship": docks[0].ship, "voyage": int(docks[0].voyage), "station": "electrical",
		"pay": docks[0].pay, "left": docks[0].left}
	var p := g.pick_work(prev)
	assert_eq(p.ship, docks[0].ship, "kept the existing pick")
	assert_true(g.best_work().ship != docks[0].ship, "though a fresh pick would differ")
	# once it sails, the pick moves on
	g.advance_time(int(docks[0].left) + 5)
	assert_true(not g.work_still_good(prev), "a sailed ship is no longer good")
	assert_true(g.pick_work(prev).get("ship", "") != docks[0].ship, "re-picked")
	g.free()

func test_goals_pin_and_progress() -> void:
	var g := _svc()
	assert_eq(g.pinned_goal_id(), "tug", "tug pinned by default")
	assert_true(not g.pin_goal("nonsense").ok, "unknown goals refused")
	assert_true(g.pin_goal("shifts5").ok)
	assert_eq(g.pinned_goal().id, "shifts5")
	assert_eq(g.goal("shifts5").progress, 0.0)
	g._state.shifts_worked = 2
	assert_eq(g.goal("shifts5").progress, 0.4)
	assert_true(abs(g.goal("tug").progress - 120.0 / World.TUG_PRICE) < 0.001, "tug progress is savings")
	# done sticks, and the pin is not swapped
	g._add_ledger("Windfall", World.TUG_PRICE)
	g._commit()
	assert_true(g.goal("tug").done, "tug done")
	g._add_ledger("Spent", -World.TUG_PRICE)
	g._commit()
	assert_true(g.goal("tug").done, "done stays done")
	assert_eq(g.pinned_goal_id(), "shifts5", "never swapped automatically")
	g.free()

func test_visiting_kettle_completes_its_goal() -> void:
	var g := _svc()
	assert_true(not g.goal("kettle").done)
	g.dev_place("kettle")
	assert_true(g.goal("kettle").done)
	g.free()

func test_dispatch_reports_arrival_until_seen() -> void:
	var g := _svc()
	assert_true(g.dispatch().is_empty(), "nothing new right after signing on")
	var ok := _until(g, func(s):
		for p in s.postings("brassmoor"):
			if p.kind == "berth" and s.sign_berth(p.ship, int(p.voyage)).ok:
				return true
		return false)
	assert_true(ok, "signed a berth")
	var loc := g.location()
	var vt := World.voyage_times(loc.ship, int(loc.voyage))
	g.advance_time(vt.arrive - g.now() + 10)
	assert_eq(g.venue(), "ships", "arriving lands you at the docks")
	var d := g.dispatch()
	assert_eq(d.headline, "ARRIVED · " + World.port_name(vt.to).to_upper())
	assert_eq(d.items[0][0], World.SHIPS[loc.ship].name, "the wage is credited to the ship")
	assert_true(int(d.items[0][1]) > 0)
	g.mark_seen()
	assert_true(g.dispatch().is_empty(), "gone once seen")
	g.free()

func test_venue_persists_across_reloads() -> void:
	var path := "user://test_venue_save.json"
	var g := _svc(path)
	assert_eq(g.venue(), "ships", "first sign-on lands at Ships")
	g.set_venue("social")
	g.free()
	var h: GameService = load("res://autoload/game_service.gd").new()
	h.save_path = path
	h.load_or_new()
	assert_eq(h.venue(), "social", "reopening returns to the last venue")
	h.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func test_dark_slots() -> void:
	# every real port has all three venues now (Kettle's market opened as the
	# Co-op Counter); a made-up outpost with no market
	Places._data["outpost"] = {"name": "Outpost", "venues": {"social": {"name": "Bar"}, "ships": {"name": "Dock"},
		"trade": {"name": "Market", "dark": true, "note": "No market at the outpost"}}}
	assert_true(Places.is_dark("outpost", "trade"), "no market at the outpost")
	assert_eq(Places.dark_note("outpost", "trade"), "No market at the outpost")
	assert_eq(Places.resolve("outpost", "trade"), "ships", "a dark venue opens Ships instead")
	for port in World.PORTS:
		for s in Places.SLOTS:
			assert_true(not Places.is_dark(port, s), "%s has all three" % port)
	assert_eq(Places.venue_name("brassmoor", "social"), "Noodle Bar")
	assert_eq(Places.venue_name("brassmoor", "trade"), "Freight Exchange")
	var band := ButtonBand.new()
	band.setup("outpost", "ships")
	var got := []
	band.picked.connect(func(s): got.append(s))
	band.tap("trade")
	assert_true(got.is_empty(), "a dark slot goes nowhere")
	assert_eq(band.note, "No market at the outpost", "it says why")
	band.tap("social")
	assert_eq(got, ["social"])
	band.free()
	Places._data.erase("outpost")

func test_every_venue_has_a_painting_and_spots() -> void:
	for port in World.PORTS:
		for s in Places.SLOTS:
			if Places.is_dark(port, s):
				continue
			var a := Places.art(port, s)
			assert_true(a.tex != null, "%s %s has a painting" % [port, s])
			assert_true(not a.feet.is_empty(), "%s %s has somewhere to stand" % [port, s])
	assert_true(Places.has_art("brassmoor", "ships"), "the real Docks painting is in")

func test_owned_ships_mock() -> void:
	var g := _svc()
	assert_eq(g.owned_ships(), [], "real players own nothing yet")
	g.mock_owner = 1
	assert_eq(g.owned_ships().size(), 1)
	g.mock_owner = 4
	var f := g.owned_ships()
	assert_eq(f.size(), 4)
	assert_eq(f.filter(func(s): return s.docked).size(), 2, "two docked")
	g.free()

func test_exchange_quotes_come_from_stock() -> void:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	var k := g.quotes("kettle")
	var b := g.quotes("brassmoor")
	var i := Economy.goods().find("fuel")
	assert_true(int(k[i].buy) < int(b[i].buy), "fuel is cheaper where it's made")
	var ex := g.exchange("kettle")
	assert_eq(ex.export.good, "fuel", "Kettle exports fuel")
	assert_true(not ex.short.is_empty(), "a shortage to show")
	g.free()

func test_crowd_is_shared_and_split_by_venue() -> void:
	var t := World.EPOCH + 77777
	assert_eq(JSON.stringify(World.crowd("brassmoor", t)), JSON.stringify(World.crowd("brassmoor", t)))
	var venues := {}
	for p in World.crowd("brassmoor", t):
		venues[p.venue] = true
	assert_true(venues.has("social") and venues.has("trade"), "loafers and traders")
