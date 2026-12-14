class_name UnlockCard
extends Control
## MOCK (14 Dec 2026, docs/unlocks/README.md): the unlock card. A big
## centred panel over the dimmed station: NEW stamp, station and grade, a
## headline, a live demo board playing the new thing with a ghost finger,
## one short line, one button. Not wired into play yet.

signal done

const PW := 164
const PH := 224

var station := "HELM"
var grade := 6
var headline := "PING"
var line := "Once a shift, tap fog to read it."
var demo: Control
var _t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var vp := get_viewport_rect().size
	var o := Vector2(floori((vp.x - PW) / 2.0), floori((vp.y - PH) / 2.0))
	if demo:
		add_child(demo)
		demo.position = o + Vector2(floori((PW - demo.size.x) / 2.0), 62)
	var b := PixelButton.new("START SHIFT", "primary")
	b.position = o + Vector2(14, PH - 26)
	b.size = Vector2(PW - 28, 16)
	b.pressed.connect(func(): done.emit())
	add_child(b)

func _process(d: float) -> void:
	_t += d
	queue_redraw()

func _draw() -> void:
	var vp := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp), Color(Pal.VOID, 0.72))
	var o := Vector2i(floori((vp.x - PW) / 2.0), floori((vp.y - PH) / 2.0))
	var r := Rect2i(o, Vector2i(PW, PH))
	# a brass-framed card
	draw_rect(Rect2(r.grow(1)), Pal.VOID)
	draw_rect(Rect2(r), Pal.BRASS)
	draw_rect(Rect2(r.grow(-1)), Pal.GOLD)
	draw_rect(Rect2(r.grow(-2)), Pal.RUST)
	draw_rect(Rect2(r.grow(-3)), Pal.NIGHT)
	var f := PixelFont.get_font()
	var hf := HeadingFont.get_font()
	var top := "%s  ·  GRADE %d" % [station, grade]
	_center(f, top, o.y + 8, Pal.HAZE, PixelFont.SIZE, PixelFont.ASCENT)
	# the NEW stamp, with a slow glint
	var sw := 40
	var sr := Rect2i(o.x + (PW - sw) / 2, o.y + 21, sw, 15)
	draw_rect(Rect2(sr), Pal.RED)
	draw_rect(Rect2(sr.grow(-1)), Pal.BONE)
	draw_rect(Rect2(sr.grow(-2)), Pal.RED)
	_center(hf, "NEW", sr.position.y + 3, Pal.BONE, HeadingFont.SIZE, HeadingFont.ASCENT)
	var gx := int(fmod(_t * 30.0, 160.0)) - 20
	if gx >= 0 and gx < sw - 4:
		draw_rect(Rect2(sr.position.x + 2 + gx, sr.position.y + 2, 1, sr.size.y - 4), Color(Pal.BONE, 0.6))
	_center(hf, headline, o.y + 44, Pal.CREAM, HeadingFont.SIZE, HeadingFont.ASCENT)
	# the line under the demo
	var ly := o.y + 62 + (int(demo.size.y) if demo else 110) + 8
	_center(f, line, ly, Pal.PALE, PixelFont.SIZE, PixelFont.ASCENT)

func _center(font: Font, t: String, y: int, c: Color, sz: int, asc: int) -> void:
	var vp := get_viewport_rect().size
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	draw_string(font, Vector2(floori((vp.x - w) / 2.0), y + asc), t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)
