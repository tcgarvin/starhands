class_name FleetSheet
extends Sheet
## Your fleet (docs/fleet, Tim 19 Dec 2026): one row a ship, ships here with
## you first, then any that are stuck, then the rest. A ship you captain shows
## what you need to run her (where, purse, hold); one her robot captain runs
## shows only what he's doing, and never asks for you unless she's stuck
## (too little to sail, or lying full at a field with nobody's orders).
## Tapping a ship opens her where she is, without moving you; boarding is
## GO ABOARD on her screen.

var board: RowsBoard

func _init() -> void:
	title = "YOUR FLEET"
	close_text = "DONE"

func build_body(a: Rect2) -> void:
	board = RowsBoard.new()
	board.scrolls = true
	board.position = a.position
	board.size = a.size - Vector2(0, 19)
	board.row_tapped.connect(_open)
	add_child(board)
	# every ship of yours on the one chart, none of them singled out
	var chart := PixelButton.new("CHART", "ghost")
	chart.position = Vector2(a.position.x, a.end.y - 16)
	chart.size = Vector2(a.size.x, 15)
	chart.pressed.connect(func(): Sheet.open_on(get_parent(), ChartSheet.new()))
	add_child(chart)
	tick()

func tick() -> void:
	board.set_rows(rows(Game.fleet(), Game.location()))

## The board's rows for Game.fleet() as seen from `loc`.
static func rows(ships: Array, loc: Dictionary) -> Array:
	var out := []
	var where := "You aboard the %s" % World.SHIPS[loc.ship].name if loc.kind == "ship" else "You're at %s" % World.port_name(String(loc.get("port", "")))
	out.append({"text": where, "colour": Pal.HAZE})
	for f in ships:
		var hull := String(ShipInfo.MODELS[f.hull].name)
		var row := {"id": f.id, "title": String(f.name).to_upper(), "colour": Pal.CREAM, "lamp": true}
		if f.stuck != "":
			row.title = "! " + row.title
			row.colour = Pal.RED
			row.line = "Too little to sail" if f.stuck == "broke" else "Full at %s" % World.port_name(String(World.ship_at(f.id, Game.now()).at))
			row.right = Fmt.cr(int(f.purse))
		elif f.captained:
			row.line = "%s · %s" % [hull, f.status]
			row.right = Fmt.cr(int(f.purse))
		else:
			row.line = "%s · Standing orders: %s" % [hull, f.orders]
			row.colour = Pal.PALE
		if f.aboard:
			row.title += " · ABOARD"
		elif f.here:
			row.title += " · HERE"
		out.append(row)
	return out

## Opens her; a stuck ship opens on what unsticks her (docs/fleet: her
## purse when she's too poor to sail, her course when she lies full).
func _open(id: String) -> void:
	var p := {}
	for f in Game.fleet():
		if f.id == id and f.stuck != "":
			p.open = "purse" if f.stuck == "broke" else "course"
	var loc := Game.location()
	if not (loc.kind == "ship" and loc.ship == id):
		p.afar = id
	Router.go("aboard", p)
