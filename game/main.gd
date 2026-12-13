extends Node2D
## App shell: starfield behind everything, the screen root, and (in debug
## builds) the dev bar with the time-advance button.
## Command-line user args (after `--`): --screen=<name>, --no-save, --fresh.

const STAR_COUNT := 60
const STAR_COLORS := [Pal.SLATE, Pal.HAZE, Pal.PALE]
var _stars: Array[Vector3] = []  # x, y, layer (0..2)

@onready var ui: CanvasLayer = $UI
@onready var screen_root: Control = $UI/ScreenRoot

func _ready() -> void:
	RenderingServer.set_default_clear_color(Pal.VOID)
	var size := get_viewport_rect().size
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in STAR_COUNT:
		_stars.append(Vector3(rng.randf() * size.x, rng.randf() * size.y, rng.randi_range(0, 2)))
	screen_root.theme = UiTheme.get_theme()
	Router.root = screen_root
	if OS.is_debug_build():
		_add_dev_bar()
	var start := "ship" if Game.has_profile() else "title"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--screen="):
			start = a.trim_prefix("--screen=")
	if start == "ship" and not Game.has_profile():
		Game.sign_on("TESTER")
	Router.go(start)

func _add_dev_bar() -> void:
	var b := PixelButton.new("+1H", "ghost")
	b.name = "DevAdvance"
	b.theme = UiTheme.get_theme()
	b.size = Vector2(19, 11)
	ui.add_child(b)
	var vp := get_viewport_rect().size
	b.position = Vector2(vp.x - 21, vp.y - 13)  # bottom-right, clear of headers
	b.pressed.connect(func(): Game.advance_time(3600))

func _process(delta: float) -> void:
	var size := get_viewport_rect().size
	for i in _stars.size():
		var s := _stars[i]
		s.y += (4.0 + s.z * 7.0) * delta
		if s.y > size.y:
			s = Vector3(randf() * size.x, 0.0, s.z)
		_stars[i] = s
	queue_redraw()

func _draw() -> void:
	for s in _stars:
		draw_rect(Rect2(floorf(s.x), floorf(s.y), 1, 1), STAR_COLORS[int(s.z)])
