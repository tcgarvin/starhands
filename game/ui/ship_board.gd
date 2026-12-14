class_name ShipBoard
extends Control
## SHIP's counter: the full status console as a roster (docs: ship views,
## Tim 14 Dec: "the ship view should be oriented around ship status"). A
## speed line, then one row per system: its icon and name, its output as a
## bar, how much speed that output adds, and who holds the seat. The row IS the duty seat: tap it to open that station.

signal picked(station: String)

const TITLE_H := 22
const ROW := 13

var ship := ""
var voyage := 0
var _r := {}
var _t := 1.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func rows_h(n: int) -> int:
	return TITLE_H + n * ROW + 12

func _process(d: float) -> void:
	_t += d
	if _t >= 1.0 and ship != "" and is_visible_in_tree():
		_t = 0.0
		refresh()

func refresh() -> void:
	_r = StatusStrip.read(ship, voyage)
	custom_minimum_size = Vector2(0, rows_h(_r.systems.size()))
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var i := int((e.position.y - TITLE_H) / ROW)
		if e.position.y >= TITLE_H and i < _r.get("systems", []).size():
			accept_event()
			picked.emit(_r.systems[i].station)

func _text(t: String, x: float, y: float, c: Color) -> float:
	var f := PixelFont.get_font()
	draw_string(f, Vector2(x, y + PixelFont.ASCENT), t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, c)
	return x + f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x

func _stamp(rows: Array, x: int, y: int, c: Color) -> void:
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			if r[i] == "#":
				draw_rect(Rect2(x + i, y + j, 1, 1), c)

func _draw() -> void:
	if _r.is_empty():
		return
	var w := size.x
	draw_rect(Rect2(0, 0, w, size.y), Pal.VOID)
	draw_rect(Rect2(0, 0, w, 1), Pal.DUSK)
	# speed: what she makes now, against robots alone and a full crew
	_stamp(StatusStrip.ICONS.speed, 3, 3, Pal.GOLD)
	var ex := _text("SPEED", 12, 3, Pal.GOLD)
	ex = _text("x%.1f" % _r.speed, ex + 5, 3, Pal.CREAM)
	if absf(_r.trend) > 0.01:
		_stamp([".#.", "###"] if _r.trend > 0 else ["###", ".#."], int(ex) + 2, 6, Pal.GREEN if _r.trend > 0 else Pal.ORANGE)
		_text("rising" if _r.trend > 0 else "falling", ex + 7, 3, Pal.GREEN if _r.trend > 0 else Pal.ORANGE)
	_text("robots alone x1   full crew x%d" % roundi(1.0 + ShipStats.CFG.range), 12, 12, Pal.SLATE)
	var y := TITLE_H
	for i in _r.systems.size():
		var s: Dictionary = _r.systems[i]
		if i % 2 == 0:
			draw_rect(Rect2(1, y, w - 2, ROW), Pal.NIGHT)
		var who: String = s.who
		var ic := Pal.CREAM if who == "you" else (Pal.GOLD if who == "hand" else Pal.STEEL)
		var on := Pal.GOLD if who != "robot" else Pal.TEAL
		_stamp(StatusStrip.ICONS[s.station], 3, y + 3, ic)
		_text(World.STATIONS[s.station].name, 12, y + 3, Pal.HAZE)
		# output bar, 8 segments, then the speed that output adds
		var lit := roundi(clampf(float(s.level), 0.0, 1.0) * 8)
		for k in 8:
			draw_rect(Rect2(68 + k * 4, y + 5, 3, 3), on if k < lit else Pal.DUSK)
		if s.counts:
			_text("+x%.1f" % s.adds, 103, y + 3, Pal.CREAM if s.adds >= 0.05 else Pal.SLATE)
		var wc: Color = {"you": Pal.GOLD, "hand": Pal.CREAM, "robot": Pal.SLATE}[who]
		var wx := w - 36
		_stamp(StatusStrip.MARK["robot" if who == "robot" else "hand"], int(wx), y + 4, wc)
		_text({"you": "You", "hand": "Hand", "robot": "Robot"}[who], wx + 5, y + 3, wc)
		y += ROW
	# why the bars move: boosts hold at the dock and fade in flight
	var docked := Game.now() < int(World.voyage_times(ship, voyage).depart)
	var mins := roundi(ShipStats.CFG.half_life / 60.0)
	_text("Docked: work holds till she sails" if docked else "Work fades by half every %dm" % mins, 3, y + 2, Pal.SLATE)
