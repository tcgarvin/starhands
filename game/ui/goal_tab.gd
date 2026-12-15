class_name GoalTab
extends Control
## The pinned goal as a small paper ticket in the painting's top corner, next
## to your credits, on every venue: a punched ticket with the goal's progress
## as a brass fill, or a red DONE stamp. Tap it for the Goals sheet.

signal pressed

const W := 35
const H := 11

var progress := 0.0
var done := false

func _init() -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
	var f := PixelFont.get_font()
	# shadow, paper, the punched notch on each end
	draw_rect(Rect2(1, 1, W, H), Pal.VOID)
	draw_rect(Rect2(0, 0, W, H), Pal.BONE)
	draw_rect(Rect2(0, 0, W, 1), Pal.CREAM)
	draw_rect(Rect2(0, 4, 1, 3), Pal.VOID)
	draw_rect(Rect2(W - 1, 4, 1, 3), Pal.VOID)
	# a little pin flag at the left: this is the pinned one
	draw_rect(Rect2(3, 2, 1, 7), Pal.RUST)
	draw_rect(Rect2(4, 2, 3, 3), Pal.RED)
	if done:
		# a solid red stamp with the word knocked out in paper: the 7px caps
		# fill the ticket's height, so there's no room for an outline
		var dw := int(f.get_string_size("DONE", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
		draw_rect(Rect2(8, 1, dw + 2, 9), Pal.RED)
		draw_string(f, Vector2(9, 2 + PixelFont.ASCENT), "DONE", HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.BONE)
		return
	# progress as a typed percentage, with a brass underline that fills
	var pct := "%d%%" % floori(100 * clampf(progress, 0.0, 1.0))
	var tw := int(f.get_string_size(pct, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
	draw_string(f, Vector2(W - 3 - tw, 1 + PixelFont.ASCENT), pct, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.UMBER)
	var bw := W - 12
	draw_rect(Rect2(9, 9, bw, 1), Pal.PALE)
	draw_rect(Rect2(9, 9, roundi(bw * clampf(progress, 0.0, 1.0)), 1), Pal.BRASS)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
		pressed.emit()
		accept_event()
