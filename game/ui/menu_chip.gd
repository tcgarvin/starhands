class_name MenuChip
extends Control
## The game menu's button (Tim, 16 Dec 2026): a small pixel gear in a dark
## chip at the right end of the top row, in the same corner on every port
## and aboard screen. It sits over the painting, never in it. Not shown
## mid-shift, where LEAVE holds that corner. Lights orange while the menu
## is open.

const SIZE := 12
## What a header row's right plate leaves for the chip: the chip and a gap.
const INSET := SIZE + 2
const GEAR := [
	"...g.g...",
	".g.ggb.b.",
	"..cggbb..",
	"gcg...bbr",
	"..g...b..",
	"gcg...bbr",
	"..gbbbb..",
	".b.bbr.r.",
	"...b.r...",
]

var lit := false
var _down := false

## Put the chip in `screen`'s top-right corner, its top at y.
static func attach(screen: Control, y: float) -> MenuChip:
	var c := MenuChip.new()
	c.size = Vector2(SIZE, SIZE)
	c.position = Vector2(screen.get_viewport_rect().size.x - SIZE - 2, y)
	screen.add_child(c)
	# dev: open the menu at once (snapshots): --menu[=help|settings|credits]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--menu"):
			c.call_deferred("open", a.get_slice("=", 1) if "=" in a else "main")
	return c

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_down = true
		elif _down:
			_down = false
			if Rect2(Vector2.ZERO, size).grow(6).has_point(e.position):
				open()
		queue_redraw()
		accept_event()

## A fingertip is bigger than 12 px: take taps a little around the chip.
func _has_point(p: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).grow(6).has_point(p)

func open(page := "main") -> void:
	var screen := get_parent()
	for c in screen.get_children():
		if c is GameMenu:
			c.close()     # the gear again: put the menu away
			return
	var m := GameMenu.new()
	m.closed.connect(func():
		lit = false
		queue_redraw())
	lit = true
	queue_redraw()
	screen.add_child(m)
	if page != "main":
		m.show_page(page)
	# keep the chip above the dimmed screen, lit, while its menu is open
	screen.move_child(self, -1)

func _draw() -> void:
	var on := lit or _down
	var face := Pal.ORANGE if on else Pal.VOID
	draw_rect(Rect2(1, 0, SIZE - 2, SIZE), face)
	draw_rect(Rect2(0, 1, SIZE, SIZE - 2), face)
	if not on:
		draw_rect(Rect2(1, 0, SIZE - 2, 1), Pal.NIGHT)
	var key := {"c": Pal.CREAM, "g": Pal.GOLD, "b": Pal.BRASS, "r": Pal.RUST}
	for j in GEAR.size():
		var row: String = GEAR[j]
		for i in row.length():
			var ch := row[i]
			if key.has(ch):
				draw_rect(Rect2(1 + i, 1 + j, 1, 1), Pal.VOID if on else key[ch])
