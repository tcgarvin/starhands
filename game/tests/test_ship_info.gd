extends TestCase
## SHIP's papers (ShipInfo): every ship has an owner and a real model with
## its own art, so a new ship in World.SHIPS can't leave the SHIP counter
## blank; and every bonus it shows changes pay.

func test_every_ship_has_papers_and_a_drawn_model() -> void:
	for id in World.SHIPS:
		var sh: Dictionary = World.SHIPS[id]
		assert_true(ShipInfo.OWNERS.has(sh.owner), "%s: owner %s has papers" % [id, sh.owner])
		assert_true(ShipInfo.MODELS.has(sh.hull), "%s: model %s known" % [id, sh.hull])
		var m := ShipInfo.model(id)
		for n in ["top", "plan", "nav", "far"]:
			assert_true(ResourceLoader.exists("res://art/ships/%s/%s.png" % [m.art, n]), "%s: %s art drawn" % [m.art, n])
		for r in m.corridor + ["helm"]:
			if r == "workshop":
				continue   # the original aboard painting (RoomView "workshop")
			assert_true(ResourceLoader.exists("res://art/ships/%s/deck_%s.png" % [m.decks, r]), "%s: %s painting" % [m.decks, r])

func test_bonuses_are_real() -> void:
	var b := ShipInfo.bonuses("dart")   # pays 21, a Courser
	assert_true(not b[0].bad and b[0].text.contains("21 CR"), "a well-paying ship says so first")
	assert_eq(ShipInfo.pay_rate("dart", "electrical"), 21.0, "owner's pay everywhere")
	assert_true(absf(ShipInfo.pay_rate("dart", "helm") - 21 * 1.2) < 0.001, "the Courser's helm bonus on top")
	assert_true(absf(ShipInfo.pay_rate("bucket", "cargo") - 16 * 1.2) < 0.001, "the Dray's cargo bonus")
	assert_eq(ShipInfo.bonuses("bucket").size(), 2, "what she pays, then the model's bonus")

func test_timetable_runs_forward() -> void:
	var tt := ShipInfo.timetable("molly", 5, 6)
	assert_eq(tt.size(), 6)
	for i in range(1, tt.size()):
		assert_true(tt[i].t > tt[i - 1].t, "stops in order")

func test_every_ship_has_every_duty_station() -> void:
	# Tim, 14 Dec: every station on every ship by default; hulls that lack one
	# are rare exceptions, to be listed here when they come. Mining is the
	# specialised one: only miners have its seats (docs/mining/README.md).
	for id in World.SHIPS:
		for st in World.STATIONS:
			if World.STATIONS[st].get("field_only", false):
				assert_eq(st in World.SHIPS[id].slots, World.is_miner(id), "%s: mining seats only on miners" % id)
				continue
			if World.STATIONS[st].get("everyone", false):
				assert_true(World.has_work(id, st) and not st in World.SHIPS[id].slots, "%s: anyone aboard loads, nobody has a seat for it" % id)
				continue
			assert_true(st in World.SHIPS[id].slots, "%s has a %s seat" % [id, st])
		assert_true(World.SHIPS[id].slots.size() >= 4, "%s carries a crew of four" % id)

## Tim, 15 Dec 2026: "world ships pay 20 plus or minus 6".
func test_world_ships_pay_14_to_26() -> void:
	var sum := 0.0
	for id in World.SHIPS:
		for st in World.STATIONS:
			if World.has_work(id, st):
				var p := ShipInfo.pay_rate(id, st)
				assert_true(p >= 14.0 and roundi(p) <= 26, "%s %s pays %.1f" % [id, st, p])
		sum += float(World.SHIPS[id].pay)
	assert_true(absf(sum / World.SHIPS.size() - 19.0) < 1.5, "about 20 between them")
	assert_true(GameService.RESTOW_PAY < 14, "restowing pays less than any ship")
