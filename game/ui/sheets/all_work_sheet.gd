class_name AllWorkSheet
extends Sheet
## Every kind of work at this port: the duty stations (tap one for its
## shifts, dockside and underway) and the berths, with ships due in.

var stations: StationStrip
var board: RowsBoard

func _init() -> void:
	title = "ALL WORK"

func build_body(a: Rect2) -> void:
	stations = StationStrip.new()
	stations.position = a.position
	stations.size = Vector2(a.size.x, StationStrip.PLAQUE + 22)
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
	for st in World.STATIONS:
		if not World.STATIONS[st].open:
			continue
		var offers := Game.station_offers(st)
		var n: int = offers.dockside.size() + offers.underway.filter(func(o): return o.ok).size()
		stations.subs[st] = "%d ships" % n if n != 1 else "1 ship"
		stations.sub_colours[st] = Pal.GOLD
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
