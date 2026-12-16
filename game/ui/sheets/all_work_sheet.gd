class_name AllWorkSheet
extends Sheet
## Every kind of work at this port, opened by the Docks' WORK lever: the
## duty stations, each with how many ships want a hand and the best pay
## there (tap one for its shifts, dockside and underway), and the berths,
## with ships due in.

var stations: StationStrip
var board: RowsBoard

func _init() -> void:
	title = "ALL WORK"

func build_body(a: Rect2) -> void:
	stations = StationStrip.new()
	stations.position = a.position
	stations.size = Vector2(a.size.x, StationStrip.PLAQUE + 31)
	stations.picked.connect(func(st): StationSheet.open_on(self, st))
	add_child(stations)
	board = RowsBoard.new("BERTHS & ARRIVALS")
	board.position = a.position + Vector2(0, stations.size.y + 4)
	board.size = Vector2(a.size.x, a.size.y - stations.size.y - 4)
	board.row_tapped.connect(_sign)
	add_child(board)
	tick()

func tick() -> void:
	var port: String = Game.location().get("port", "")
	if port == "":
		return
	stations.subs = {}
	stations.sub_colours = {}
	stations.subs2 = {}
	stations.sub2_colours = {}
	var sum := Game.work_summary()
	for st in sum.stations:
		var n := int(sum.stations[st].count)
		stations.subs[st] = ("%d ships" % n if n != 1 else "1 ship") if n > 0 else "None now"
		stations.sub_colours[st] = Pal.GOLD if n > 0 else Pal.HAZE
		if n > 0:
			stations.subs2[st] = "~%d CR" % int(sum.stations[st].best_pay) if int(sum.stations[st].best_pay) > 0 else "yours"
			stations.sub2_colours[st] = Pal.CREAM
	stations.queue_redraw()
	board.set_rows(CounterRows.berths_and_arrivals(port, Game.now()))

func _sign(id: String) -> void:
	if not id.begins_with("berth:"):
		return
	var p := id.split(":")
	var r := Game.sign_berth(p[1], int(p[2]))
	if r.ok:
		Router.go("aboard")
	else:
		board.note = r.why
		board.queue_redraw()
