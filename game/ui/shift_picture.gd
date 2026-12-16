class_name ShiftPicture
extends Control
## The picture above a duty station's machine, aboard (Tim, 15 Dec). Your
## character walks to the station first, room by room as on DECK (the walk
## is Aboard's, so it carries on wherever it had got to), and the station's
## own room takes over once they're in it; the work never waits for the
## walk. Tapping the picture steps through NAV, SHIP and DECK; SHIP shows
## the deck you're on and doesn't lift decks here. A small chip in the
## corner says which view it is. Dockside there's none of this: attach
## returns null and the screen's room is all there is.

const VIEWS := ["nav", "ship", "deck"]

## The screen's own room: the station's, with the work going on in it.
var room: RoomView
var outside: ShipView
## The room you're passing through on the way, while you're not there yet.
var walker: RoomView
var view := "deck"
var _ship := ""
var _voyage := 0
var _dest := ""
var _work_x := 100.0
var _crew: Array = []
var _walker_room := ""
var _arrived := false
var _t := 0.0
var _chip: Control

## Put the picture over a duty screen's room, aboard. station is the duty
## (electrical, engine, ...); teleport puts you at it already.
static func attach(screen: Control, station_room: RoomView, ctx: Dictionary, station: String, teleport := false) -> ShiftPicture:
	if ctx.get("kind", "") != "aboard":
		return null
	var p := ShiftPicture.new()
	p.room = station_room
	p.position = station_room.position
	p.size = station_room.size
	p._ship = String(ctx.ship)
	p._voyage = int(Game.location().get("voyage", 0))
	p._dest = String(Aboard.STATION_ROOM.get(station, "workshop"))
	p._work_x = float(station_room.foot.x)
	screen.add_child(p)
	screen.move_child(p, station_room.get_index() + 1)
	p._start(teleport)
	return p

func _start(teleport: bool) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	if teleport:
		Aboard.stand_at(_ship, _voyage, _dest, _work_x)
	else:
		Aboard.board_ship(_ship, _voyage)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--picture="):
			view = a.trim_prefix("--picture=")   # dev: open on a view
	_crew = Game.crew_for(_ship, _voyage)
	Aboard.put_robots(room, _dest, _crew, Game.cargo_left(_ship, _voyage) > 0)
	outside = ShipView.new()
	outside.size = size
	outside.set_ship_model(_ship)
	add_child(outside)
	outside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outside.follow(_ship, _voyage, _crew)
	_chip = Control.new()
	_chip.size = size
	_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip.draw.connect(_draw_chip)
	add_child(_chip)
	_step(0.0)
	_show()

func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) \
			or (e is InputEventScreenTouch and e.pressed):
		accept_event()
		view = VIEWS[(VIEWS.find(view) + 1) % VIEWS.size()]
		_show()

func _process(d: float) -> void:
	_step(d)
	_t += d
	if _t > 0.5:
		_t = 0.0
		_crew = Game.crew_for(_ship, _voyage)
		outside.follow(_ship, _voyage, _crew)

func _step(d: float) -> void:
	if _arrived:
		return
	var st := Aboard.step_walk(d, _dest, _work_x)
	outside.you_room = st.room
	outside.pin_layer = 1 if st.room == "helm" else 2   # bridge deck, else main
	if st.room == _dest:
		if walker:
			walker.queue_free()
			walker = null
			_walker_room = ""
			_show()
		if st.moving:
			room.move_player(Vector2i(roundi(st.x), room.foot.y), "walk", st.dir)
		else:
			room.move_player(Vector2i(roundi(st.x), room.foot.y), "work", 1)
			_arrived = true
		return
	if st.room != _walker_room:
		_make_walker(st.room)
	walker.move_player(Vector2i(roundi(st.x), 91), "walk", st.dir)

## The DECK painting of a room on the way, with its robots at work.
func _make_walker(id: String) -> void:
	if walker:
		walker.queue_free()
	_walker_room = id
	walker = Aboard.deck_room(self, id, size, Vector2i(roundi(float(Aboard.walk.get("x", 100.0))), 91), Game.profile().get("look", {}))
	move_child(walker, 0)
	walker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	walker.caption = Aboard.ROOM_NAMES.get(id, "")
	walker.caption_plate = true
	walker.caption_top = room.caption_top
	Aboard.put_robots(walker, id, _crew, Game.cargo_left(_ship, _voyage) > 0)
	_show()

func _show() -> void:
	var deck := view == "deck"
	room.visible = deck and walker == null
	if walker:
		walker.visible = deck
	outside.visible = not deck
	if not deck:
		outside.mode = view
	_chip.queue_redraw()

## NAV SHIP DECK in the bottom right corner, the one showing lit.
func _draw_chip() -> void:
	var f := PixelFont.get_font()
	var words := []
	var w := 3
	for v in VIEWS:
		var s: String = v.to_upper()
		var sw := int(f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x)
		words.append([s, sw, v == view])
		w += sw + 4
	var h := PixelFont.ASCENT + 5
	var x0 := int(size.x) - w - 2
	var y0 := int(size.y) - h - 2
	_chip.draw_rect(Rect2(x0, y0, w, h), Pal.VOID)
	var x := x0 + 3
	for wd in words:
		_chip.draw_string(f, Vector2(x, y0 + 2 + PixelFont.ASCENT), wd[0], HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE, Pal.GOLD if wd[2] else Pal.SLATE)
		x += wd[1] + 4
