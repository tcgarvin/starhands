extends TestCase
## The motion layer: frames over time, state gating, shared clocks,
## now-and-then passes, and every sidecar in art/motion loading cleanly.

func _m(props: Array) -> Motion:
	var m := Motion.new()
	m.load_data({"props": props})
	return m

func test_loop_steps_through_frames() -> void:
	var m := _m([{"id": "a", "clock": "x", "frames": 4, "ms": 100, "at": [0, 0], "size": [1, 1]}])
	var p: Dictionary = m.props[0]
	assert_eq(m.frame_at(p, 0.05), 0)
	assert_eq(m.frame_at(p, 0.15), 1)
	assert_eq(m.frame_at(p, 0.45), 0, "wraps")

func test_pingpong_and_holds() -> void:
	var m := _m([{"id": "a", "clock": "x", "frames": 3, "ms": [100, 100, 300], "play": "pingpong", "at": [0, 0], "size": [1, 1]}])
	var p: Dictionary = m.props[0]
	assert_eq(m.frame_at(p, 0.35), 2, "held on the long frame")
	assert_eq(m.frame_at(p, 0.55), 1, "comes back")
	assert_eq(m.frame_at(p, 0.65), 0, "and round again")

func test_when_follows_state_and_world() -> void:
	var m := _m([{"id": "lamp", "frames": 2, "when": {"alert": true}, "at": [0, 0], "size": [1, 1]},
		{"id": "fan", "frames": 2, "when": {"powered": true}, "at": [0, 0], "size": [1, 1]}])
	assert_eq(m.frame_at(m.props[0], 1.0), -1, "no alert, no lamp")
	Motion.world["alert"] = true
	assert_true(m.frame_at(m.props[0], 1.0) >= 0, "the world's alert lights it")
	Motion.world.erase("alert")
	assert_eq(m.frame_at(m.props[1], 1.0), -1, "unpowered")
	m.state["powered"] = true
	assert_true(m.frame_at(m.props[1], 1.0) >= 0)

func test_shared_clock_keeps_step() -> void:
	var m := _m([{"id": "a", "clock": "alert", "frames": 4, "ms": 100, "at": [0, 0], "size": [1, 1]},
		{"id": "b", "clock": "alert", "frames": 4, "ms": 100, "at": [0, 0], "size": [1, 1]}])
	for t in [0.0, 0.13, 7.77, 123.4]:
		assert_eq(m.frame_at(m.props[0], t), m.frame_at(m.props[1], t))

func test_now_and_then_mostly_rests() -> void:
	var m := _m([{"id": "flicker", "frames": 3, "ms": 100, "play": "now_and_then", "every": [5, 10], "rest": 0, "at": [0, 0], "size": [1, 1]}])
	var moving := 0
	var n := 2000
	for i in n:
		if m.frame_at(m.props[0], i * 0.05) != 0:
			moving += 1
	# one 0.3 s pass per 10 s slot: about 2% of the time off its rest frame
	assert_true(moving > 0 and moving < n / 10, "moves now and then (%d of %d)" % [moving, n])

func test_every_sidecar_loads() -> void:
	var d := DirAccess.open("res://art/motion")
	assert_true(d != null, "art/motion exists")
	var names := []
	for f in d.get_files():
		if f.ends_with(".json"):
			names.append(f.get_basename())
	for sub in d.get_directories():
		for f in DirAccess.get_files_at("res://art/motion/" + sub):
			if f.ends_with(".json"):
				names.append(sub + "/" + f.get_basename())
	assert_true(names.has("workshop"), "the fan is on the motion layer")
	for n in names:
		var m := Motion.for_painting(n)
		assert_true(m != null and m.texture != null, "%s loads with its texture" % n)
		for p in m.props:
			for k in ["id", "at", "size", "frames"]:
				assert_true(p.has(k), "%s: a prop has %s" % [n, k])
			var src: Array = p.get("src", [0, 0])
			assert_true(src[0] + int(p.frames) * int(p.size[0]) <= m.texture.get_width(), "%s/%s: frames inside the texture" % [n, p.id])

func test_workshop_fan_turns_only_with_power() -> void:
	var r := RoomView.new()
	r.size = Vector2(180, 200)
	r.setup("workshop", Vector2i(131, 91), {})
	assert_true(r.motion != null, "the workshop has motion")
	r.power = 0.0
	assert_eq(r.motion.frame_at(r.motion.props[0], 1.0), -1, "dark: the fan is still")
	r.power = 1.0
	assert_true(r.motion.frame_at(r.motion.props[0], 1.0) >= 0, "lit: it turns")
	r.free()

func test_venue_paintings_find_their_motion_by_path() -> void:
	assert_eq(RoomView.painting_key("res://art/rooms/brassmoor_noodles.png"), "brassmoor_noodles")
	assert_eq(RoomView.painting_key("res://art/ships/foundry_tug/deck_helm.png"), "foundry_tug/deck_helm")

func test_path_glides_holds_and_pays_out() -> void:
	var m := _m([{"id": "hook", "clock": "crane", "frames": 1, "at": [10, 10], "size": [4, 30],
		"path": [{"to": [0, 0], "hold": 1000, "len": 5}, {"to": [20, 0], "ms": 2000, "len": 5},
			{"to": [20, 0], "ms": 1000, "len": 25, "hold": 1000}, {"to": [0, 0], "ms": 2000, "len": 5}]}])
	var p: Dictionary = m.props[0]
	assert_eq(m.path_at(p, 0.5), [0, 0, 5], "holds at the start")
	assert_eq(m.path_at(p, 2.0)[0], 10, "halfway along at the middle of the move")
	assert_eq(m.path_at(p, 3.0), [20, 0, 5], "arrives")
	assert_eq(m.path_at(p, 4.5), [20, 0, 25], "cable paid out, holding")
	assert_eq(m.path_at(p, 7.0 + 0.5), [0, 0, 5], "loops")
