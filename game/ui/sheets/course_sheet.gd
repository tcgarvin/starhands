class_name CourseSheet
extends Sheet
## Her captain's chart table: every port one lane off, and CAST OFF for the
## one you pick, with what her cargo clears there and the best run on from it
## (an outward crossing often loses and the one home pays, so a captain looks
## two ports ahead). In idle mode the same ports as first lanes for a robot
## captain, with what a round trip should clear today.

var idle := false
var to := ""
var board: RowsBoard
var _go: PixelButton
var _note: Label

func _init(for_route := false) -> void:
	idle = for_route
	title = "IDLE ROUTE" if idle else "SET COURSE"
	close_text = "BACK"

func build_body(a: Rect2) -> void:
	var c := Game.command()
	if c.is_empty():
		return
	var n: int = Game.courses().size()
	var y := a.position.y
	if idle:
		text("A robot captain trades for you, and changes lanes to suit, till you take command again.", Vector2(a.position.x + 2, y), a.size.x - 4, Pal.MIST)
		y += 32
	board = RowsBoard.new("FROM %s" % World.port_name(c.at).to_upper())
	board.position = Vector2(a.position.x, y)
	board.size = Vector2(a.size.x, 19 + n * (11 if idle else 20) + (0 if idle else 10))
	board.row_tapped.connect(func(id):
		to = id
		tick())
	add_child(board)
	y += board.size.y + 4
	_go = PixelButton.new("", "primary")
	_go.position = Vector2(a.position.x, y)
	_go.size = Vector2(a.size.x, 17)
	_go.pressed.connect(_order)
	add_child(_go)
	_note = text("", Vector2(a.position.x + 2, y + 20), a.size.x - 4, Pal.HAZE)
	tick()

func _short(c: Dictionary, k: Dictionary) -> String:
	for g in ["fuel", "parts"]:
		if float(c[g]) < float(k[g]):
			return g
	return ""

func tick() -> void:
	var c := Game.command()
	if c.is_empty() or board == null:
		return
	var rows := []
	var pick := {}
	if not idle:
		rows.append({"text": "Aboard: %.1f fuel, %.1f parts" % [c.fuel, c.parts], "colour": Pal.HAZE})
	for k in Game.courses():
		if k.to == to:
			pick = k
		var row := {"title": World.port_name(k.to), "lamp": true, "id": k.to, "colour": Pal.GOLD if k.to == to else Pal.BONE}
		var n: int = k.trip if idle else k.sale
		if idle or not c.cargo.is_empty():
			row.right = ("+" if n >= 0 else "") + Fmt.cr(n)
			row.right_colour = Pal.GREEN if n >= 0 else Pal.RED
		if not idle:
			row.line = "%s, then %s %s%d" % [Fmt.dur(k.secs), World.port_name(k.on_to), "+" if int(k.on_net) >= 0 else "", int(k.on_net)]
		rows.append(row)
	board.set_rows(rows)
	if idle:
		if c.state == "sea":
			_go.text = "HAND HER OVER"
			_go.disabled = false
			_note.text = "He takes her once she docks at %s." % World.port_name(c.at)
		else:
			_go.text = "HAND HER OVER" if to == "" else "START WITH %s" % World.port_name(to).to_upper()
			_go.disabled = to == ""
			_note.text = "Round trips today, with the cargo her purse can buy." + (" He sells what's in her hold first." if not c.cargo.is_empty() else "")
		return
	_go.text = "CAST OFF" if to == "" else "CAST OFF FOR %s" % World.port_name(to).to_upper()
	_go.disabled = to == "" or c.state != "port"
	_note.text = "Then: the best run on from there today, after fuel and parts. Times are for robots alone, and your shifts cut them." if not pick.is_empty() or to == "" else ""
	if not pick.is_empty():
		var sells := "Her hold's empty." if c.cargo.is_empty() else "Her cargo clears %s%s there." % ["+" if int(pick.sale) >= 0 else "", Fmt.cr(int(pick.sale))]
		_note.text = "%s The crossing takes %.1f fuel and %.1f parts (%s), less if you work her.%s" % [sells, pick.fuel, pick.parts, Fmt.cr(int(pick.upkeep)),
			" %d crates to move first." % int(c.crates) if int(c.crates) > 0 else ""]
	if not pick.is_empty() and _short(c, pick) != "":
		_note.text = "She's short of %s. Buy it on SHIP, under TRADE AND SUPPLIES." % _short(c, pick)

func _order() -> void:
	var r := Game.start_route(to) if idle else Game.cast_off(to)
	if r.ok:
		close_sheet()
	else:
		_note.text = r.why
