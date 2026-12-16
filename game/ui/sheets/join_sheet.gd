class_name JoinSheet
extends Sheet
## The terms before you join a ship underway: where she's bound, how long
## she's in space, the berth asked, shift pay and the berth wage. You
## teleport aboard the moment you agree and stand down her robot.

signal joined

var pick := {}

func _init(p := {}) -> void:
	pick = p
	panel = true
	panel_h = 92
	close_text = "NOT NOW"

func build_body(a: Rect2) -> void:
	title = "JOIN SHIP"
	var sh: Dictionary = World.SHIPS[pick.ship]
	var b := RowsBoard.new()
	b.position = a.position
	b.size = Vector2(a.size.x, 50)
	b.set_rows([
		{"title": sh.name, "line": "Underway to %s. %s in space" % [World.port_name(pick.to), Fmt.dur(int(pick.left))], "right": ShipInfo.model(pick.ship).name, "right_colour": Pal.HAZE},
		{"title": "Open berth: %s" % World.STATIONS[pick.station].name, "right": "grade %d" % int(pick.grade), "right_colour": Pal.HAZE, "colour": Pal.MIST},
		{"title": "She's yours: no pay" if Game.is_mine(pick.ship) else "Shift ~%d CR, wage ~%d CR" % [int(pick.pay), int(pick.wage)], "colour": Pal.GOLD},
	])
	add_child(b)
	var go := PixelButton.new("TELEPORT ABOARD · %s" % ("HER PURSE PAYS" if Game.is_mine(pick.ship) else "OWNER PAYS"), "primary")
	go.position = Vector2(a.position.x, a.position.y + 53)
	go.size = Vector2(a.size.x, 17)
	go.pressed.connect(_join)
	add_child(go)
	text("Her purse keeps what you save her." if Game.is_mine(pick.ship) else "Fare for the rest of the leg, paid when she docks.", Vector2(a.position.x + 2, a.position.y + 72), a.size.x, Pal.HAZE)

func _join() -> void:
	if not Game.work_still_good(pick):
		close_sheet()
		return
	var r := Game.join_underway(pick.ship, int(pick.voyage), pick.station)
	if r.ok:
		joined.emit()
		Router.go_station(pick.station, {"kind": "aboard", "ship": pick.ship}, true)
	else:
		close_sheet()
