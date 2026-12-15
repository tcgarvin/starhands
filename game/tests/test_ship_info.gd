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
	var b := ShipInfo.bonuses("dart")   # rate 1.3, a Courser
	assert_true(not b[0].bad and b[0].text.contains("1.30"), "a well-paying ship says so first")
	assert_eq(ShipInfo.pay_rate("dart", "electrical"), 1.3, "owner's rate everywhere")
	assert_true(absf(ShipInfo.pay_rate("dart", "helm") - 1.3 * 1.2) < 0.001, "the Courser's helm bonus on top")
	assert_true(absf(ShipInfo.pay_rate("bucket", "cargo") - 1.2) < 0.001, "the Dray's cargo bonus")
	assert_eq(ShipInfo.bonuses("bucket").size(), 1, "no pay line at x1, just the model's bonus")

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
			assert_true(st in World.SHIPS[id].slots, "%s has a %s seat" % [id, st])
