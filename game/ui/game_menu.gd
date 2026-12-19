class_name GameMenu
extends Modal
## The game menu (Tim, 16 Dec 2026), opened by the gear in the top-right
## corner (MenuChip): who and where you are, then HELP BOOK, SETTINGS,
## CREDITS, and LEAVE TO TITLE apart at the foot. Leaving needs no confirm:
## the game saves as it goes and nothing is lost. Tap outside to close.

const W := 136
const H := 154
const BH := 15     # button height
const GAP := 3

var page := "main"

func _init() -> void:
	super(Vector2i(W, H), "MENU")

func _ready() -> void:
	super()
	show_page("main")

func show_page(p: String) -> void:
	page = p
	for c in body.get_children():
		c.queue_free()
	match p:
		"main":
			_main()
		"help":
			_help()
		"settings":
			_text_page(["Nothing to set yet.", "Sound and alerts will live here."])
		"credits":
			_text_page(["SPACEHANDS", "Made by Tim", "Art by Astra", "Built with Claude", "Made with Godot Engine", "godotengine.org/license"], true)

func _main() -> void:
	_line(_where(), 3, Pal.HAZE)
	var y := 15
	if Game.my_ships().size() > 1:
		# your fleet, from anywhere (docs/fleet)
		_button("FLEET", y).pressed.connect(_open_fleet)
		y += BH + GAP
	for b in [["HELP BOOK", "help"], ["SETTINGS", "settings"], ["CREDITS", "credits"]]:
		var pg: String = b[1]
		_button(b[0], y).pressed.connect(func(): show_page(pg))
		y += BH + GAP
	y += 4
	_button("LEAVE TO TITLE", y).pressed.connect(func(): Router.go("title"))
	_line("Tap outside to close", int(body.size.y) - 10, Pal.STEEL)

## The books: one per station, as each opens over its puzzle.
func _help() -> void:
	var y := 3
	for st in StatusStrip.ORDER:
		var s: String = st
		_button(StationHelp.NAMES.get(s, s.to_upper()), y).pressed.connect(func(): _open_book(s))
		y += BH + GAP
	_button("BACK", y).pressed.connect(func(): show_page("main"))

func _open_fleet() -> void:
	var screen := get_parent()
	close()
	Sheet.open_on(screen, FleetSheet.new())

func _open_book(station: String) -> void:
	var screen := get_parent()
	var book := HelpBook.new(station, StationSkill.grade(Game.skill(station)))
	close()
	screen.add_child(book)
	book._button.text = "CLOSE"

func _text_page(lines: Array, first_gold := false) -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.position = Vector2(0, 4)
	v.size = Vector2(body.size.x, 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(v)
	for i in lines.size():
		var l := Label.new()
		l.text = String(lines[i])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size = Vector2(body.size.x, 0)
		l.add_theme_color_override("font_color", Pal.GOLD if first_gold and i == 0 else Pal.MIST)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	_button("BACK", int(body.size.y) - BH).pressed.connect(func(): show_page("main"))

func _where() -> String:
	var pr := Game.profile()
	var loc := Game.location()
	var at := ""
	if loc.kind == "ship":
		at = String(World.SHIPS[loc.ship].name)
	else:
		at = World.port_name(String(loc.get("port", "")))
	return "%s · %s" % [String(pr.get("name", "")), at.to_upper()]

func _button(t: String, y: int) -> PixelButton:
	var b := PixelButton.new(t)
	b.position = Vector2(2, y)
	b.size = Vector2(body.size.x - 4, BH)
	body.add_child(b)
	return b

func _line(t: String, y: int, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.position = Vector2(0, y)
	l.size = Vector2(body.size.x, 9)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(l)
	return l
