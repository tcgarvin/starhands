class_name DutyBar
extends Control
## Across the top of a duty station's room: the ship's status strip (aboard
## only) and a LEAVE button (Tim, 14 Dec: leave a duty unfinished and go
## back to the ship). An unfinished shift doesn't settle, so leaving pays
## nothing.

signal leave

var strip: StatusStrip

func setup(ctx: Dictionary, w: float, top_inset: float) -> void:
	size = Vector2(w, top_inset + StatusStrip.H)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var y := top_inset
	if ctx.get("kind", "") == "aboard":
		strip = StatusStrip.new()
		strip.position = Vector2(0, y)
		strip.size = Vector2(w - 34, StatusStrip.H)
		strip.ship = ctx.ship
		strip.voyage = int(Game.location().get("voyage", 0))
		add_child(strip)
		strip.refresh()
	# a full-height plate on the strip's right end
	var plate := ColorRect.new()
	plate.color = Pal.NIGHT
	plate.position = Vector2(w - 34, y)
	plate.size = Vector2(34, StatusStrip.H)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plate)
	var b := PixelButton.new("LEAVE", "ghost")
	b.position = Vector2(w - 33, y + 1)
	b.size = Vector2(32, 14)
	b.pressed.connect(func(): leave.emit())
	add_child(b)
