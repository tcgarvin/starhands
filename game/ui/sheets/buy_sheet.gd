class_name BuySheet
extends Sheet
## Buying a second-hand Dray at Brassmoor's Exchange (docs/ownership, "Own
## her"): what she is and what you'll call her. Where she goes is decided aboard (Tim,
## 16 Dec: "when you buy the ship, you just buy the ship"). Signing pays for her and puts her at the Docks.

var name_edit: LineEdit
var _sign: PixelButton
var _note: Label

func _init() -> void:
	title = "BUY A SHIP"
	close_text = "NOT TODAY"

func build_body(a: Rect2) -> void:
	var md: Dictionary = ShipInfo.MODELS.dray
	var y := a.position.y
	var art := TextureRect.new()
	art.texture = load("res://art/ships/%s/nav.png" % md.art)
	if a.size.y >= 150 + art.texture.get_height():
		art.position = Vector2(a.position.x + floori((a.size.x - art.texture.get_width()) / 2.0), y)
		add_child(art)
		y += art.texture.get_height() + 4
	var b := RowsBoard.new("HER PAPERS")
	b.position = Vector2(a.position.x, y)
	b.size = Vector2(a.size.x, 64)
	var hold := roundi(int(md.manifest) * (1.0 - float(md.unload)))
	b.set_rows([
		{"title": "Foundry Dray, used", "right": Fmt.cr(World.TUG_PRICE)},
		{"title": "Light freighter", "right": "%d crate hold" % hold, "right_colour": Pal.MIST, "colour": Pal.MIST},
		{"title": "Four seats, robots in all", "colour": Pal.MIST},
		{"title": "2 fuel and 2 parts in her lockers", "colour": Pal.MIST},
	])
	add_child(b)
	y += 67
	text("What will you call her?", Vector2(a.position.x + 2, y), a.size.x, Pal.MIST)
	y += 11
	name_edit = LineEdit.new()
	name_edit.max_length = 16
	name_edit.placeholder_text = "Her name"
	name_edit.position = Vector2(a.position.x, y)
	name_edit.size = Vector2(a.size.x, 17)
	name_edit.text_changed.connect(func(_t): _update())
	add_child(name_edit)
	y += 30
	_sign = PixelButton.new("SIGN FOR HER · %s" % Fmt.cr(World.TUG_PRICE), "primary")
	_sign.position = Vector2(a.position.x, y)
	_sign.size = Vector2(a.size.x, 17)
	_sign.pressed.connect(_buy)
	add_child(_sign)
	_note = text("", Vector2(a.position.x + 2, y + 19), a.size.x, Pal.HAZE)
	_update()

func _update() -> void:
	_sign.disabled = name_edit.text.strip_edges() == "" or not Game.can_buy().ok
	_note.text = "You'll have %s left. She trades best with about 2,000 in her purse, or less if you work her crossings." % Fmt.cr(maxi(0, Game.credits() - World.TUG_PRICE))

func _buy() -> void:
	var r := Game.buy_ship(name_edit.text)
	if not r.ok:
		_note.text = r.why
		return
	Game.set_venue("ships")
	var port := Router.go("port", {"venue": "ships"})
	port.open_sheet("fleet")
