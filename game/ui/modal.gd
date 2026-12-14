class_name Modal
extends Control
## The game's one modal: an ornate brass frame (a 9-slice hand-drawn by Astra,
## tools/art_src/ui/modal) centred over the dimmed screen, with a crest on
## the top edge that can carry a short word. Used for help, unlock cards and
## confirmations. Tap outside the frame to close (when `dismissible`).
##
## Sizes snap so the frame's edges tile whole: 24 + 8k on each axis.
## Put content in `body` (a Control filling the frame's inside).

signal closed

const SRC := 48          # the 9-slice source is 48x48
const M := 12            # corner size; content starts here
const PERIOD := 8        # edges and ground tile with this period
const FRAME_PATH := "res://art/ui/modal_frame.png"
const CREST_PATH := "res://art/ui/modal_crest.png"
# where the crest's plaque is inside crest.png, and where the crest sits:
# its centre on the frame's centre, `CREST_Y` px above the frame's top
const PLAQUE := Rect2i(9, 5, 30, 8)
const CREST_Y := -4

var box_size := Vector2i(168, 232)
var crest_text := ""
var dismissible := true
var pause_tree := false      # freeze the game behind (help mid-shift)
var dim := 0.72
var body: Control

static var _frame: Texture2D
static var _crest: Texture2D

func _init(sz := Vector2i(168, 232), crest := "") -> void:
	box_size = Vector2i(snap(sz.x), snap(sz.y))
	crest_text = crest
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	body = Control.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)

static func snap(v: int) -> int:
	return 2 * M + maxi(1, roundi((v - 2 * M) / float(PERIOD))) * PERIOD

static func frame_tex() -> Texture2D:
	if _frame == null and ResourceLoader.exists(FRAME_PATH):
		_frame = load(FRAME_PATH)
	return _frame

static func crest_tex() -> Texture2D:
	if _crest == null and ResourceLoader.exists(CREST_PATH):
		_crest = load(CREST_PATH)
	return _crest

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layout()
	if pause_tree:
		get_tree().paused = true

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and body:
		_layout()

func _layout() -> void:
	var b := box()
	body.position = Vector2(b.position + Vector2i(M, M))
	body.size = Vector2(b.size - Vector2i(2 * M, 2 * M))

## The frame, in this control's coordinates: centred in the phone's safe
## area, and never taller or wider than the screen (so its button can't
## fall off the bottom).
func box() -> Rect2i:
	var vp := size if size.x > 0 else get_viewport_rect().size
	var sa := Safe.insets(self) if is_inside_tree() else {"top": 0, "bottom": 0}
	var top := int(sa.top) + 6           # room for the crest above the frame
	var room := Vector2i(int(vp.x) - 4, int(vp.y) - top - int(sa.bottom) - 4)
	var sz := box_size
	if sz.x > room.x:
		sz.x = fit(room.x)
	if sz.y > room.y:
		sz.y = fit(room.y)
	return Rect2i(Vector2i(floori((vp.x - sz.x) / 2.0), top + floori((room.y - sz.y) / 2.0)), sz)

## The largest frame size (24 + 8k) that fits in v.
static func fit(v: int) -> int:
	return 2 * M + maxi(1, floori((v - 2 * M) / float(PERIOD))) * PERIOD

## The inside of the frame, where content goes.
func inner() -> Rect2i:
	return box().grow(-M)

func close() -> void:
	if pause_tree and is_inside_tree():
		get_tree().paused = false
	closed.emit()
	queue_free()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
		if not Rect2(box()).has_point(e.position):
			if dismissible:
				close()
		else:
			tapped_inside(e.position)
		accept_event()

## Subclasses: a tap inside the frame (not on a button).
func tapped_inside(_p: Vector2) -> void:
	pass

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Pal.VOID, dim))
	var b := box()
	var tex := frame_tex()
	if tex:
		draw_nine(self, tex, b)
	else:
		_fallback(b)
	if crest_text != "":
		_crest_draw(b)

## Draw the 9-slice frame into rect r (sizes 24 + 8k) on any canvas item.
static func draw_nine(ci: CanvasItem, tex: Texture2D, r: Rect2i) -> void:
	var x0 := r.position.x
	var y0 := r.position.y
	var x1 := r.end.x - M
	var y1 := r.end.y - M
	var S := SRC - M
	# ground
	var y := y0 + M
	while y < y1:
		var hh := mini(PERIOD, y1 - y)
		var x := x0 + M
		while x < x1:
			var ww := mini(PERIOD, x1 - x)
			ci.draw_texture_rect_region(tex, Rect2(x, y, ww, hh), Rect2(M + (x - x0 - M) % (PERIOD * 3), M + (y - y0 - M) % (PERIOD * 3), ww, hh))
			x += ww
		y += hh
	# edges
	var k := 0
	var x := x0 + M
	while x < x1:
		var ww := mini(PERIOD, x1 - x)
		var sx := M + (k % 3) * PERIOD
		ci.draw_texture_rect_region(tex, Rect2(x, y0, ww, M), Rect2(sx, 0, ww, M))
		ci.draw_texture_rect_region(tex, Rect2(x, y1, ww, M), Rect2(sx, S, ww, M))
		x += ww
		k += 1
	k = 0
	y = y0 + M
	while y < y1:
		var hh := mini(PERIOD, y1 - y)
		var sy := M + (k % 3) * PERIOD
		ci.draw_texture_rect_region(tex, Rect2(x0, y, M, hh), Rect2(0, sy, M, hh))
		ci.draw_texture_rect_region(tex, Rect2(x1, y, M, hh), Rect2(S, sy, M, hh))
		y += hh
		k += 1
	# corners
	ci.draw_texture_rect_region(tex, Rect2(x0, y0, M, M), Rect2(0, 0, M, M))
	ci.draw_texture_rect_region(tex, Rect2(x1, y0, M, M), Rect2(S, 0, M, M))
	ci.draw_texture_rect_region(tex, Rect2(x0, y1, M, M), Rect2(0, S, M, M))
	ci.draw_texture_rect_region(tex, Rect2(x1, y1, M, M), Rect2(S, S, M, M))

func _crest_draw(b: Rect2i) -> void:
	var hf := HeadingFont.get_font()
	var tw := int(hf.get_string_size(crest_text, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x)
	var cx := b.position.x + b.size.x / 2
	var plaque: Rect2i
	var tex := crest_tex()
	if tex:
		var cp := Vector2i(cx - int(tex.get_width()) / 2, b.position.y + CREST_Y)
		# a word longer than the plaque: stretch the plaque's middle sideways
		var extra := maxi(0, tw + 6 - PLAQUE.size.x)
		if extra == 0:
			draw_texture(tex, cp)
		else:
			var half := int(tex.get_width()) / 2
			var l := extra / 2
			draw_texture_rect_region(tex, Rect2(cp.x - l, cp.y, half, tex.get_height()), Rect2(0, 0, half, tex.get_height()))
			draw_texture_rect_region(tex, Rect2(cp.x + half + (extra - l), cp.y, tex.get_width() - half, tex.get_height()), Rect2(half, 0, tex.get_width() - half, tex.get_height()))
			var mid := Rect2i(cp.x - l + half, cp.y, extra, tex.get_height())
			for xx in range(mid.position.x, mid.end.x):
				draw_texture_rect_region(tex, Rect2(xx, cp.y, 1, tex.get_height()), Rect2(half, 0, 1, tex.get_height()))
			cp.x -= l
			plaque = Rect2i(cp + PLAQUE.position, PLAQUE.size + Vector2i(extra, 0))
		if extra == 0:
			plaque = Rect2i(cp + PLAQUE.position, PLAQUE.size)
	else:
		plaque = Rect2i(cx - (tw + 10) / 2, b.position.y - 4, tw + 10, 13)
		draw_rect(Rect2(plaque.grow(1)), Pal.VOID)
		draw_rect(Rect2(plaque), Pal.BRASS)
		draw_rect(Rect2(plaque.grow(-1)), Pal.NIGHT)
	var tx := plaque.position.x + (plaque.size.x - tw) / 2
	var ty := plaque.position.y + (plaque.size.y - HeadingFont.ASCENT) / 2
	draw_string(hf, Vector2(tx, ty + HeadingFont.ASCENT), crest_text, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.CREAM)

## Until the hand-drawn frame lands: plain brass bands.
func _fallback(r: Rect2i) -> void:
	draw_rect(Rect2(r.grow(1)), Pal.VOID)
	draw_rect(Rect2(r), Pal.BRASS)
	draw_rect(Rect2(r.grow(-1)), Pal.GOLD)
	draw_rect(Rect2(r.grow(-2)), Pal.RUST)
	draw_rect(Rect2(r.grow(-3)), Pal.NIGHT)
