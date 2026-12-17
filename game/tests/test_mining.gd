extends TestCase
## Mining: the miners' timetable, scoops folded into her time on the field,
## ore landed at Cinder Cut, and Hew shifts replayed from their logs
## (docs/mining/README.md).

const T0 := World.EPOCH + 86400 * 3

func _miners() -> Array:
	return World.SHIPS.keys().filter(func(id): return World.is_miner(id))

func test_miners_run_twenty_twenty_sixty() -> void:
	World.fleet = {}
	assert_true(_miners().size() >= 2, "at least two miners")
	for id in _miners():
		var sh: Dictionary = World.SHIPS[id]
		var c := float(World.cycle(sh))
		assert_true(absf(float(sh.dwell) / c - 0.2) < 0.01, "%s: loading is a fifth of her round" % id)
		assert_true(absf(2.0 * float(sh.leg) / c - 0.2) < 0.01, "%s: transit is a fifth" % id)
		assert_true(absf(float(sh.mine) / c - 0.6) < 0.01, "%s: mining is three fifths" % id)
		assert_true(World.is_field(sh.route[1]) and not World.is_field(sh.route[0]), "%s: home port, then the field" % id)

func test_voyage_at_agrees_with_voyage_times() -> void:
	World.fleet = {}
	for id in _miners():
		for k in 200:
			var t := T0 + k * 1009
			var v := World.voyage_at(id, t)
			var vt := World.voyage_times(id, v)
			assert_true(int(vt.dwell_start) <= t and t < int(vt.arrive), "%s at %d sits in voyage %d" % [id, t, v])
			var nx := World.voyage_times(id, v + 1)
			assert_eq(int(nx.dwell_start), int(vt.arrive), "%s: voyage %d ends where %d starts" % [id, v, v + 1])

func _field_voyage(id: String, t: int) -> int:
	var v := World.voyage_at(id, t)
	while not World.is_field(World.voyage_times(id, v).from):
		v += 1
	return v

func test_scoops_bring_her_home_sooner() -> void:
	World.fleet = {}
	var id: String = _miners()[0]
	var v := _field_voyage(id, T0)
	var vt := World.voyage_times(id, v)
	var t := int(vt.dwell_start) + 600
	var before := World.mining(id, v, t)
	assert_eq(String(before.phase), "mining")
	World.fleet[id] = {"av": v, "as": vt.dwell_start, "ev": {str(v): [{"t": t, "station": "mining", "seat": 1, "gain": 0.0, "scoops": 50}]}, "done": {}}
	var vt2 := World.voyage_times(id, v)
	var per := float(World.SHIPS[id].mine) / World.hold_scoops(id)
	assert_true(absf(float(int(vt.depart) - int(vt2.depart)) - 50.0 * per) <= 1.0, "50 scoops save 50 scoops' time")
	assert_eq(int(World.mining(id, v, t).left), int(before.left) - 50, "50 fewer to cut")
	assert_eq(String(World.mining(id, v, int(vt2.depart) + 5).phase), "away", "she heads home once she's full")
	assert_eq(World.voyage_at(id, int(vt2.arrive) + 5), v + 1, "and is home sooner")
	World.fleet = {}

func test_miners_land_ore_at_cinder_cut() -> void:
	World.fleet = {}
	var st := Economy.fresh(T0)
	Economy.advance(st, T0 + 86400 * 4)
	var mined := int(st.tally.ore.get("mined", 0))
	# two miners, four rounds a day, ten crates a hold: about 80 a day while
	# the warehouse is under target, less above it
	assert_true(mined > 100 and mined <= 4 * 80 + 20, "ore mined over four days: %d" % mined)

func test_a_hew_shift_replays_from_its_log() -> void:
	for kind in ["steady", "keen"]:
		var r := HewBots.play(kind, 4242, 6, 4.0)
		var s := ShiftRules.replay_hew(4242, 6, r.log)
		assert_true(s != null, "%s log replays" % kind)
		assert_eq(s.scoops(), int(r.scoops), "%s: same scoops" % kind)
		assert_true(not s.live(), "%s: the shift is over" % kind)

func test_a_forged_cut_is_refused() -> void:
	var s := Hew.create(77, 1)
	var bad := -1
	for i in Hew.N:
		if Hew.seam_at(s.b, i).size() < 2:
			bad = i
			break
	if bad >= 0:
		assert_true(ShiftRules.replay_hew(77, 1, [["s", 10], ["c", bad]]) == null, "a cut on a lone block is refused")

func test_her_hopper_caps_the_shift() -> void:
	var r := HewBots.play("keen", 9, 3, 4.0, 4)
	assert_true(int(r.scoops) <= 4, "no more than her hopper had left: %d" % int(r.scoops))

func test_every_hopper_can_be_filled() -> void:
	for seed in [1, 2, 3]:
		var s := Hew.create(seed, 10)
		for d in s._deals:
			assert_true(int(d.need) <= int(d.ref), "the hopper is within what the dealer cut")

# Tim (15 Dec 2026): the Helm on a field multiplies her mining, not her speed.
func test_the_helm_on_the_field_multiplies_her_mining() -> void:
	World.fleet = {}
	var id: String = _miners()[0]
	var v := _field_voyage(id, T0)
	var vt := World.voyage_times(id, v)
	var t := int(vt.dwell_start) + 600
	var seat: int = World.SHIPS[id].slots.find("helm")
	World.fleet[id] = {"av": v, "as": vt.dwell_start, "done": {},
		"ev": {str(v): [{"t": t, "station": "helm", "seat": seat, "gain": 0.2, "grip": true}]}}
	var mn := World.mining(id, v, t + 60)
	assert_true(absf(float(mn.mult) - (1.0 + World.MINE_HELM * 0.2)) < 0.001, "x1.6 after a 0.2 helm boost")
	var vt2 := World.voyage_times(id, v)
	assert_true(int(vt2.depart) < int(vt.depart) - 3600, "robots mine faster: home over an hour sooner")
	var sh: Dictionary = World.SHIPS[id]
	assert_eq(ShipStats.speed(sh, World.events_for(id, v), int(vt2.depart), int(vt2.depart) + 10), 1.0, "a field Helm shift is no speed")
	# the walk and the clock agree: nothing left at departure, all left at the start
	assert_eq(int(World.mining(id, v, int(vt2.depart) - 1).left) <= 1, true, "nothing left as she leaves")
	assert_eq(int(World.mining(id, v, int(vt2.dwell_start)).left), World.hold_scoops(id), "a full hold to cut at the start")
	World.fleet = {}

func test_mult_caps_at_full_helm() -> void:
	var id: String = _miners()[0]
	var ev := []
	for k in 10:
		ev.append({"t": 100 + k, "station": "helm", "seat": World.SHIPS[id].slots.find("helm"), "gain": 0.3, "grip": true})
	assert_eq(World.mine_mult(id, ev, 1000), 1.0 + World.MINE_HELM)
	assert_eq(World.mine_mult(id, [], 1000), 1.0)

# Tim (17 Dec 2026): you can set the low side even when nothing would slide.
func test_a_turn_counts_even_when_nothing_moves() -> void:
	var s := HewDemos.rock([
		"........",
		"........",
		"........",
		"........",
		"........",
		"........",
		"........",
		"00000000"])
	var tips := s.tips
	assert_true(s.turn(Hew.UP) != null, "turn to the top")
	assert_eq(s.down, Hew.UP)
	var ev = s.turn(Hew.UP)
	assert_true(ev == null, "already the low side: refused")
	var t2 = s.turn(Hew.DOWN)
	assert_true(t2 != null and (t2[0].falls as Array).size() > 0, "back down: the row slides")
	var full := HewDemos.rock(["00000000", "00000000", "00000000", "00000000", "00000000", "00000000", "00000000", "00000000"])
	assert_true(full.turn(Hew.LEFT) != null, "a full rock turns though nothing can slide")
	assert_eq(full.tips, tips - 1, "and it costs a turn")
