class_name TugGoal
extends Control
## A slim savings strip with the silhouette of the tug you're saving for:
## the hull fills with brass, left to right, as the credits come in.

const TUG := [
	"..........##..............",
	"..........##.....####.....",
	".......########..#..#.....",
	".......#......#..####.....",
	"...#################......",
	"..####################....",
	".######################...",
	"########################..",
	".######################...",
	"..##..##..##..##..##.##...",
]

signal tapped

## Lit and tappable: you can buy her, or she's yours.
var lit := false
var fraction := 0.0
var text := ""
var sub := ""

func _init() -> void:
	custom_minimum_size = Vector2(0, 24)

func _draw() -> void:
	var w := int(size.x)
	draw_rect(Rect2(0, 0, w, 24), Pal.VOID)
	draw_rect(Rect2(1, 1, w - 2, 22), Pal.NIGHT)
	draw_rect(Rect2(1, 1, w - 2, 1), Pal.DUSK)
	if lit:
		draw_rect(Rect2(1, 1, w - 2, 22), Pal.BRASS, false, 1.0)
		for i in 3:
			draw_rect(Rect2(w - 8 + i, 9 + i, 1, 1), Pal.GOLD)
			draw_rect(Rect2(w - 8 + i, 13 - i, 1, 1), Pal.GOLD)
	var ox := 5
	var oy := 7
	var tw: int = TUG[0].length()
	var fill := roundi(clampf(fraction, 0.0, 1.0) * tw)
	for y in TUG.size():
		for x in tw:
			if TUG[y][x] == "#":
				var c := Pal.BRASS if x < fill else Pal.SLATE
				if y == 4 and x < fill:
					c = Pal.GOLD
				draw_rect(Rect2(ox + x, oy + y, 1, 1), c)
	var f := PixelFont.get_font()
	draw_string(f, Vector2(ox + tw + 5, 3 + PixelFont.ASCENT), text, HORIZONTAL_ALIGNMENT_LEFT, w - tw - 14, PixelFont.SIZE, Pal.PALE)
	draw_string(f, Vector2(ox + tw + 5, 13 + PixelFont.ASCENT), sub, HORIZONTAL_ALIGNMENT_LEFT, w - tw - 14, PixelFont.SIZE, Pal.HAZE if not lit else Pal.GOLD)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
		accept_event()
		tap()

func tap() -> void:
	tapped.emit()
