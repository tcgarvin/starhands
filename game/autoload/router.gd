extends Node
## Swaps full-screen screens inside the shell's ScreenRoot.
## A screen is res://screens/<name>.gd extending Screen.

signal screen_changed(screen_name: String)

var root: Control
var current: Screen
var current_name := ""

func go(screen_name: String, params := {}) -> Screen:
	var script: GDScript = load("res://screens/%s.gd" % screen_name)
	assert(script != null, "no screen " + screen_name)
	if current:
		current.queue_free()
	var s: Screen = script.new()
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	current = s
	current_name = screen_name
	s.params = params
	if root:
		root.add_child(s)
	screen_changed.emit(screen_name)
	return s

## A station's shift screen. ctx: {kind: "dockside"|"aboard", ship}.
func go_station(station: String, ctx: Dictionary, teleport := false) -> Screen:
	var c := ctx.duplicate()
	c["station"] = station
	return go(str(World.STATIONS[station].get("screen", "electrical")), {"context": c, "teleport": teleport})

## Wherever the hand is: the port they're in, or the ship they're aboard.
func go_home() -> Screen:
	if not Game.has_profile():
		return go("title")
	return go("aboard" if Game.location().kind == "ship" else "port")

## Opening the app, or signing on: the ship you're aboard, else the Docks,
## with the WORK lever right there (Tim, 14 Dec).
func go_start() -> Screen:
	if Game.has_profile() and Game.location().kind != "ship":
		Game.set_venue("ships")
	return go_home()
