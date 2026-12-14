class_name WorkLever
extends Control
## The Docks' WORK lever: the one obvious thing to press if you don't own a
## ship (Tim, 14 Dec). It isn't one particular job: it says WORK, the best
## pay on offer anywhere you could work right now, and how many shifts are
## open; tapping it opens ALL WORK, where you pick the station you fancy and
## then the ship. Also how rested you are (rested shifts pay a bonus). With
## nothing on offer it turns to FIND WORK and says which ship is due next.

signal pressed

const H := 30

var summary := {}   # Game.work_summary()
var rested := 1.0
var _held := false

func _init() -> void:
	custom_minimum_size = Vector2(0, H)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
	var w := int(size.x)
	var n := int(summary.get("count", 0))
	var live := n > 0
	var sink := 1 if _held else 0
	var face := Pal.BRASS if live else Pal.SLATE
	var light := Pal.GOLD if live else Pal.STEEL
	var shade := Pal.RUST if live else Pal.DUSK
	var ink := Pal.UMBER if live else Pal.BONE
	var ink2 := Pal.RUST if live else Pal.MIST
	# underside, clipped body, lit top edge, a darker inset strip for line 2
	if sink == 0:
		draw_rect(Rect2(1, H - 3, w - 2, 3), shade)
		draw_rect(Rect2(2, H - 1, w - 4, 1), Pal.VOID)
	draw_rect(Rect2(1, sink, w - 2, H - 3), Pal.VOID)
	draw_rect(Rect2(0, sink + 1, w, H - 5), Pal.VOID)
	draw_rect(Rect2(1, sink + 1, w - 2, H - 5), face)
	draw_rect(Rect2(2, sink + 1, w - 4, 1), light)
	if live:
		draw_rect(Rect2(1, sink + 1, 1, H - 5), light)
		draw_rect(Rect2(3, sink + 15, w - 6, 1), Pal.COPPER)
	var hf := HeadingFont.get_font()
	var f := PixelFont.get_font()
	var head := "WORK" if live else "FIND WORK"
	var right := ""
	var line2 := ""
	if live:
		right = "up to ~%d CR" % int(summary.best_pay)
		var stations := 0
		for st in summary.get("stations", {}):
			if int(summary.stations[st].count) > 0:
				stations += 1
		line2 = "%d shift%s open" % [n, "" if n == 1 else "s"]
		if stations > 1:
			line2 += ", %d stations" % stations
	elif str(summary.get("due_ship", "")) != "":
		line2 = "%s due in %s" % [World.SHIPS[summary.due_ship].name, Fmt.dur(int(summary.due_in))]
	else:
		line2 = "Nothing due. Try the chart."
	var y := sink + 3
	draw_string(hf, Vector2(6, y + HeadingFont.ASCENT), head, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, ink)
	if right != "":
		var rw := int(f.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
		draw_string(f, Vector2(w - 6 - rw, y + 2 + PixelFont.ASCENT), right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, ink)
	# line 2, and the rested lamp at its right end
	var lamp := Pal.GREEN if rested >= 0.99 else (Pal.YELLOW if rested > 0.0 else Pal.RED)
	var word := "Rested" if rested >= 0.99 else ("Tired" if rested > 0.0 else "Worn")
	var ww := int(f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	var ly := sink + 16
	draw_string(f, Vector2(6, ly + 1 + PixelFont.ASCENT), line2, HORIZONTAL_ALIGNMENT_LEFT, w - 22 - ww, PixelFont.SIZE, ink2 if live else Pal.MIST)
	draw_rect(Rect2(w - 13 - ww, ly + 3, 4, 4), Pal.VOID)
	draw_rect(Rect2(w - 12 - ww, ly + 4, 2, 2), lamp)
	draw_string(f, Vector2(w - 6 - ww, ly + 1 + PixelFont.ASCENT), word, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, ink2 if live else Pal.MIST)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_held = true
		else:
			if _held and Rect2(Vector2.ZERO, size).has_point(e.position):
				pressed.emit()
			_held = false
		queue_redraw()
		accept_event()

func tap() -> void:
	pressed.emit()
