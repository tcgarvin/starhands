class_name LockerSheet
extends Sheet
## The locker: change your look (skin, hair, outfit and so on, the v3 crew
## layers), see it on you, and save it through the game service.

var look := {}
var sprite: SpriteView
var rows: Array = []   # [key, label, options]

func _init() -> void:
	title = "LOCKER"

func build_body(a: Rect2) -> void:
	look = Crew.normalize(Game.profile().get("look", {}))
	var d := Crew.data()
	rows = [
		["skin", "Skin", range(d.skins.size())],
		["style", "Hair", d.hair_order],
		["hair", "Hair colour", range(d.hairs.size())],
		["beard", "Beard", d.beard_order],
		["hat", "Hat", d.hat_order],
		["outfit", "Outfit", d.style_order],
		["colour", "Colour", range(d.colours.size())],
		["trousers", "Trousers", range(d.trousers.size())],
	]
	var big := a.size.y >= 250
	var k := 2 if big else 1
	sprite = SpriteView.new(look, k)
	sprite.deck = true
	sprite.size = sprite.custom_minimum_size
	sprite.position = Vector2(a.position.x + floori((a.size.x - sprite.size.x) / 2.0), a.position.y)
	add_child(sprite)
	var y := a.position.y + sprite.size.y + 4
	for r in rows:
		var st := Stepper.new(r[1], r[2], r[2].find(look[r[0]]))
		st.position = Vector2(a.position.x, y)
		st.size = Vector2(a.size.x, Stepper.H)
		var key: String = r[0]
		st.changed.connect(func(v):
			look[key] = v
			sprite.look = look
			sprite.queue_redraw())
		add_child(st)
		y += Stepper.H + 1
	var save := PixelButton.new("SAVE LOOK", "primary")
	save.position = Vector2(a.position.x, y + 3)
	save.size = Vector2(a.size.x, 17)
	save.pressed.connect(func():
		Game.set_look(look)
		close_sheet())
	add_child(save)

## A row: label, then < value > with tap zones on each arrow.
class Stepper extends Control:
	signal changed(v)
	const H := 12
	var label := ""
	var options: Array = []
	var i := 0

	func _init(l := "", o: Array = [], at := 0) -> void:
		label = l
		options = o
		i = maxi(0, at)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void:
		var f := PixelFont.get_font()
		var w := int(size.x)
		draw_rect(Rect2(0, 0, w, H - 1), Pal.NIGHT)
		draw_string(f, Vector2(4, 2 + PixelFont.ASCENT), label, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.MIST)
		var v = options[i]
		var txt: String = str(v).capitalize() if v is String else "No. %d" % (int(v) + 1)
		var tw := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		var cx := w - 40
		draw_string(f, Vector2(int(cx - tw / 2), 2 + PixelFont.ASCENT), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.BONE)
		for side in [-1, 1]:
			var ax: int = cx + side * 36
			for k in 3:
				draw_rect(Rect2(ax + side * k, 3 + k, 1, 5 - 2 * k), Pal.GOLD)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
			var cx := size.x - 40
			if e.position.x < cx - 20:
				step(-1)
			elif e.position.x > cx + 20:
				step(1)
			accept_event()

	func step(d: int) -> void:
		i = posmod(i + d, options.size())
		changed.emit(options[i])
		queue_redraw()
