class_name NavBoard
extends CounterBoard
## NAV's counter under the route plate: the ship's orders (Tim, 14 Dec:
## "nav is about control"). Your own ship is yours to captain here (Tim,
## 16 Dec): set a course and cast off, stay in port, or hand her to a robot
## captain and take her back (IDLE MODE opens IdleSheet: what he sees, what
## he's decided, and when he takes over). Anyone else's shows her
## standing order and timetable, with the buttons locked: orders are the
## owner's or the captain's alone (Tim, 13 Dec).

## "course" (pick a port and cast off), "idle" (the idle mode screen) or
## "take" (stay in port, or take her back from the robot).
signal ordered(what: String)

var _course: PixelButton
var _hold: PixelButton
var _acts := ["", ""]

const ROWS := 4

func _init() -> void:
	custom_minimum_size = Vector2(0, 0)
	_course = PixelButton.new("CHANGE COURSE", "plain")
	_hold = PixelButton.new("HOLD IN PORT", "plain")
	for i in 2:
		var b: PixelButton = [_course, _hold][i]
		b.disabled = true
		b.pressed.connect(func(): if _acts[i] != "": ordered.emit(_acts[i]))
		add_child(b)
	custom_minimum_size = Vector2(0, _height())

## Anyone else's ship: no locked buttons, no footer (Tim, 16 Dec: save room).
func _height() -> int:
	var h := TITLE + 2 + LINE * 2 + 4 + LINE * ROWS + 4
	return h + 13 + 2 + LINE + 4 if _mine() else h

func _mine() -> bool:
	return ship != "" and Game.is_mine(ship)

func _ready() -> void:
	_fit()

## Buttons and height to suit whose ship she is.
func _fit() -> void:
	_course.visible = _mine()
	_hold.visible = _mine()
	custom_minimum_size = Vector2(0, _height())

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
	_label()

func refresh() -> void:
	_fit()
	_label()
	queue_redraw()

## What the two buttons do as she stands.
func _label() -> void:
	if ship == "" or not Game.is_mine(ship):
		return
	var c := Game.command(ship)
	var a := ["SET COURSE", "course", "primary"]
	var b := ["STANDING ORDERS", "idle"]
	if c.route:
		a = ["TAKE COMMAND", "take", "primary"]
	elif c.state == "loading":
		a = ["STAY IN PORT", "take", "plain"]
	elif c.state == "sea":
		a = ["SET COURSE", "", "primary"]
	_course.text = a[0]
	_course.variant = a[2]
	_hold.text = b[0]
	_acts = [a[1], b[1]]
	_course.disabled = a[1] == ""
	_hold.disabled = b[1] == ""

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
	var order := "Keep the timetable"
	var run := "The %s - %s run" % [World.port_name(sh.route[0]), World.port_name(sh.route[1])]
	var foot := ""
	if sh.has("via"):
		run = "Express: no stops between"
	if mine:
		var c := Game.command(ship)
		if c.route:
			order = "Trade where it pays"
			if c.state == "port":
				run = "Her purse is too light to sail" if c.broke else "Waiting: no lane pays today"
				if c.broke:
					foot = "Add funds on SHIP."
		elif c.state == "port":
			order = "Stay in port"
			run = "Trade on SHIP, then set a course."
			foot = "Her robot takes over %s after you leave." % IdleSheet.span(int(sh.idle_after)) if int(sh.idle_after) > 0 else ""
		elif c.state == "loading":
			order = "Make for %s" % World.port_name(c.to)
			run = "%d crates to move first" % int(c.crates) if int(c.crates) > 0 else "Casting off"
		else:
			order = "Make for %s" % World.port_name(c.to)
			run = "Then in port, for your orders"
	_text(order, 11, y, Pal.CREAM)
	y += LINE
	_text(run, 11, y, Pal.HAZE, w - 14)
	y += LINE + 4
	# the next stops on it
	var shown := 0
	for e in ([] if mine and World.waiting(ship, voyage, t) else ShipInfo.timetable(ship, voyage, ROWS + 2)):
		if e.t <= t or shown >= ROWS:
			continue
		var c := Pal.MIST if shown == 0 else Pal.HAZE
		draw_rect(Rect2(6, y + 3, 2, 2), Pal.GOLD if shown == 0 else Pal.STEEL)
		_text("%s %s" % [e.what, e.port], 11, y, c)
		_text_r("in " + Fmt.dur(e.t - t), w - 5, y, Pal.CREAM if shown == 0 else Pal.HAZE)
		y += LINE
		shown += 1
	# order buttons, then who may use them
	if foot != "":
		_text(foot, 5, _height() - LINE - 4, Pal.SLATE, w - 8)
