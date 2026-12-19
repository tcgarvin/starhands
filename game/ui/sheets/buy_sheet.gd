class_name BuySheet
extends Sheet
## Buying a second-hand ship at Brassmoor's Exchange (docs/ownership, "Own
## her"): which hull, what she is and what you'll call her. Where she goes is
## decided aboard (Tim, 16 Dec: "when you buy the ship, you just buy the ship").
## Signing pays for her and puts her at the Docks.
##
## The yard sells a Dray (light freighter, for trading) or a Cob (ore tender:
## she can mine at the fields; Tim, 17 Dec 2026, mining in captained and idle
## play). World.YARD has their prices.

var name_edit: LineEdit
var hull := "dray"
var _sign: PixelButton
var _note: Label
var _art: TextureRect
var _papers: RowsBoard
var _pick: Array[PixelButton] = []

func _init() -> void:
	title = "BUY A SHIP"
	close_text = "NOT TODAY"

const BLURB := {
	"dray": ["Light freighter", "Four seats, robots in all", "Trades: buy cheap, sell dear"],
	"cob": ["Ore tender", "Five seats, two at Mining", "Mines at the fields, sells the ore"],
}

func build_body(a: Rect2) -> void:
	var y := a.position.y
	var w := floorf((a.size.x - 2) / World.YARD.size())
	var i := 0
	for h in World.YARD:
		var b := PixelButton.new(String(ShipInfo.MODELS[h].name).to_upper(), "plain")
		b.position = Vector2(a.position.x + i * (w + 2), y)
		b.size = Vector2(w, 15)
		b.pressed.connect(func():
			hull = h
			_show())
		add_child(b)
		_pick.append(b)
		i += 1
	y += 18
	_art = TextureRect.new()
	var tall := 0    # room for the tallest hull, so the papers don't move
	for h in World.YARD:
		tall = maxi(tall, (load("res://art/ships/%s/nav.png" % ShipInfo.MODELS[h].art) as Texture2D).get_height())
	_art.texture = load("res://art/ships/%s/nav.png" % ShipInfo.MODELS.dray.art)
	if a.size.y >= 168 + tall:
		_art.position = Vector2(a.position.x, y)
		_art.set_meta("top", y)
		_art.set_meta("tall", tall)
		add_child(_art)
		y += tall + 4
	_papers = RowsBoard.new("HER PAPERS")
	_papers.position = Vector2(a.position.x, y)
	_papers.size = Vector2(a.size.x, 64)
	add_child(_papers)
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
	_sign = PixelButton.new("", "primary")
	_sign.position = Vector2(a.position.x, y)
	_sign.size = Vector2(a.size.x, 17)
	_sign.pressed.connect(_buy)
	add_child(_sign)
	_note = text("", Vector2(a.position.x + 2, y + 19), a.size.x, Pal.HAZE)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--buy-hull="):
			hull = arg.trim_prefix("--buy-hull=")    # dev: which hull is shown
	_show()

func _show() -> void:
	var md: Dictionary = ShipInfo.MODELS[hull]
	var price := int(World.YARD[hull])
	if _art.is_inside_tree():
		var tex: Texture2D = load("res://art/ships/%s/nav.png" % md.art)
		_art.texture = tex
		_art.position = Vector2(floori(_papers.position.x + (_papers.size.x - tex.get_width()) / 2.0),
			float(_art.get_meta("top")) + floori((int(_art.get_meta("tall")) - tex.get_height()) / 2.0))
	var hold := roundi(int(md.manifest) * (1.0 - float(md.unload)))
	var words: Array = BLURB.get(hull, BLURB.dray)
	_papers.set_rows([
		{"title": "Foundry %s, used" % md.name, "right": Fmt.cr(price)},
		{"title": words[0], "right": "%d crate hold" % hold, "right_colour": Pal.MIST, "colour": Pal.MIST},
		{"title": words[1], "colour": Pal.MIST},
		{"title": words[2], "colour": Pal.MIST},
	])
	for b in _pick:
		b.variant = "primary" if b.text == String(md.name).to_upper() else "plain"
	_sign.text = "SIGN FOR HER · %s" % Fmt.cr(price)
	_update()

func _update() -> void:
	var price := int(World.YARD[hull])
	_sign.disabled = name_edit.text.strip_edges() == "" or not Game.can_buy(hull).ok
	_note.text = "You'll have %s left. %s" % [Fmt.cr(maxi(0, Game.credits() - price)),
		"Keep about 2,000 in her purse to trade." if hull == "dray" else "Her ore costs nothing but time: keep enough for fuel and parts."]
	if Game.credits() < price:
		var short := Fmt.cr(price - Game.credits())
		_note.text = "%s to go. Her purse is yours to take from: her REGISTER, on SHIP." % short if not Game.my_ships().is_empty() else "%s to go." % short

func _buy() -> void:
	var r := Game.buy_ship(name_edit.text, hull)
	if not r.ok:
		_note.text = r.why
		return
	Game.set_venue("ships")
	var port := Router.go("port", {"venue": "ships"})
	port.open_sheet("fleet")
