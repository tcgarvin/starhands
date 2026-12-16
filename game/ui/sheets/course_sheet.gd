class_name CourseSheet
extends Sheet
## Her captain's chart table: every port one lane off, and CAST OFF for the
## one you pick, with what her cargo clears there and the best run on from it
## (an outward crossing often loses and the one home pays, so a captain looks
## two ports ahead). Idle mode has its own screen (IdleSheet).

var to := ""
var board: RowsBoard
var _go: PixelButton
var _note: Label

func _init() -> void:
	title = "SET COURSE"
	close_text = "BACK"

func build_body(a: Rect2) -> void:
	var c := Game.command()
	if c.is_empty():
		return
	var n: int = Game.courses().size()
	var y := a.position.y
	board = RowsBoard.new("FROM %s" % World.port_name(c.at).to_upper())
	board.position = Vector2(a.position.x, y)
	board.size = Vector2(a.size.x, 29 + n * 20)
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
	rows.append({"text": "Aboard: %.1f fuel, %.1f parts" % [c.fuel, c.parts], "colour": Pal.HAZE})
	for k in Game.courses():
		if k.to == to:
			pick = k
		var row := {"title": World.port_name(k.to), "lamp": true, "id": k.to, "colour": Pal.GOLD if k.to == to else Pal.BONE}
		var n: int = k.sale
		if not c.cargo.is_empty():
			row.right = ("+" if n >= 0 else "") + Fmt.cr(n)
			row.right_colour = Pal.GREEN if n >= 0 else Pal.RED
		row.line = "%s, then %s %s%d" % [Fmt.dur(k.secs), World.port_name(k.on_to), "+" if int(k.on_net) >= 0 else "", int(k.on_net)]
		rows.append(row)
	board.set_rows(rows)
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
	var r := Game.cast_off(to)
	if r.ok:
		close_sheet()
	else:
		_note.text = r.why
