class_name BoughtSheet
extends Sheet
## She's yours, at the Docks with her name on her: go aboard and captain
## her, or leave her at the dock for now.

func _init() -> void:
	panel = true
	panel_h = 82
	close_text = "LATER"

func build_body(a: Rect2) -> void:
	var mine := Game.my_ships()
	if mine.is_empty():
		return
	var id: String = mine[-1]    # the one you've just bought
	if id == "":
		return
	var sh: Dictionary = World.SHIPS[id]
	title = String(sh.name).to_upper()
	var b := RowsBoard.new()
	b.position = a.position
	b.size = Vector2(a.size.x, 38)
	b.set_rows([
		{"title": "She's yours, captain.", "colour": Pal.GOLD, "line": "At the dock in %s." % World.port_name(World.ship_at(id, Game.now()).at)},
		{"text": "Empty purse: fund her to trade.", "colour": Pal.MIST},
	])
	add_child(b)
	var go := PixelButton.new("GO ABOARD", "primary")
	go.position = Vector2(a.position.x, a.position.y + 43)
	go.size = Vector2(a.size.x, 17)
	if mine.size() > 1:
		# a second ship: look her over (and fill her purse) without leaving
		# the dock, or board her (docs/fleet: OPEN <her>, GO ABOARD)
		var half := floorf((a.size.x - 3) / 2)
		var look := PixelButton.new("OPEN %s" % title, "ghost")
		look.position = go.position
		look.size = Vector2(half, 17)
		look.pressed.connect(func(): Router.go("aboard", {"afar": id, "open": "purse"}))
		add_child(look)
		go.position.x += half + 3
		go.size.x = a.size.x - half - 3
	go.pressed.connect(func():
		if Game.board_mine(id).ok:
			Aboard.view = "ship"
			Router.go("aboard"))
	add_child(go)
