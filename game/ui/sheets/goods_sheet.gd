class_name GoodsSheet
extends Sheet
## The Exchange's goods sheet (docs/economy/README.md): every good at this
## port with the warehouse's prices, its stock in a word and where it comes
## from, and the port that pays most for it. Real quotes from stock
## (Economy), never a drift.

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
	var rows := [{"text": "We sell at / we buy at, per crate", "colour": Pal.HAZE}]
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
		var src := Economy.nearest_source(port, q.good)
		var from := "made here" if Economy.makes(port, q.good) else "from %s" % World.port_name(src if src != "" else q.from)
		rows.append({"title": q.name, "right": "%d / %d CR" % [q.buy, q.sell],
			"right_colour": Pal.RED if q.word in ["scarce", "short"] else (Pal.GREEN if q.word in ["plenty", "glut"] else Pal.GOLD),
			"line": "%s, %s" % [q.word.capitalize(), from]})
		if best != "" and best_p > int(q.sell):
			rows.append({"text": "  %s pays %d" % [World.port_name(best), best_p], "colour": Pal.MIST})
	board.set_rows(rows)
