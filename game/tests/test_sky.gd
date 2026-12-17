extends TestCase
## The sky as one texture over the map (SkyField, Tim 16 Dec 2026): a pure
## function of where she is, quiet (no more than two pieces in view, usually
## one or none), and a tint that drifts slowly rather than jumping.

func test_same_place_same_sky() -> void:
	var p := Vector2(3.3, -1.7)
	assert_eq(SkyField.view(p, Vector2.RIGHT), SkyField.view(p, Vector2.RIGHT), "a pure function of the place")
	assert_eq(SkyField.tint(p), SkyField.tint(p), "the tint too")

func test_never_more_than_two() -> void:
	var counts := [0, 0, 0]
	for i in 60:
		for j in 30:
			var n := SkyField.view(Vector2(-30 + i, -15 + j), Vector2.RIGHT).size()
			assert_true(n <= 2, "at most two pieces in view")
			counts[n] += 1
	var total := 60 * 30
	assert_true(counts[0] > total / 5, "often nothing but stars (%d of %d)" % [counts[0], total])
	assert_true(counts[1] > counts[2] * 3, "two at once is rare (%s)" % [counts])

func test_pieces_have_art() -> void:
	for k in SkyField.PIECES:
		if k == "rocks":
			for r in SkyField.ROCKS:
				assert_true(ResourceLoader.exists("res://art/space/field/%s.png" % r), r)
		else:
			assert_true(ResourceLoader.exists("res://art/space/field/%s.png" % k), k)

func test_sky_is_solid_and_changes_rarely() -> void:
	# one solid colour at a time, changing only a few times across a long run
	var last := SkyField.tint(Vector2.ZERO)
	var changes := 0
	for i in range(1, 800):
		var now := SkyField.tint(Vector2(-20 + i * 0.05, 1))
		assert_true(now == Pal.VOID or now in SkyField.TINTS, "a sky colour")
		if now != last:
			changes += 1
		last = now
	assert_true(changes <= 6, "a 40-unit run crosses only a few colours (%d)" % changes)

func test_pieces_slide_in() -> void:
	# a piece is seen only near its spot, and fades to the edge of that
	for v in SkyField.view(Vector2(5, 3), Vector2.RIGHT):
		assert_true(float(v.near) > 0.0 and float(v.near) <= 1.0, "near in (0, 1]")
		assert_true(float(v.x) >= 0.0 and float(v.x) <= 1.0, "across the picture")
