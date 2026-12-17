extends TestCase
## Missions from a port's board: courier packets (Tim, 17 Dec 2026;
## docs/missions/README.md).

const T0 := World.EPOCH + 86400 * 3
const FLOAT := 20000

func _with_dray() -> Dictionary:
	World.fleet = {}
	World.commission({"own1": World.new_dray("TESS", "hand:1", "TESTER", "brassmoor", "kettle", T0)})
	World.SHIPS.own1.orders = "hold"
	World.fleet["own1"] = {"av": 0, "as": T0, "ev": {}, "done": {}}
	var st := Economy.fresh(T0)
	Economy.enroll(st, "own1", T0)
	Economy.books(st, "own1").purse = FLOAT
	Economy.aboard(st, "own1").fuel = 5000
	Economy.aboard(st, "own1").parts = 5000
	return st

func _done() -> void:
	World.fleet = {}
	World.commission({})

## Take a mission at Brassmoor and sail straight there; returns the mission.
func _run(st: Dictionary, cargo := false) -> Dictionary:
	var t := T0 + 600
	Economy.advance(st, t)
	var m: Dictionary = Missions.board(st, "brassmoor", t)[0]
	if cargo:
		Economy.buy_cargo(st, "own1", "brassmoor", "parts", 2, t)
	assert_true(Missions.take(st, "own1", m.id, "brassmoor", t).ok)
	Economy.cast_off(st, "own1", 0, m.to, t)
	return m

func test_every_player_sees_the_same_board() -> void:
	var a := Economy.fresh(T0)
	var b := Economy.fresh(T0)
	for p in World.PORTS:
		var x := Missions.board(a, p, T0 + 5000)
		assert_eq(x.map(func(m): return m.id), Missions.board(b, p, T0 + 5000).map(func(m): return m.id), p)
		assert_true(x.size() >= 4 and x.size() <= 6, "%s: about a day's postings (%d)" % [p, x.size()])
		for m in x:
			assert_true(m.to != p and World.PORTS.has(m.to), "a port somewhere else")
			assert_true(int(m.legs) >= 1 and int(m.legs) <= 3)
			assert_true(int(m.fee) >= 15 and int(m.allow) > int(m.secs), "time to make it with robots alone")
			assert_eq(Missions.posted(p, int(m.id.get_slice("-", 2))).id, m.id)

func test_one_packet_at_a_time_and_its_gone_from_the_board() -> void:
	var st := _with_dray()
	var t := T0 + 600
	var ms := Missions.board(st, "brassmoor", t)
	assert_true(Missions.take(st, "own1", ms[0].id, "brassmoor", t).ok)
	assert_true(not Missions.board(st, "brassmoor", t).any(func(m): return m.id == ms[0].id), "taken off the board")
	assert_true(not Missions.take(st, "own1", ms[1].id, "brassmoor", t).ok, "one at a time")
	assert_true(not Missions.take(st, "own2", ms[0].id, "brassmoor", t).ok, "nobody else can take it")
	_done()

func test_sailing_light_pays_her_fuel_and_parts_and_the_fee() -> void:
	var st := _with_dray()
	var m := _run(st)
	Economy.advance(st, T0 + int(m.allow))
	var done: Array = Missions.state(st).done
	assert_eq(done.size(), 1, "delivered")
	assert_true(not done[0].late)
	var paid := int(done[0].pay)
	assert_true(paid > int(m.fee) + 100, "fee plus her fuel and parts (%d)" % paid)
	assert_eq(int(Economy.register(st, "own1").pl.mission), paid, "in her register")
	var s := Economy.statement(st, "own1", T0 + int(m.allow))
	assert_eq(int(s.other), paid, "other income")
	# what she earned on it: the fee, give or take the prices moving
	var used := Economy.needs("own1", "brassmoor", m.to)
	var spent := int(used.fuel) / 1000.0 * Economy.mid(st, "brassmoor", "fuel") + int(used.parts) / 1000.0 * Economy.mid(st, m.to, "parts")
	assert_true(absf(paid - spent - int(m.fee)) < int(m.fee), "earns about the fee (paid %d, used %d)" % [paid, spent])
	assert_true(Missions.held(st, "own1").is_empty())
	_done()

func test_a_trader_carrying_a_packet_gets_the_fee_alone() -> void:
	var st := _with_dray()
	var m := _run(st, true)
	Economy.advance(st, T0 + int(m.allow))
	assert_eq(int(Missions.state(st).done[0].pay), int(m.fee))
	_done()

func test_a_late_packet_pays_nothing() -> void:
	var st := _with_dray()
	var t := T0 + 600
	var m: Dictionary = Missions.board(st, "brassmoor", t)[0]
	Missions.take(st, "own1", m.id, "brassmoor", t)
	Economy.advance(st, t + int(m.allow) + 60)
	Missions.tidy(st, t + int(m.allow) + 60)
	var done: Array = Missions.state(st).done
	assert_eq(done.size(), 1)
	assert_true(done[0].late and int(done[0].pay) == 0, "lapsed")
	assert_eq(int(Economy.register(st, "own1").pl.get("mission", 0)), 0)
	_done()
