class_name BuySheet
extends Sheet
## Buying a second-hand Dray at Brassmoor's Exchange (docs/ownership, "Own
## her"): what she is, what you'll call her, and the first lane you give her
## captain. Signing pays for her and puts her at the Docks.

var name_edit: LineEdit
var lanes: RowsBoard
var to := ""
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
	if a.size.y >= 235 + art.texture.get_height():
		art.position = Vector2(a.position.x + floori((a.size.x - art.texture.get_width()) / 2.0), y)
		add_child(art)
		y += art.texture.get_height() + 4
	var b := RowsBoard.new("HER PAPERS")
	b.position = Vector2(a.position.x, y)
	b.size = Vector2(a.size.x, 64)
	var hold := roundi(int(md.manifest) * (1.0 - float(md.unload)))
	b.set_rows([
		{"title": "Foundry Dray, second-hand", "right": Fmt.cr(World.TUG_PRICE)},
		{"title": "Light freighter", "right": "%d crate hold" % hold, "right_colour": Pal.MIST, "colour": Pal.MIST},
		{"title": "Four seats, robots in all", "colour": Pal.MIST},
		{"title": "She buys her own parts and fuel", "colour": Pal.HAZE},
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
	y += 24
	var near: Array = World.neighbours(Game.SHIPYARD)
	lanes = RowsBoard.new("FIRST LANE, AND A ROUND TRIP TODAY")
	lanes.position = Vector2(a.position.x, y)
	lanes.size = Vector2(a.size.x, 19 + near.size() * 11)
	lanes.row_tapped.connect(func(id):
		to = id
		_update())
	add_child(lanes)
	y += lanes.size.y + 3
	_sign = PixelButton.new("SIGN FOR HER · %s" % Fmt.cr(World.TUG_PRICE), "primary")
	_sign.position = Vector2(a.position.x, y)
	_sign.size = Vector2(a.size.x, 17)
	_sign.pressed.connect(_buy)
	add_child(_sign)
	_note = text("", Vector2(a.position.x + 2, y + 19), a.size.x, Pal.HAZE)
	# the best lane today, until you pick
	var best := -INF
	for p in near:
		if Game.lane_outlook(p) > best:
			best = Game.lane_outlook(p)
			to = p
	_update()

func _update() -> void:
	var rows := []
	for p in World.neighbours(Game.SHIPYARD):
		var n := Game.lane_outlook(p)
		rows.append({"title": World.port_name(p), "lamp": true, "id": p,
			"colour": Pal.GOLD if p == to else Pal.MIST, "right": ("+" if n >= 0 else "") + Fmt.cr(n),
			"right_colour": Pal.GREEN if n >= 0 else Pal.RED})
	lanes.set_rows(rows)
	_sign.disabled = name_edit.text.strip_edges() == "" or not Game.can_buy().ok
	_note.text = "To %s first. Her captain may change." % World.port_name(to)

func _buy() -> void:
	var r := Game.buy_ship(name_edit.text, to)
	if not r.ok:
		_note.text = r.why
		return
	Game.set_venue("ships")
	var port := Router.go("port", {"venue": "ships"})
	port.open_sheet("fleet")
