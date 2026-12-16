class_name MachineFlanks
extends Control
## The wall a station machine is built into: enamel panels either side of
## it, seams and screws, bleeding off the phone's edges and corners.

## The least height a station screen leaves for the room above its machine
## (with the duty bar): machines shrink their cells before they eat into it.
const MIN_ROOM := 56

## The wall's paint: shadow, face and light (green enamel by default; the
## Engine's wall is mustard).
var shade := Pal.OXIDE
var face := Pal.ENAMEL
var light := Pal.CELADON

func _draw() -> void:
	var w := int(size.x)
	var h := int(size.y)
	draw_rect(Rect2(0, 0, w, h), shade)
	draw_rect(Rect2(0, 0, w, 1), Pal.SOOT)
	draw_rect(Rect2(0, 1, w, 1), face)
	var mx := floori((w - ElectricalMachine.W) / 2.0)
	for side in [[0, mx], [mx + ElectricalMachine.W, w - mx - ElectricalMachine.W]]:
		var x0: int = side[0]
		var sw: int = side[1]
		if sw <= 0:
			continue
		# panel seams every 40 px, screws at the seams
		for y in range(38, h, 40):
			draw_rect(Rect2(x0, y, sw, 1), Pal.SOOT)
			draw_rect(Rect2(x0, y + 1, sw, 1), face)
		for y in range(10, h, 40):
			var sx := x0 + sw / 2
			draw_rect(Rect2(sx - 1, y - 1, 3, 3), Pal.SOOT)
			draw_rect(Rect2(sx - 1, y - 1, 2, 2), light)
			draw_rect(Rect2(sx, y, 1, 1), Pal.SOOT)
	# a dark gap where the machine's housing meets the wall
	draw_rect(Rect2(mx - 1, 0, 1, h), Pal.SOOT)
	draw_rect(Rect2(mx + ElectricalMachine.W, 0, 1, h), Pal.SOOT)
