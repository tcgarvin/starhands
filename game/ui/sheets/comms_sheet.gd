class_name CommsSheet
extends Sheet
## Comms: the port's traffic (arrivals and departures, from the real
## timetables), your crew's chatter (your logs) and the guild channel.

const CHANNELS := ["Port", "Crew", "Guild"]

var channel := "Port"
var board: RowsBoard
var tabs: Array = []

func _init() -> void:
	title = "COMMS"

func build_body(a: Rect2) -> void:
	var tw := (a.size.x - 4) / 3.0
	for i in 3:
		var b := PixelButton.new(CHANNELS[i].to_upper(), "plain")
		b.position = a.position + Vector2(int(i * (tw + 2)), 0)
		b.size = Vector2(int(tw), 15)
		b.pressed.connect(func():
			channel = CHANNELS[i]
			tick())
		add_child(b)
		tabs.append(b)
	board = RowsBoard.new()
	board.position = a.position + Vector2(0, 18)
	board.size = Vector2(a.size.x, a.size.y - 18)
	add_child(board)
	tick()

func tick() -> void:
	for i in 3:
		tabs[i].variant = "primary" if CHANNELS[i] == channel else "plain"
	var t := Game.now()
	var rows := []
	var port: String = Game.location().get("port", "")
	match channel:
		"Port":
			board.title = ("%s TRAFFIC" % World.port_name(port).to_upper()) if port != "" else "PORT TRAFFIC"
			for e in World.port_traffic(port if port != "" else "brassmoor", t, t - 3 * 3600):
				rows.append({"title": e.ship, "right": "%s ago" % Fmt.dur(t - int(e.t)), "right_colour": Pal.HAZE,
					"line": e.what, "colour": Pal.PALE})
		"Crew":
			board.title = "CREW"
			var es := Game.player_log()
			for k in Game.get_state().ship_logs:
				es.append_array(Game.get_state().ship_logs[k])
			es.sort_custom(func(x, y): return x.t > y.t)
			for e in es:
				var two := _split(e.text, int(board.size.x) - 20)
				rows.append({"title": two[0], "line": two[1] if two[1] != "" else "%s ago" % Fmt.dur(t - int(e.t)), "colour": Pal.CELADON})
		"Guild":
			board.title = "GUILD"
			rows.append({"text": "You're not in a guild.", "colour": Pal.MIST})
			rows.append({"text": "Guilds are coming.", "colour": Pal.HAZE})
	if rows.is_empty():
		rows.append({"text": "Quiet.", "colour": Pal.HAZE})
	board.set_rows(rows)

## A message as two lines that fit the board.
static func _split(t: String, w: int) -> Array:
	var f := PixelFont.get_font()
	if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x <= w:
		return [t, ""]
	var words := t.split(" ")
	var a := ""
	var i := 0
	while i < words.size():
		var c := (a + " " + words[i]).strip_edges()
		if f.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, PixelFont.SIZE).x > w:
			break
		a = c
		i += 1
	return [a, " ".join(words.slice(i))]
