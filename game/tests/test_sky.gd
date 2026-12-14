extends TestCase
## The sky landmarks as map markers (Landmarks.view): bearing sets where each one
## sits, near things sweep past, far things barely move, and sizes step up
## as you close in.

func _find(v: Array, id: String) -> Dictionary:
	for e in v:
		if e.id == id:
			return e
	return {}

func test_trunk_compass() -> void:
	# Brassmoor to Kettle heads +x: the Needle ahead (right), the Wheel behind (left)
	var v := Landmarks.view(Landmarks.ship_at("brassmoor", "kettle", 0.5), Vector2.RIGHT)
	assert_true(_find(v, "needle").x > 0.85, "the Needle ahead at the right edge")
	assert_true(_find(v, "wheel").x < 0.15, "the Wheel behind at the left edge")
	assert_true(absf(_find(v, "lamp").x - 0.5) < 0.1, "the Lamp abeam in the middle")
	assert_true(_find(v, "lamp").y < 0.5, "sunward rides above the horizon")
	assert_true(_find(v, "tallow").y > 0.5, "Tallow, on the shadow side, below")
	assert_true(_find(v, "veil").is_empty(), "the Ember Veil belongs to Cinder Cut's region")

func test_tallow_passes_and_grows() -> void:
	var a := _find(Landmarks.view(Landmarks.ship_at("brassmoor", "kettle", 0.1), Vector2.RIGHT), "tallow")
	var b := _find(Landmarks.view(Landmarks.ship_at("brassmoor", "kettle", 0.4), Vector2.RIGHT), "tallow")
	var c := _find(Landmarks.view(Landmarks.ship_at("brassmoor", "kettle", 0.9), Vector2.RIGHT), "tallow")
	assert_true(a.x > b.x and b.x > c.x, "Tallow sweeps from ahead to behind")
	assert_eq(b.sprite, "tallow_3", "close by, the big one")
	assert_eq(c.sprite, "tallow_1", "far behind, the small one")

func test_far_things_barely_move() -> void:
	var a := _find(Landmarks.view(Landmarks.ship_at("brassmoor", "kettle", 0.0), Vector2.RIGHT), "lamp")
	var b := _find(Landmarks.view(Landmarks.ship_at("brassmoor", "kettle", 1.0), Vector2.RIGHT), "lamp")
	assert_true(absf(a.x - b.x) < 0.2, "the Lamp shifts little over a whole leg")

func test_steam_grows_toward_kettle() -> void:
	assert_true(_find(Landmarks.view(Landmarks.port_at("brassmoor"), Vector2.RIGHT), "steam").is_empty(), "not seen from Brassmoor")
	assert_eq(_find(Landmarks.view(Landmarks.ship_at("brassmoor", "kettle", 0.5), Vector2.RIGHT), "steam").sprite, "steam_far")
	assert_eq(_find(Landmarks.view(Landmarks.port_at("kettle"), Vector2.RIGHT), "steam").sprite, "steam_near")
