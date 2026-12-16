class_name DispatchSlip
extends Control
## The one-time dispatch: a stamped paper slip at the top of whichever
## counter you open into, saying what happened since you last looked
## ("ARRIVED · KETTLE REACH  Bucket of Bolts +38 CR"). Tap to dismiss; the
## game marks it seen.

signal dismissed

const H := 23

var info := {}
var h := H

func _init(d := {}) -> void:
	info = d
	if not d.get("ship", {}).is_empty():
		h = H + (10 if d.get("items", []).is_empty() else 20)
	custom_minimum_size = Vector2(0, h)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
	var w := int(size.x)
	var f := PixelFont.get_font()
	draw_rect(Rect2(1, 1, w - 1, h - 1), Pal.VOID)
	draw_rect(Rect2(0, 0, w - 1, h - 1), Pal.BONE)
	draw_rect(Rect2(0, 0, w - 1, 1), Pal.CREAM)
	# torn right edge
	for y in range(0, h - 1, 3):
		draw_rect(Rect2(w - 2, y, 1, 1), Pal.VOID)
	# the stamp
	var head: String = info.get("headline", "")
	var hw := int(f.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x) + 6
	draw_rect(Rect2(3, 2, hw, 11), Pal.RED)
	draw_rect(Rect2(4, 3, hw - 2, 9), Pal.BONE)
	draw_string(f, Vector2(6, 4 + PixelFont.ASCENT), head, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.RED)
	for p in [Vector2(3, 7), Vector2(hw + 2, 4), Vector2(hw / 2 + 3, 12)]:
		draw_rect(Rect2(p, Vector2(1, 1)), Pal.BONE)
	# what came in, typed
	var parts := []
	for it in info.get("items", []).slice(0, 2):
		parts.append("%s %s" % [it[0], ("+%d CR" % it[1]) if it[1] > 0 else ("%d CR" % it[1] if it[1] < 0 else "")])
	var line := "  ".join(parts).strip_edges()
	var run: Dictionary = info.get("ship", {})
	if not run.is_empty():
		# your ship while you were away (docs/ownership, "the dispatch")
		var y := 14 if line == "" else 24
		draw_string(f, Vector2(4, y + PixelFont.ASCENT), "%s: %d crossing%s, %s%s" % [run.name, int(run.trips), "" if int(run.trips) == 1 else "s",
			"+" if int(run.net) >= 0 else "", Fmt.cr(int(run.net))], HORIZONTAL_ALIGNMENT_LEFT, w - 24, PixelFont.SIZE, Pal.SOOT)
		draw_string(f, Vector2(4, y + 10 + PixelFont.ASCENT), "Sold %s, spent %s" % [Fmt.cr(int(run.sold)).trim_suffix(" CR"),
			Fmt.cr(int(run.spent)).trim_suffix(" CR")], HORIZONTAL_ALIGNMENT_LEFT, w - 24, PixelFont.SIZE, Pal.STEEL)
	draw_string(f, Vector2(4, 14 + PixelFont.ASCENT), line, HORIZONTAL_ALIGNMENT_LEFT, w - 24, PixelFont.SIZE, Pal.SOOT)
	draw_string(f, Vector2(w - 17, 14 + PixelFont.ASCENT), "OK", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.STEEL)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
		tap()
		accept_event()

func tap() -> void:
	Game.mark_seen()
	dismissed.emit()
