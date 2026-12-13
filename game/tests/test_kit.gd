extends TestCase
## Pixel kit: palette, font and the game service.

func test_palette_is_32_unique_opaque_colours() -> void:
	assert_eq(Pal.ALL.size(), 32)
	assert_eq(Pal.rgb_keys().size(), 32, "palette colours are unique")
	for c in Pal.ALL:
		assert_eq(c.a, 1.0)

func test_font_covers_text_we_use() -> void:
	var f := PixelFont.get_font()
	for ch in "SPACEHANDS spacehands 0123456789 .,:!?-+/'()%":
		assert_true(f.has_char(ch.unicode_at(0)), "font has '%s'" % ch)

func test_font_is_pixel_sized() -> void:
	var f := PixelFont.get_font()
	assert_eq(int(f.get_height(PixelFont.SIZE)), PixelFont.ASCENT + PixelFont.DESCENT)
	# "I" is trimmed to 3 wide + 1 spacing; "1" stays 5 wide like all digits.
	assert_eq(int(f.get_string_size("II", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x), 8)
	assert_eq(int(f.get_string_size(".", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x), 2)
	assert_eq(int(f.get_string_size("1", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x), 6)
	assert_eq(int(f.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x), 6)

func _svc() -> GameService:
	var g: GameService = load("res://autoload/game_service.gd").new()
	g.persist = false
	g.reset()
	return g

func test_sign_on_grants_bonus_and_ledgers_it() -> void:
	var g := _svc()
	assert_true(not g.has_profile())
	g.sign_on("  ada lovelace the third ")
	assert_true(g.has_profile())
	var st := g.get_state()
	assert_eq(st.profile.name, "ADA LOVELACE", "trimmed, uppercased, 12 max")
	assert_eq(g.credits(), GameService.START_CREDITS)
	assert_eq(st.ledger.size(), 1)
	g.free()

func test_time_advance_moves_the_clock() -> void:
	var g := _svc()
	var t0 := g.now()
	g.advance_time(3600)
	assert_true(g.now() - t0 >= 3600 and g.now() - t0 <= 3601)
	g.free()

func test_save_round_trip() -> void:
	var g := _svc()
	g.save_path = "user://test_save.json"
	g.persist = true
	g.sign_on("ROUNDTRIP")
	var h: GameService = load("res://autoload/game_service.gd").new()
	h.save_path = "user://test_save.json"
	h.load_or_new()
	assert_eq(h.get_state().profile.name, "ROUNDTRIP")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))
	g.free()
	h.free()

func test_get_state_is_a_copy() -> void:
	var g := _svc()
	g.sign_on("COPY")
	var st := g.get_state()
	st.credits = 999999
	assert_eq(g.credits(), GameService.START_CREDITS)
	g.free()
