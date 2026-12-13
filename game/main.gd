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
	var start := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--screen="):
			start = a.trim_prefix("--screen=")
	if start != "" and start != "title" and not Game.has_profile():
		Game.sign_on("TESTER", Microsprite.default_look())
	if start == "aboard" and Game.location().kind != "ship":
		_board_any_ship()
	var params := {}
	if start == "electrical":
		params = {"context": _dev_dockside()}
	if start == "":
		Router.go_home()
	else:
		Router.go(start, params)

## Dev helper for --screen=aboard: sign on to the first ship with a berth.
func _board_any_ship() -> void:
	for i in 200:
		for p in Game.postings(Game.location().port):
			if p.kind == "berth" and Game.sign_berth(p.ship, int(p.voyage)).ok:
				return
		Game.advance_time(60)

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

## Dev helper for --screen=electrical: wait for a ship at the dock.
func _dev_dockside() -> Dictionary:
	for i in 200:
		var here := World.ships_at_port(Game.location().get("port", "brassmoor"), Game.now())
		if not here.is_empty():
			return {"kind": "dockside", "ship": here[0]}
		Game.advance_time(60)
	return {"kind": "dockside", "ship": "molly"}
