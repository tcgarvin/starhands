class_name RoomView
extends Control
## An illustrated room (art direction v3, "depth"): a fixed-size painting
## anchored to the bottom of this control, more paintings stacked above it
## (decks, the hull) or a quiet ceiling on taller phones, the player and
## other crew (Crew, 30 px people) standing on the floor with a contact
## shadow, an optional foreground layer (<room>_fg.png) drawn over the
## people, and optional "power": the room steps from its dark to its lit
## painting in bands as the work restores it (the room reacts to the puzzle).

const ART := "res://art/rooms/%s.png"
## The default scene height: every illustrated room starts at the very top
## of the screen and runs this far down; the screen's controls fill the
## rest. (Electrical's room is whatever sits above its 256 px machine.)
## v3: 176, so 30 px people have room to stand under a ceiling.
const SCENE_H := 176

var room := "workshop"
var foot := Vector2i(131, 91)      # player's feet: x in the 180 design frame, y in the painting
var look := {}
var power := 1.0:
	set(v):
		power = clampf(v, 0.0, 1.0)
		if motion:
			motion.state["powered"] = power >= 0.5
		_dim_people()
		queue_redraw()
var caption := ""
var caption_right := ""
## Dark plates behind the captions, for busy paintings.
var caption_plate := false
## Extra room above the captions (a status strip over the picture).
var caption_top := 0
var plate_extra := 0      # widen the right plate (room for the goal ticket)
var right_inset := 0      # keep the right plate clear of the corner (the menu gear)
var placeholder_h := 64
## Pixels kept clear under the painting (a venue's button band, when the
## painting doesn't reserve its own).
var floor_gap := 0
var _dark: Texture2D
var _lit: Texture2D
var _me: SpriteView
var _extras: Array = []           # [SpriteView, foot]
var _fg: Texture2D
var _fg_layer: Control
var _shade: Image                  # the lit painting, read back for contact shadows
var _shade_dark: Image
## The player's pose: "idle", "work" (reaching to a panel) or "walk".
var action := "idle"
var facing := 1
var stack: Array = []              # paintings stacked above, bottom first (names in art/rooms, or res:// paths)
## The painting's moving parts (Motion: steam, the fan, lamps), if it has any.
var motion: Motion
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
	motion = Motion.for_painting(room)
	_fg = _load(room + "_fg")
	_finish_setup()

## A room from a painting already in hand (venue paintings, placeholders).
func setup_texture(tex: Texture2D, foot_pos: Vector2i, player_look: Dictionary) -> void:
	room = ""
	foot = foot_pos
	look = player_look
	_lit = tex
	_dark = tex
	motion = Motion.for_painting(painting_key(tex.resource_path) if tex else "")
	_finish_setup()

func _finish_setup() -> void:
	if _lit:
		_shade = _lit.get_image()
	if _dark:
		_shade_dark = _dark.get_image()
	for n in stack:
		var t := _load(n)
		if t:
			_above.append(t)
	if not look.is_empty():
		_me = SpriteView.new(look, 1)
		_me.size = Vector2(Crew.W, Crew.H)
		_me.action = action
		_me.facing = facing
		add_child(_me)
	if motion:
		motion.state["powered"] = power >= 0.5
		motion.tick()
	if _fg or (motion and motion.has_layer("front")):
		_fg_layer = Control.new()
		_fg_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fg_layer.draw.connect(_draw_front)
		add_child(_fg_layer)
	resized.connect(_place)
	_place()
	_dim_people()

## A painting's name for its sidecars: its path under art/rooms or
## art/ships or art/space, without the extension (brassmoor_noodles,
## dray/deck_helm, port_kettle).
static func painting_key(path: String) -> String:
	for pre in ["res://art/rooms/", "res://art/ships/", "res://art/space/"]:
		if path.begins_with(pre):
			return path.trim_prefix(pre).get_basename()
	return ""

## Scene facts the painting's moving parts may react to (Motion), e.g.
## set_state("mining", true). "powered" follows the room's power.
func set_state(key: String, value) -> void:
	if motion:
		motion.state[key] = value
		_tick_motion()

func _draw_front() -> void:
	if _fg:
		_fg_layer.draw_texture(_fg, Vector2(_origin()))
	if motion:
		motion.draw(_fg_layer, _origin(), "front")

func _tick_motion() -> void:
	if motion and motion.tick():
		queue_redraw()
		if _fg_layer:
			_fg_layer.queue_redraw()

func _load(n: String) -> Texture2D:
	var p := n if n.begins_with("res://") else ART % n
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
	return Vector2i(floori((size.x - art_width()) / 2.0), int(size.y) - floor_gap - art_height())

## Top-left of the painting, for layers drawn over it (specks).
func origin() -> Vector2i:
	return _origin()

## Another person standing in the room (NPC crew, passers-by). Feet as
## for the player; facing 1 is right, -1 left.
func add_figure(at: Vector2i, figure_look: Dictionary, face := 1, act := "idle") -> SpriteView:
	var v := SpriteView.new(figure_look, 1)
	v.size = Vector2(Crew.W, Crew.H)
	v.facing = face
	v.action = act
	add_child(v)
	if _me:
		move_child(v, _me.get_index())   # the player stays in front
	_extras.append([v, at])
	_place()
	_dim_people()
	return v

## Move the player (feet as for setup) and set their pose and facing.
func move_player(at: Vector2i, act := "idle", face := 1) -> void:
	foot = at
	action = act
	facing = face
	if _me:
		_me.action = act
		_me.facing = face
	_place()

## A room you're looking in on from afar: you're not in it.
func hide_player() -> void:
	_me.visible = false

## Remove every figure added with add_figure (the player stays).
func clear_figures() -> void:
	for e in _extras:
		e[0].queue_free()
	_extras.clear()
	queue_redraw()

## Positions given in the 180-wide design frame (feet, figures) sit in the
## middle of a wider painting.
func _pad() -> int:
	return (art_width() - 180) / 2

## People in the dark take the room's light: a step down until the room is
## half lit (the player stands by the lamp, so they light first).
func _dim_people() -> void:
	if _dark == _lit:
		return
	if _me:
		_me.dim = power < 0.25
	for e in _extras:
		e[0].dim = power < 0.5

func _place() -> void:
	var o := _origin() + Vector2i(_pad(), 0)
	if _me:
		_me.position = Vector2(o + foot - Crew.ANCHOR)
	for e in _extras:
		e[0].position = Vector2(o + Vector2i(e[1]) - Crew.ANCHOR)
	for c in get_children():
		if c is Specks:
			c.size = size
	if _fg_layer:
		_fg_layer.size = size
		move_child(_fg_layer, -1)
		_fg_layer.queue_redraw()
	queue_redraw()

func _process(d: float) -> void:
	if motion:
		Motion.advance(d)
	_tick_motion()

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
	if motion and _lit:
		motion.draw(self, o, "back")
	_draw_shadows()
	# captions sit inside the safe area, clear of the notch and corners
	var sa := Safe.insets(self)
	var cy: int = int(sa.top) + caption_top
	if caption != "":
		var hf := HeadingFont.get_font()
		if caption_plate:
			var cw := hf.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE).x
			draw_rect(Rect2(2, cy + 1, cw + 7, HeadingFont.ASCENT + 5), Pal.VOID)
		draw_string(hf, Vector2(6, cy + 4 + HeadingFont.ASCENT), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.VOID)
		draw_string(hf, Vector2(5, cy + 3 + HeadingFont.ASCENT), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, HeadingFont.SIZE, Pal.CREAM)
	if caption_right != "":
		var f := PixelFont.get_font()
		var rw := f.get_string_size(caption_right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x
		if caption_plate:
			draw_rect(Rect2(size.x - 8 - rw - plate_extra - right_inset, cy + 3, rw + 6 + plate_extra, PixelFont.ASCENT + 5), Pal.VOID)
		draw_string(f, Vector2(size.x - 4 - rw - right_inset, cy + 6 + PixelFont.ASCENT), caption_right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.VOID)
		draw_string(f, Vector2(size.x - 5 - rw - right_inset, cy + 5 + PixelFont.ASCENT), caption_right, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD)

## Bands nearest the player's work spot light first.
func _band_order(bands: int) -> Array:
	var c := (foot.x + _pad()) / 8
	var out := range(bands)
	out.sort_custom(func(a, b): return absi(a - c) < absi(b - c))
	return out

## Contact shadows (v3): a flattened 12x3 patch under each person's boots
## where the floor is a step darker. Reads the painting so it stays on the
## palette: each floor colour one ramp step darker (Pal.darker).
static var _by_colour := {}

func _draw_shadows() -> void:
	if _shade == null:
		return
	if _by_colour.is_empty():
		var t := Pal.table("darker")
		for c in t:
			_by_colour[c.to_html(false)] = t[c]
	var o := _origin()
	var lit := power >= 1.0 or _dark == _lit
	var feet := []
	if _me and _me.visible:
		feet.append(foot + Vector2i(_pad(), 0))
	for e in _extras:
		if e[0].visible:
			feet.append(Vector2i(e[0].position) + Crew.ANCHOR - o)
	var img := _shade if lit else _shade_dark
	for p0 in feet:
		for dy in range(-1, 2):
			var half := 7 if dy == 0 else 5
			for dx in range(-half, half):
				var p := Vector2i(p0) + Vector2i(dx, dy)
				if p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height():
					continue
				var src := img.get_pixelv(p).to_html(false)
				if _by_colour.has(src):
					draw_rect(Rect2(Vector2(o + p), Vector2.ONE), _by_colour[src])
