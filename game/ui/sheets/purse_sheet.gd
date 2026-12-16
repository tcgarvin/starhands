class_name PurseSheet
extends Sheet
## Money between your pocket and your ship's purse (Tim, 16 Dec: her purse
## never goes below zero, and her owner adds funds as well as takes). ADD
## and TAKE in fixed amounts or the lot.

const STEPS := [10, 100, 1000]

var adding := true
var board: RowsBoard
var _btn: Array[PixelButton] = []

func _init(add := true) -> void:
	adding = add
	panel = true
	panel_h = 116
	title = "HER PURSE"
	close_text = "DONE"

func build_body(a: Rect2) -> void:
	board = RowsBoard.new()
	board.position = a.position
	board.size = Vector2(a.size.x, 30)
	add_child(board)
	var y := a.position.y + 33
	# the way you came in for is lit and on top
	for add in ([true, false] if adding else [false, true]):
		text("Add to her purse" if add else "Take for yourself", Vector2(a.position.x + 2, y), a.size.x, Pal.MIST)
		y += 11
		var w := floorf((a.size.x - 6) / 4.0)
		for i in 4:
			var n: int = STEPS[i] if i < 3 else 1 << 40
			var b := PixelButton.new(Fmt.cr(n).trim_suffix(" CR") if i < 3 else "ALL", "primary" if add == adding else "plain")
			b.position = Vector2(a.position.x + i * (w + 2), y)
			b.size = Vector2(w, 17)
			b.set_meta("add", add)
			b.set_meta("n", n if i < 3 else 1)
			b.pressed.connect(func():
				if add:
					Game.fund_purse(n)
				else:
					Game.take_purse(n)
				tick())
			add_child(b)
			_btn.append(b)
		y += 21
	tick()

func tick() -> void:
	var id := Game.my_ship()
	if id == "" or board == null:
		return
	var purse := int(Game.books(id).purse)
	board.set_rows([{"title": World.SHIPS[id].name, "right": Fmt.cr(purse), "right_colour": Pal.GOLD if purse > 0 else Pal.RED},
		{"title": "You", "right": Fmt.cr(Game.credits())}])
	for b in _btn:
		b.disabled = (Game.credits() if b.get_meta("add") else purse) < int(b.get_meta("n"))
