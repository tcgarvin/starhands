class_name BoughtSheet
extends Sheet
## She's yours, at the Docks with her name on her: go aboard, or let her
## captain get on with it.

func _init() -> void:
	panel = true
	panel_h = 82
	close_text = "LET HER SAIL"

func build_body(a: Rect2) -> void:
	var id := Game.my_ship()
	if id == "":
		return
	var sh: Dictionary = World.SHIPS[id]
	title = String(sh.name).to_upper()
	var vt := World.voyage_times(id, World.voyage_at(id, Game.now()))
	var b := RowsBoard.new()
	b.position = a.position
	b.size = Vector2(a.size.x, 38)
	b.set_rows([
		{"title": "She's yours.", "colour": Pal.GOLD, "line": "Capt. %s has her. First lane: %s." % [ShipInfo.captain(id), World.port_name(vt.to)]},
		{"text": "She trades while you're away.", "colour": Pal.MIST},
	])
	add_child(b)
	var go := PixelButton.new("GO ABOARD", "primary")
	go.position = Vector2(a.position.x, a.position.y + 43)
	go.size = Vector2(a.size.x, 17)
	go.pressed.connect(func():
		if Game.board_mine().ok:
			Router.go("aboard"))
	add_child(go)
