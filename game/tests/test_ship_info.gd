extends TestCase
## SHIP's papers (ShipInfo): every ship has an owner, a flag and a hull
## class with stores and perks, so a new ship in World.SHIPS can't leave the
## SHIP counter blank.

func test_every_ship_has_papers() -> void:
	for id in World.SHIPS:
		var sh: Dictionary = World.SHIPS[id]
		assert_true(ShipInfo.OWNERS.has(sh.owner), "%s: owner %s has papers" % [id, sh.owner])
		assert_true(ShipInfo.FLAGS.has(ShipInfo.owner(id).flag), "%s: flag known" % id)
		assert_true(ShipInfo.HULLS.has(sh.hull), "%s: hull class %s known" % [id, sh.hull])
		assert_true(ShipInfo.HULLS[sh.hull].family in ["Foundry", "Prospector", "Merchant", "Packet", "Grandliner", "Yardbuilt"], "%s: one of the six families" % id)

func test_stores_stay_within_the_hold_and_fuel_burns_in_flight() -> void:
	for id in World.SHIPS:
		for k in ShipInfo.hull(id).stores:
			assert_true(ShipInfo.STORES.has(k), "%s: store %s described" % [id, k])
		for s in ShipInfo.supplies(id, 3, 0.5):
			assert_true(s.have >= 0 and s.have <= s.cap, "%s %s: %d of %d" % [id, s.key, s.have, s.cap])
		var fuel0: int = ShipInfo.supplies(id, 3, 0.0)[0].have
		var fuel1: int = ShipInfo.supplies(id, 3, 1.0)[0].have
		assert_true(fuel1 < fuel0, "%s: fuel runs down over the leg" % id)
		assert_eq(ShipInfo.supplies(id, 3, 0.4), ShipInfo.supplies(id, 3, 0.4), "deterministic, so clients agree")

func test_pay_rate_is_the_live_bonus() -> void:
	var b := ShipInfo.bonuses("dart")   # rate 1.3
	assert_true(b[0].live and not b[0].bad, "a well-paying ship says so first")
	var plain := ShipInfo.bonuses("molly")   # rate 1.0
	for p in plain:
		assert_true(not p.live, "no pay line at x1")

func test_timetable_runs_forward() -> void:
	var tt := ShipInfo.timetable("molly", 5, 6)
	assert_eq(tt.size(), 6)
	for i in range(1, tt.size()):
		assert_true(tt[i].t > tt[i - 1].t, "stops in order")

func test_every_ship_has_every_duty_station() -> void:
	# Tim, 14 Dec: every station on every ship by default; hulls that lack one
	# are rare exceptions, to be listed here when they come
	for id in World.SHIPS:
		for st in World.STATIONS:
			assert_true(st in World.SHIPS[id].slots, "%s has a %s seat" % [id, st])
