extends SceneTree
## Dev: list what the sky field shows across the map (SkyField).
##   Godot --headless --path game --script res://tools/sky_scan.gd
func _init() -> void:
	for j in range(-8, 9, 2):
		var row := ""
		for i in range(-20, 22, 2):
			var v := SkyField.view(Vector2(i, j), Vector2.RIGHT)
			var t := SkyField.tint(Vector2(i, j))
			row += "%s%s " % [t.to_html(false).substr(0, 2), ("+".join(v.map(func(e): return e.piece.substr(0, 4))) if v.size() else "----").rpad(9)]
		print("%3d %s" % [j, row])
	quit()
