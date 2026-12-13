extends TestCase
## Crew v4. Exercise both legacy formats and the contact points of each build.

func _on_palette(img: Image) -> bool:
	var ok := {}
	for c in Pal.ALL:
		ok[c.to_html(false)] = true
	for y in img.get_height():
		for x in img.get_width():
			var p := img.get_pixel(x, y)
			if p.a == 0.0:
				continue
			if p.a < 1.0 or not ok.has(p.to_html(false)):
				return false
	return true

func test_every_option_and_frame_composes_on_palette() -> void:
	var d := Crew.data()
	for st in d.style_order:
		for hs in d.hair_order:
			var look := Crew.default_look()
			look.outfit = st
			look.style = hs
			var img := Crew.image(look, "idle")
			assert_eq(img.get_size(), Vector2i(Crew.W, Crew.H))
			assert_true(_on_palette(img), "%s/%s on palette" % [st, hs])
	for f in Crew.FRAMES:
		for hat in d.hat_order:
			for beard in d.beard_order:
				var look := Crew.default_look()
				look.hat = hat
				look.beard = beard
				assert_true(_on_palette(Crew.image(look, f, true)), "%s %s %s" % [f, hat, beard])

func test_contacts_in_every_build_and_pose() -> void:
	assert_eq(Crew.ANCHOR, Vector2i(16, 39))
	var silhouettes := {}
	for build in Crew.data().body_order:
		var look := Crew.default_look()
		look.body = build
		var mask := PackedByteArray()
		for frame in Crew.FRAMES:
			var grid := Crew.grid(look, frame)
			var planted := 0
			for x in Crew.W:
				var sole = grid[Crew.ANCHOR.y - 1][x]
				if sole != null:
					assert_eq(sole[0], "boots")
					planted += 1
				assert_true(grid[Crew.ANCHOR.y][x] == null)
			var passing: bool = frame in ["walk1", "walk3"]
			assert_true(planted >= 4 and planted <= 6 if passing else planted >= 8,
				"%s/%s planted tread" % [build, frame])
			if frame in ["reach", "press"]:
				var tip := 24 if frame == "reach" else 27
				assert_eq(grid[23][tip][0], "skin")
				assert_eq(int(grid[23][tip][1]), 3)
			if frame == "idle":
				for row in grid:
					for cell in row:
						mask.append(int(cell != null))
		silhouettes[mask.hex_encode()] = true
	assert_eq(silhouettes.size(), 4)

func test_blink_and_dim() -> void:
	var look := Crew.default_look()
	for frame in Crew.FRAMES:
		var open := Crew.grid(look, frame)
		var shut := Crew.grid(look, frame, true)
		var eyes := 0
		for y in Crew.H:
			for x in Crew.W:
				if open[y][x] != null and open[y][x][0] == "eye":
					eyes += 1
					assert_eq(shut[y][x][0], "skin")
		assert_eq(eyes, 6)
	var dim := Crew.image(look, "idle", false, true)
	assert_true(_on_palette(dim))
	assert_eq(dim.get_pixel(15, 13).to_html(), Pal.BONE.to_html())
	assert_eq(dim.get_pixel(16, 12).to_html(), Pal.named(Pal.darker("SIENNA")).to_html())

func test_old_looks_are_mapped() -> void:
	var l := Crew.normalize({"skin": 2, "hair": 1, "style": 1, "outfit": 3})
	assert_eq(l.body, "standard")
	assert_eq(l.style, "swept")
	assert_eq(l.hat, "goggles")
	assert_true(Crew.data().styles.has(l.outfit))
	assert_eq(Crew.image({"skin": 0, "hair": 4, "style": 3, "outfit": 0}).get_width(), Crew.W)

func test_v3_looks_keep_their_options() -> void:
	var old := {"skin": 4, "hair": 7, "style": "curls", "outfit": "jumpsuit",
		"colour": 7, "trousers": 3, "hat": "headset", "beard": "moustache"}
	var current := Crew.normalize(old)
	for key in old:
		assert_eq(current[key], old[key])
	assert_eq(current.body, "standard")
	assert_eq(Crew.grid(old), Crew.grid(current))
	assert_eq(Crew.normalize({"body": "unknown"}).body, "standard")

func test_random_looks_are_valid() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var builds := {}
	for i in 40:
		var l := Crew.normalize(Crew.random_look(rng))
		builds[l.body] = true
		assert_true(Crew.data().bodies.has(l.body))
		assert_true(Crew.data().hair.has(l.style))
		assert_true(Crew.data().hats.has(l.hat))
	assert_eq(builds.size(), 4)

func test_robot_looks_by_seat() -> void:
	var count: int = Crew.data().robot.variants.size()
	assert_true(count >= 6)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in count:
		var look := Crew.robot_look(i)
		assert_eq(look, {"kind": "robot", "variant": i})
		assert_eq(Crew.normalize(JSON.parse_string(JSON.stringify(look))), look)
		var random := Crew.random_robot(rng)
		assert_eq(random, Crew.robot_look(random.variant))
		assert_eq(Crew.robot_look(i), look)
		assert_eq(Crew.robot_look(i + count), look)
	assert_eq(Crew.normalize({"kind": "robot"}), Crew.robot_look(0))

func test_robot_frames_and_contacts() -> void:
	var silhouettes := {}
	for i in Crew.data().robot.variants.size():
		var look := Crew.robot_look(i)
		var poses := {}
		for frame in Crew.FRAMES:
			var label := "robot %d/%s" % [i, frame]
			var grid := Crew.grid(look, frame)
			var planted := 0
			for x in Crew.W:
				var sole = grid[Crew.ANCHOR.y - 1][x]
				if sole != null:
					assert_eq(sole[0], "boots", label)
					planted += 1
				assert_true(grid[Crew.ANCHOR.y][x] == null, label)
			assert_eq(planted, 5 if frame in ["walk1", "walk3"] else 10, label)
			if frame in ["reach", "press"]:
				var tip := 24 if frame == "reach" else 27
				assert_eq(grid[23][tip][0], "metal", label)
				assert_eq(int(grid[23][tip][1]), 3, label)
				for x in range(tip + 1, Crew.W):
					assert_true(grid[23][x] == null, label)
			if frame == "idle":
				var mask := PackedByteArray()
				for row in grid:
					for cell in row:
						mask.append(int(cell != null))
				silhouettes[mask.hex_encode()] = true
			for blink in [false, true]:
				var img := Crew.image(look, frame, blink)
				assert_eq(img.get_size(), Vector2i(32, 40))
				assert_true(_on_palette(img), label)
				assert_true(_on_palette(Crew.image(look, frame, blink, true)), label)
				poses[img.get_data().hex_encode()] = true
		assert_eq(poses.size(), Crew.FRAMES.size() * 2, "distinct robot poses and flickers")
	assert_true(silhouettes.size() >= 4)

func test_robot_lamps_stay_lit_in_dim_rooms() -> void:
	for i in Crew.data().robot.variants.size():
		var look := Crew.robot_look(i)
		var grid := Crew.grid(look)
		var lit := Crew.image(look)
		var dim := Crew.image(look, "idle", false, true)
		var blink := Crew.image(look, "idle", true)
		var lamps := 0
		for y in Crew.H:
			for x in Crew.W:
				if grid[y][x] == null:
					continue
				var pixel := lit.get_pixel(x, y)
				if grid[y][x][0] == "eye":
					lamps += 1
					assert_eq(dim.get_pixel(x, y), pixel)
					assert_true(blink.get_pixel(x, y) != pixel)
				else:
					assert_eq(dim.get_pixel(x, y), Pal.named(Pal.darker(Pal.name_of(pixel))))
		assert_true(lamps > 0)
