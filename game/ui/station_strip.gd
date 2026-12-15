class_name StationStrip
extends Control
## A row of duty-station plaques: icon on dark enamel, the station's name
## under it, an optional second line (who's on it, or "soon") and an
## optional third (the best pay there). Tap one to open its station sheet.

signal picked(station: String)

const PLAQUE := 28
const ORDER := ["electrical", "cargo", "helm", "engine", "mining"]

var subs := {}          # station -> second line
var sub_colours := {}   # station -> colour of the second line
var subs2 := {}         # station -> third line
var sub2_colours := {}  # station -> colour of the third line
var _held := ""

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(0, PLAQUE + 22)

## Slots sized to their labels, spare width shared out: [x0, w] each.
func _slots() -> Array:
	var f := PixelFont.get_font()
	var ws := []
	var total := 0.0
	for st in ORDER:
		var w := maxf(PLAQUE + 4, f.get_string_size(World.STATIONS[st].name, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x + 5)
		ws.append(w)
		total += w
	var spare := maxf(0, size.x - total) / ORDER.size()
	var out := []
	var x := 0.0
	for w in ws:
		out.append([x, w + spare])
		x += w + spare
	return out

func _draw() -> void:
	var f := PixelFont.get_font()
	var slots := _slots()
	for i in ORDER.size():
		var sx: float = slots[i][0]
		var sw: float = slots[i][1]
		var st: String = ORDER[i]
		var live: bool = World.STATIONS[st].open
		var x := int(sx + (sw - PLAQUE) / 2.0)
		var held := _held == st
		var y := 1 if held else 0
		# plaque: soot shadow, enamel face, bevel, four rivets
		draw_rect(Rect2(x + 1, 2, PLAQUE, PLAQUE), Pal.VOID)
		draw_rect(Rect2(x, y, PLAQUE, PLAQUE), Pal.SOOT)
		draw_rect(Rect2(x + 1, y + 1, PLAQUE - 2, PLAQUE - 2), Pal.OXIDE if live else Pal.GUNMETAL)
		draw_rect(Rect2(x + 1, y + 1, PLAQUE - 2, 1), Pal.ENAMEL if live else Pal.STEEL)
		draw_rect(Rect2(x + 1, y + PLAQUE - 2, PLAQUE - 2, 1), Pal.SOOT)
		draw_texture(StationArt.icon(st), Vector2(x + 2, y + 2), Color.WHITE if live else Color(1, 1, 1, 1))
		if not live:
			# shuttered: a dark grille over the icon (palette-safe, no alpha)
			for gy in range(3, PLAQUE - 3, 2):
				draw_rect(Rect2(x + 3, y + gy, PLAQUE - 6, 1), Pal.SOOT)
		var name: String = World.STATIONS[st].name
		var nw := f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		var cx := sx + sw / 2.0
		draw_string(f, Vector2(int(cx - nw / 2.0), PLAQUE + 3 + PixelFont.ASCENT), name, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.CREAM if live else Pal.HAZE)
		var sub: String = subs.get(st, "" if live else "Soon")
		if sub != "":
			var sw2 := f.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
			draw_string(f, Vector2(int(cx - sw2 / 2.0), PLAQUE + 12 + PixelFont.ASCENT), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, sub_colours.get(st, Pal.STEEL))
		var sub2: String = subs2.get(st, "")
		if sub2 != "":
			var sw3 := f.get_string_size(sub2, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
			draw_string(f, Vector2(int(cx - sw3 / 2.0), PLAQUE + 21 + PixelFont.ASCENT), sub2, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, sub2_colours.get(st, Pal.STEEL))

func _at(p: Vector2) -> String:
	var slots := _slots()
	for i in slots.size():
		if p.x < slots[i][0] + slots[i][1]:
			return ORDER[i]
	return ORDER[-1]

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_held = _at(e.position)
		else:
			if _held != "" and _held == _at(e.position) and Rect2(Vector2.ZERO, size).has_point(e.position):
				picked.emit(_held)
			_held = ""
		queue_redraw()
		accept_event()

func tap(station: String) -> void:
	picked.emit(station)
