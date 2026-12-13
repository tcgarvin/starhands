extends TestCase
## Crew v3: layered characters compose, stay on the palette and stand on
## their anchor; old v2 looks still load.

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

func test_feet_stand_on_the_anchor() -> void:
	var img := Crew.image(Crew.default_look(), "idle")
	var sole := false
	for x in Crew.W:
		if img.get_pixel(x, Crew.ANCHOR.y - 1).a > 0.0:
			sole = true
	assert_true(sole, "boots reach the row above the anchor")
	for x in Crew.W:
		for y in range(Crew.ANCHOR.y + 1, Crew.H):
			assert_eq(img.get_pixel(x, y).a, 0.0)

func test_old_looks_are_mapped() -> void:
	var l := Crew.normalize({"skin": 2, "hair": 1, "style": 1, "outfit": 3})
	assert_eq(l.style, "swept")
	assert_eq(l.hat, "goggles")
	assert_true(Crew.data().styles.has(l.outfit))
	assert_eq(Crew.image({"skin": 0, "hair": 4, "style": 3, "outfit": 0}).get_width(), Crew.W)

func test_random_looks_are_valid() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 40:
		var l := Crew.normalize(Crew.random_look(rng))
		assert_true(Crew.data().hair.has(l.style))
		assert_true(Crew.data().hats.has(l.hat))
