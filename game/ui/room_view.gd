class_name RoomView
extends Control
## An illustrated room (art direction v2): a fixed-size painting anchored to
## the bottom of this control, a quiet ceiling continuing above it on taller
## phones, the player's microsprite standing at the room's work spot, and
## optional "power": the room steps from its dark to its lit painting in
## bands as the work restores it (the room reacts to the puzzle).

const ART := "res://art/rooms/%s.png"
## The default scene height: every illustrated room starts at the very top
## of the screen and runs this far down; the screen's controls fill the
## rest. (Electrical's room is whatever sits above its 256 px machine.)
const SCENE_H := 128

var room := "workshop"
var foot := Vector2i(150, 58)      # player's feet, in painting coordinates
var look := {}
var power := 1.0:
	set(v):
		power = clampf(v, 0.0, 1.0)
		queue_redraw()
var caption := ""
var caption_right := ""
var placeholder_h := 64
var _dark: Texture2D
var _lit: Texture2D
var _me: SpriteView
var _extras: Array = []           # [SpriteView, foot]
var stack: Array = []              # paintings stacked above, bottom first
var _anim := {}                    # optional ambient loop (e.g. the fan)
var _anim_tex: Texture2D
var _t := 0.0
var _above: Array = []

func setup(room_name: String, foot_pos: Vector2i, player_look: Dictionary) -> void:
	room = room_name
	foot = foot_pos
	look = player_look
	_dark = _load(room + "_dark")
	_lit = _load(room + "_lit")
	if _lit == null:
		_lit = _load(room)
	if _dark == null:
		_dark = _lit
	var aj := "res://art/rooms/%s_anim.json" % room
	if FileAccess.file_exists(aj):
		var j = JSON.parse_string(FileAccess.get_file_as_string(aj))
		if j is Dictionary:
			_anim = j
			_anim_tex = _load(room + "_anim")
	for n in stack:
		var t := _load(n)
		if t:
			_above.append(t)
	if not look.is_empty():
		_me = SpriteView.new(look, 1)
		_me.size = Vector2(Microsprite.W, Microsprite.H)
		add_child(_me)
	resized.connect(_place)
	_place()

func _load(n: String) -> Texture2D:
	var p := ART % n
	if ResourceLoader.exists(p):
		return load(p)
	return null

func art_height() -> int:
	return _lit.get_height() if _lit else placeholder_h

func art_width() -> int:
	return _lit.get_width() if _lit else 180

## Top-left of the main painting: centred, bottom-anchored. Paintings are
## wider than any phone (216) so they bleed off both edges.
func _origin() -> Vector2i:
	return Vector2i(floori((size.x - art_width()) / 2.0), int(size.y) - art_height())

## Another person standing in the room (NPC crew, passers-by).
func add_figure(at: Vector2i, figure_look: Dictionary) -> void:
	var v := SpriteView.new(figure_look, 1)
	v.size = Vector2(Microsprite.W, Microsprite.H)
	add_child(v)
	if _me:
		move_child(v, _me.get_index())   # the player stays in front
	_extras.append([v, at])
	_place()

## Positions given in the 180-wide design frame (feet, figures) sit in the
## middle of a wider painting.
func _pad() -> int:
	return (art_width() - 180) / 2

func _place() -> void:
	var o := _origin() + Vector2i(_pad(), 0)
	if _me:
		_me.position = Vector2(o.x + foot.x - Microsprite.W / 2, o.y + foot.y - Microsprite.H)
	for e in _extras:
		e[0].position = Vector2(o.x + e[1].x - Microsprite.W / 2, o.y + e[1].y - Microsprite.H)
	queue_redraw()

func _process(d: float) -> void:
	if _anim_tex and power >= 0.5:
		var before := _frame()
		_t += d
		if _frame() != before:
			queue_redraw()

func _frame() -> int:
	return int(_t * 1000.0 / float(_anim.get("frame_ms", 120))) % _anim.frames_xywh.size()

func _draw() -> void:
	var o := _origin()
	# paintings stacked above (decks, the hull), as far as the phone shows
	for t in _above:
		if o.y <= 0:
			break
		o = Vector2i(floori((size.x - t.get_width()) / 2.0), o.y - t.get_height())
		draw_texture(t, o)
	o = _origin()
	var top := o.y
	for t in _above:
		top -= t.get_height()
	# above that: the ceiling (or space), dark and quiet, a pipe or two
	if top > 0 and _above.is_empty():
		draw_rect(Rect2(0, 0, size.x, o.y), Pal.VOID)
		var y := o.y - 1
		draw_rect(Rect2(0, y - 5, size.x, 1), Pal.SOOT)
		draw_rect(Rect2(0, y - 4, size.x, 3), Pal.NIGHT)
		draw_rect(Rect2(0, y - 4, size.x, 1), Pal.DUSK)
		for x in range(14, int(size.x), 40):
			draw_rect(Rect2(x, 0, 2, y - 5), Pal.NIGHT)
			draw_rect(Rect2(x, 0, 1, y - 5), Pal.SOOT)
	if top > 0 and not _above.is_empty():
		draw_rect(Rect2(0, 0, size.x, top), Pal.VOID)
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for i in int(size.x * top / 90):
			draw_rect(Rect2(rng.randi_range(0, int(size.x) - 1), rng.randi_range(0, top - 1), 1, 1), Pal.STEEL if i % 5 else Pal.MIST)
	if _lit == null:
		draw_rect(Rect2(0, o.y, size.x, placeholder_h), Pal.NIGHT)
	elif _dark == _lit or power >= 1.0:
		draw_texture(_lit, o)
	elif power <= 0.0:
		draw_texture(_dark, o)
	else:
		# lit painting wipes in from the lamp outward, in 8px vertical bands
		draw_texture(_dark, o)
		var w := _lit.get_width()
		var bands := ceili(w / 8.0)
		var n := roundi(power * bands)
		var order := _band_order(bands)
		for i in n:
			var b: int = order[i]
			var r := Rect2(b * 8, 0, mini(8, w - b * 8), _lit.get_height())
			draw_texture_rect_region(_lit, Rect2(Vector2(o) + r.position, r.size), r)
	if _anim_tex and power >= 0.5 and _lit:
		var fr: Array = _anim.frames_xywh[_frame()]
		var dst: Array = _anim.destination_xy
		draw_texture_rect_region(_anim_tex, Rect2(o.x + dst[0], o.y + dst[1], fr[2], fr[3]), Rect2(fr[0], fr[1], fr[2], fr[3]))
	# captions sit inside the safe area, clear of the notch and corners
	var sa := Safe.insets(self)
	var cy: int = sa.top
	if caption != "":
		var hf := HeadingFont.get_font()
		draw_string(hf, Vector2(6, cy + 4 + HeadingFont.ASCENT), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.VOID)
		draw_string(hf, Vector2(5, cy + 3 + HeadingFont.ASCENT), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.CREAM)
	if caption_right != "":
		var f := PixelFont.get_font()
		var rw := f.get_string_size(caption_right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		draw_string(f, Vector2(size.x - 4 - rw, cy + 6 + PixelFont.ASCENT), caption_right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.VOID)
		draw_string(f, Vector2(size.x - 5 - rw, cy + 5 + PixelFont.ASCENT), caption_right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)

## Bands nearest the player's work spot light first.
func _band_order(bands: int) -> Array:
	var c := (foot.x + _pad()) / 8
	var out := range(bands)
	out.sort_custom(func(a, b): return absi(a - c) < absi(b - c))
	return out
