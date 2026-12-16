class_name NavBoard
extends CounterBoard
## NAV's counter under the route plate: the ship's orders (Tim, 14 Dec:
## "nav is about control"). The standing order, who gave it, the next stops
## on the timetable, and the order buttons. Orders are the owner's or the
## captain's alone (Tim, 13 Dec: no votes, no mutinies), and the captain is
## usually a robot keeping the timetable, so a hand sees the buttons locked.
## Changing course is a stub until the server can carry it.

## You may give orders (you own her, or captain her). Nobody can yet.
var can_order := false
var _course: PixelButton
var _hold: PixelButton

const ROWS := 4

func _init() -> void:
	custom_minimum_size = Vector2(0, 0)
	_course = PixelButton.new("CHANGE COURSE", "plain")
	_hold = PixelButton.new("HOLD IN PORT", "plain")
	for b in [_course, _hold]:
		b.disabled = true
		add_child(b)
	custom_minimum_size = Vector2(0, _height())

func _height() -> int:
	return TITLE + 2 + LINE * 2 + 4 + LINE * ROWS + 4 + 13 + 2 + LINE + 4

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_place()

func _place() -> void:
	var y := float(_height() - LINE - 4 - 13 - 2)
	var half := floorf((size.x - 10) / 2.0)
	_course.position = Vector2(4, y)
	_course.size = Vector2(half, 13)
	_hold.position = Vector2(6 + half, y)
	_hold.size = Vector2(size.x - 10 - half, 13)
	for b in [_course, _hold]:
		b.disabled = not can_order

func _draw() -> void:
	if ship == "":
		return
	var w := size.x
	var t := Game.now()
	var sh: Dictionary = World.SHIPS[ship]
	var y := _well(0, size.y, "ORDERS", "CAPT. %s" % ShipInfo.captain(ship))
	# the standing order
	_stamp(["#..", "##.", "###", "##.", "#.."], 5, int(y) + 1, Pal.GOLD)
	var mine := Game.is_mine(ship)
	_text("Trade where it pays" if mine else "Keep the timetable", 11, y, Pal.CREAM)
	y += LINE
	var run := "The %s - %s run" % [World.port_name(sh.route[0]), World.port_name(sh.route[1])]
	if sh.has("via"):
		run = "Express: no stops between"
	if mine and World.waiting(ship, voyage, t):
		run = "Waiting for a run that pays"
	_text(run, 11, y, Pal.HAZE, w - 14)
	y += LINE + 4
	# the next stops on it
	var shown := 0
	for e in ShipInfo.timetable(ship, voyage, ROWS + 2):
		if e.t <= t or shown >= ROWS:
			continue
		var c := Pal.MIST if shown == 0 else Pal.HAZE
		draw_rect(Rect2(6, y + 3, 2, 2), Pal.GOLD if shown == 0 else Pal.STEEL)
		_text("%s %s" % [e.what, e.port], 11, y, c)
		_text_r("in " + Fmt.dur(e.t - t), w - 5, y, Pal.CREAM if shown == 0 else Pal.HAZE)
		y += LINE
		shown += 1
	# order buttons, then who may use them
	var by := _height() - LINE - 4
	_text(("She changes lanes when hers won't pay." if mine else "Orders: her owner or captain only.") if not can_order else "Orders go to the captain.", 5, by, Pal.SLATE, w - 8)
