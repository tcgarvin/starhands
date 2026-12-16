class_name GoodsSheet
extends Sheet
## The Exchange's goods sheet (docs/economy/README.md): one line on what
## the port makes and wants, then every good on one row: the port that pays
## most for it elsewhere and the warehouse's prices, coloured by its stock
## (Tim, 16 Dec: no stock word or "from" line on every good). Real quotes
## from stock (Economy), never a drift.

var board: RowsBoard

func _init() -> void:
	title = "GOODS"

func build_body(a: Rect2) -> void:
	board = RowsBoard.new()
	board.position = a.position
	board.size = a.size
	add_child(board)
	tick()

func tick() -> void:
	var port: String = Game.location().get("port", "brassmoor")
	board.title = "%s WAREHOUSE" % World.port_name(port).to_upper()
	var mw := Economy.makes_wants(port)
	var rows := []
	if not mw.makes.is_empty():
		rows.append({"text": "Makes " + ", ".join(mw.makes), "colour": Pal.CREAM})
	if not mw.wants.is_empty():
		rows.append({"text": "Wants " + ", ".join(mw.wants), "colour": Pal.CREAM})
	rows.append({"title": "", "mid": "Best elsewhere", "mid_colour": Pal.HAZE, "right": "Buy/sell", "right_colour": Pal.HAZE})
	var all := {}
	for p in World.PORTS:
		all[p] = Game.quotes(p)
	var here: Array = all[port]
	for i in here.size():
		var q: Dictionary = here[i]
		var best := ""
		var best_p := 0
		for p in World.PORTS:
			if p != port and int(all[p][i].sell) > best_p:
				best_p = int(all[p][i].sell)
				best = p
		rows.append({"title": q.name, "right": "%d/%d" % [q.buy, q.sell],
			"right_colour": Pal.RED if q.word in ["scarce", "short"] else (Pal.GREEN if q.word in ["plenty", "glut"] else Pal.GOLD),
			"mid": "%s %d" % [World.port_name(best), best_p] if best != "" and best_p > int(q.sell) else ""})
	board.set_rows(rows)
