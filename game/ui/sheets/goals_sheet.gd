class_name GoalsSheet
extends Sheet
## Pin exactly one goal: it rides on every venue as the ticket by your
## credits. Goals show progress and get a DONE stamp; nothing swaps the pin
## but you.

var list: GoalList

func _init() -> void:
	title = "GOALS"
	panel = true
	panel_h = 4 * GoalList.ROW + 30

func build_body(a: Rect2) -> void:
	list = GoalList.new()
	list.position = a.position
	list.size = Vector2(a.size.x, 4 * GoalList.ROW)
	list.picked.connect(func(id):
		Game.pin_goal(id)
		list.queue_redraw())
	add_child(list)
	text("Tap a goal to pin it.", a.position + Vector2(2, 4 * GoalList.ROW + 3), a.size.x, Pal.HAZE)

class GoalList extends Control:
	signal picked(id: String)
	const ROW := 26

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void:
		var f := PixelFont.get_font()
		var w := int(size.x)
		var y := 0
		for g in Game.goals():
			var pinned: bool = g.pinned
			if pinned:
				draw_rect(Rect2(0, y, w, ROW - 2), Pal.NIGHT)
				draw_rect(Rect2(0, y, 2, ROW - 2), Pal.GOLD)
			draw_string(f, Vector2(6, y + 2 + PixelFont.ASCENT), g.title, HORIZONTAL_ALIGNMENT_LEFT, w - (46 if pinned or g.done else 8), PixelFont.SIZE, Pal.BONE if not g.done else Pal.MIST)
			draw_string(f, Vector2(6, y + 12 + PixelFont.ASCENT), g.sub, HORIZONTAL_ALIGNMENT_LEFT, w - 70, PixelFont.SIZE, Pal.HAZE)
			# progress bar
			var bw := 54
			var bx := w - bw - 6
			draw_rect(Rect2(bx, y + 15, bw, 4), Pal.GUNMETAL)
			draw_rect(Rect2(bx + 1, y + 16, bw - 2, 2), Pal.VOID)
			draw_rect(Rect2(bx + 1, y + 16, roundi((bw - 2) * g.progress), 2), Pal.GREEN if g.done else Pal.BRASS)
			if g.done:
				var sw := 30
				draw_rect(Rect2(w - sw - 6, y + 2, sw, 11), Pal.RED)
				draw_rect(Rect2(w - sw - 5, y + 3, sw - 2, 9), Pal.SOOT)
				draw_string(f, Vector2(w - sw + 1, y + 3 + PixelFont.ASCENT), "DONE", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.RED)
			elif pinned:
				draw_string(f, Vector2(w - 39, y + 3 + PixelFont.ASCENT), "PINNED", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)
			draw_rect(Rect2(0, y + ROW - 1, w, 1), Pal.GUNMETAL)
			y += ROW

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
			var i := int(e.position.y / ROW)
			if i >= 0 and i < Game.GOALS.size():
				picked.emit(Game.GOALS[i])
			accept_event()
