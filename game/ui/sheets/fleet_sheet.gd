class_name FleetSheet
extends Sheet
## Your own ships (a stub until ship management exists).

func _init() -> void:
	panel = true

func build_body(a: Rect2) -> void:
	var ships := Game.owned_ships()
	title = "MY SHIP" if ships.size() == 1 else "FLEET"
	panel_h = 34 + ships.size() * 20
	var b := RowsBoard.new()
	b.position = a.position
	b.size = Vector2(a.size.x, ships.size() * 20 + 8)
	var rows := []
	for s in ships:
		rows.append({"title": s.name, "line": s.status, "right": String(ShipInfo.MODELS.get(s.hull, ShipInfo.MODELS.dray).name), "right_colour": Pal.HAZE,
			"colour": Pal.BONE if s.docked else Pal.MIST})
	b.set_rows(rows)
	add_child(b)
	text("Ship management is coming.", Vector2(a.position.x + 2, a.position.y + b.size.y + 3), a.size.x, Pal.HAZE)

func _ready() -> void:
	panel_h = 46 + Game.owned_ships().size() * 20
	super._ready()
