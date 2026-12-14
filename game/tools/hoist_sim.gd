extends SceneTree
## Calibrate Hoist's curve. Usage (from repo root):
##   Godot --headless --path game --script res://tools/hoist_sim.gd -- [shifts=40] [bots=first,mix,one] [grades=1,2,5,10,20,30,40] [slow=0.25]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 40
	var bots := (a[1] if a.size() > 1 else "first,mix,one").split(",")
	var grades := (a[2] if a.size() > 2 else "1,2,5,10,20,30,40").split(",")
	var slow := float(a[3]) if a.size() > 3 else 0.25
	print("grade  bot     clear%  share%  spare%  moves  rows  chain2/shift")
	for gs in grades:
		var gr := int(gs)
		for bot in bots:
			var c := 0
			var share := 0.0
			var spare := 0.0
			var mv := 0.0
			var rw := 0.0
			var ch := 0.0
			for i in n:
				var r := HoistBots.play(bot, 1000 + i * 31 + gr * 7, gr, slow)
				c += 1 if r.cleared else 0
				share += r.share
				spare += r.spare if r.cleared else 0.0
				mv += r.moves
				rw += r.rows
				ch += r.chain2
			print("%5d  %-6s  %5.0f  %6.0f  %6.0f  %5.1f  %4.1f  %5.2f" % [gr, bot, 100.0 * c / n, 100.0 * share / n,
				100.0 * spare / maxf(1, c), mv / n, rw / n, ch / n])
	quit()
