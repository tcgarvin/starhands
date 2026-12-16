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

func _shares(t: Dictionary) -> Dictionary:
	var out := {}
	for e in t.hues:
		out[e[0].to_html()] = float(e[1])
	return out

func test_tint_blends_slowly() -> void:
	# a small step never changes any hue's share much, and the sky stays faint
	var last := _shares(SkyField.tint(Vector2.ZERO))
	for i in range(1, 400):
		var now := _shares(SkyField.tint(Vector2(i * 0.05, 0)))
		var total := 0.0
		for k in now:
			total += float(now[k])
			assert_true(absf(float(now[k]) - float(last.get(k, 0.0))) < 0.03, "a gentle blend at %d" % i)
		for k in last:
			if not now.has(k):
				assert_true(float(last[k]) < 0.03, "a hue fades out, never drops")
		assert_true(total <= SkyField.MAX + 0.0001, "never more than MAX of the sky")
		last = now

func test_pieces_slide_in() -> void:
	# a piece is seen only near its spot, and fades to the edge of that
	for v in SkyField.view(Vector2(5, 3), Vector2.RIGHT):
		assert_true(float(v.near) > 0.0 and float(v.near) <= 1.0, "near in (0, 1]")
		assert_true(float(v.x) >= 0.0 and float(v.x) <= 1.0, "across the picture")
